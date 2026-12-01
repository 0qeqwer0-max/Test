#!/usr/bin/env python3
"""Cached scene renderer with a persistent worker image. Standard library only; ffmpeg required."""
import argparse,concurrent.futures,fcntl,hashlib,json,os,pathlib,re,subprocess,tempfile,time,sys
ROOT=pathlib.Path(__file__).resolve().parents[1]
ENGINE='worker-v3'
PHARO=pathlib.Path(os.environ.get('PHARO_DIR','/downloads/pharo'))
SNAP=pathlib.Path(os.environ.get('MK_SNAP',str(PHARO/'mk-preloaded')))
IDLE_SECONDS=900

def src_hash():
    """Identity of the loaded code: every non-test source file plus the loader script."""
    z=hashlib.sha256()
    for p in sorted((ROOT/'src').rglob('*.st')):
        if 'MK-Tests' not in str(p):z.update(str(p.relative_to(ROOT)).encode());z.update(p.read_bytes())
    z.update((ROOT/'scripts'/'save_repo.st').read_bytes())
    return z.hexdigest()

def ensure_snapshot():
    """A Pharo image with the MK baseline already loaded, rebuilt only when sources change.
    Saves ~3 s of package loading on every run that needs a fresh image."""
    h=src_hash();marker=SNAP/'built-from';img=SNAP/'Pharo.image'
    if img.is_file() and marker.is_file() and marker.read_text().strip()==h:return h
    r=subprocess.run([str(ROOT/'scripts'/'build_snapshot.sh')],cwd=ROOT,capture_output=True,text=True)
    if r.returncode:raise RuntimeError('snapshot build failed: '+(r.stdout+r.stderr)[-400:])
    marker.write_text(h)
    return h

def worker_dir(scale='full'):
    """Keep-warm worker queue, keyed by the code it was built from and by render scale, so a
    source change starts a new worker and the old one idles out instead of serving stale code.
    Preview stills are drawn at 640x360 and share the text caches with the next job, which
    shifts glyph antialiasing by up to 30/255 in the same worker, so they get their own."""
    return ROOT/'out'/('.worker-'+src_hash()[:12]+'-'+scale)
def canonical(x):return json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(',',':')).encode()
def _tool_versions():
    z=hashlib.sha256()
    try:z.update(subprocess.run(['ffmpeg','-version'],capture_output=True).stdout.splitlines()[0])
    except Exception:z.update(b'ffmpeg-unavailable')
    try:z.update(hashlib.sha256(b'\n'.join(sorted(subprocess.run(['fc-list',':','family'],capture_output=True).stdout.splitlines()))).digest())
    except Exception:z.update(b'fontlist-unavailable')
    return z.digest()
def fingerprint(d,scene,w,h,fps,preset,toolver=None):
    z=hashlib.sha256()
    for p in sorted((ROOT/'src').rglob('*.st')):
        if 'MK-Tests' not in str(p):z.update(str(p.relative_to(ROOT)).encode());z.update(p.read_bytes())
    z.update(toolver or _tool_versions())
    z.update(canonical({k:v for k,v in d.items() if k not in ('scenes','output')}));z.update(canonical(scene));z.update(canonical([w,h,fps,preset,ENGINE]))
    return z
def ston_string(s):return "'"+s.replace("'","''")+"'"
def ston_job(d):
    parts=[]
    for k,v in d.items():
        if isinstance(v,str):vv=ston_string(v)
        elif isinstance(v,(int,float)):vv=repr(v)
        else:raise ValueError(k)
        parts.append(ston_string(k)+': '+vv)
    return '{'+', '.join(parts)+'}'

class Server:
    """Keep-warm worker: one preloaded image serves jobs across CLI invocations.
    A worker already running on this code is reused; otherwise one is started detached and
    left running, and exits by itself after IDLE_SECONDS without a job."""
    def __init__(self,queue):
        self.queue=pathlib.Path(queue);self.queue.mkdir(parents=True,exist_ok=True)
        self.started=False;self.proc=None;self.reused=False
        if self.alive():self.reused=True;return
        self.start()
    def alive(self):
        try:
            pid=int((self.queue/'pid').read_text().strip())
        except Exception:return False
        if not (self.queue/'ready').is_file():return False
        try:os.kill(pid,0)
        except OSError:return False
        return True
    def start(self):
        for f in ('ready','pid','stop'):
            try:(self.queue/f).unlink()
            except FileNotFoundError:pass
        self.log=open(self.queue/'server.log','ab')
        env=os.environ.copy();env['MK_QUEUE']=str(self.queue);env['MK_IDLE']=str(IDLE_SECONDS)
        self.proc=subprocess.Popen([str(ROOT/'scripts/fresh_snap.sh'),str(ROOT/'scripts/spec_serve.st')],cwd=ROOT,env=env,stdout=self.log,stderr=subprocess.STDOUT,start_new_session=True)
        deadline=time.time()+90
        while not (self.queue/'ready').exists():
            if self.proc.poll() is not None:raise RuntimeError('worker server exited during startup')
            if time.time()>deadline:raise RuntimeError('worker server startup timeout')
            time.sleep(0.02)
        self.started=True
    def run(self,job,timeout=900):
        n=job['scene'] if job.get('mode')=='scene' else 0
        name='job-%d-%04d'%(os.getpid(),n)
        req=self.queue/(name+'.json');tmp=self.queue/(name+'.tmp')
        tmp.write_text(ston_job(job));os.replace(tmp,req)
        done=self.queue/(name+'.done');deadline=time.time()+timeout
        while not done.exists():
            if self.proc is not None and self.proc.poll() is not None:raise RuntimeError('worker server died mid-job')
            if not (self.queue/'pid').is_file():raise RuntimeError('worker server went away mid-job')
            if time.time()>deadline:raise RuntimeError('worker job timeout')
            time.sleep(0.02)
        text=done.read_text();done.unlink()
        if text.startswith('WORKER-ERROR'):raise RuntimeError(text)
        return text
    def stop(self):
        """Leave the worker warm for the next command; MK_WORKER_STOP=1 shuts it down."""
        if self.started and os.environ.get('MK_WORKER_STOP')=='1':
            try:(self.queue/'stop').write_text('stop')
            except Exception:pass

def main():
    a=argparse.ArgumentParser();a.add_argument('spec',type=pathlib.Path);a.add_argument('--mode',choices=['full','preview','sheet'],default='preview');a.add_argument('--scene',type=int);a.add_argument('--jobs',type=int,default=None);a.add_argument('--out',type=pathlib.Path);a.add_argument('--cache',type=pathlib.Path,default=ROOT/'out/scene-cache');a.add_argument('--cold',action='store_true');a.add_argument('--fresh-per-scene',action='store_true',help='old behaviour: one fresh image per scene (for benchmarking)');args=a.parse_args()
    if args.jobs is None:args.jobs=os.cpu_count() or 1
    started=time.perf_counter();spec=args.spec.resolve();d=json.loads(spec.read_text());full=args.mode=='full'
    w,h,fps=(d.get('width',1920),d.get('height',1080),d.get('fps',20)) if full else (640,360,6)
    preset='veryfast' if full else 'ultrafast'
    cache=args.cache.resolve();cache.mkdir(parents=True,exist_ok=True);out=(args.out or ROOT/'out'/('sheet.png' if args.mode=='sheet' else args.mode+'.mp4')).resolve();out.parent.mkdir(parents=True,exist_ok=True)
    lock=open(cache/'render.lock','w')
    try:fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
    except BlockingIOError:raise SystemExit('another spec_render process holds the cache lock; wait or use --cache elsewhere')
    try:return run(args,d,spec,w,h,fps,preset,cache,out,started)
    finally:fcntl.flock(lock,fcntl.LOCK_UN);lock.close()

def run(args,d,spec,w,h,fps,preset,cache,out,started):
    toolver=_tool_versions()
    t_snap=time.perf_counter();ensure_snapshot();snap_seconds=round(time.perf_counter()-t_snap,3)
    env=os.environ.copy();env.update(MK_SPEC=str(spec),MK_W=str(w),MK_H=str(h),MK_FPS=str(fps))
    if args.mode=='sheet':
        with tempfile.TemporaryDirectory(prefix='mk-sheet-') as td:
            srv=Server(worker_dir('sheet'))
            text=srv.run(dict(spec=str(spec),mode='sheet',target=td,w=w,h=h,fps=fps,preset=preset),timeout=600)
            print(text)
            if 'WORKER-ERROR' in text:raise RuntimeError('sheet worker failed')
            files=sorted(pathlib.Path(td).glob('scene-*.bgra'),key=lambda p:int(p.stem.split('-')[1]))
            if args.scene:files=[files[args.scene-1]]
            if not files:raise RuntimeError('no stills produced')
            seq=pathlib.Path(td)/'seq';seq.mkdir()
            for i,p in enumerate(files):subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgra','-s',f'{w}x{h}','-i',str(p),'-frames:v','1',str(seq/f'{i:03}.png')],check=True)
            cols=min(3,len(files));rows=(len(files)+cols-1)//cols
            subprocess.run(['ffmpeg','-v','error','-y','-framerate','1','-i',str(seq/'%03d.png'),'-vf',f'tile={cols}x{rows}','-frames:v','1',str(out)],check=True)
        print(json.dumps(dict(mode='sheet',scenes=len(files),snapshot_seconds=snap_seconds,wall_seconds=round(time.perf_counter()-started,3),output=str(out))));return
    if any(sc.get('kind','').startswith('erd') for sc in d['scenes']):
        raise ValueError('Cached scene rendering supports independent generic scenes only; use spec_video.st for stateful ER layout scenes')
    tasks=[];hits=0
    for i,sc in enumerate(d['scenes'],1):
        if args.scene and i!=args.scene:continue
        z=fingerprint(d,sc,w,h,fps,preset,toolver)
        for val in [sc.get('file'),d.get('positions'),d.get('pinned')]:
            if isinstance(val,str):
                p=(spec.parent/val).resolve();z.update(str(p).encode());z.update(p.read_bytes() if p.is_file() else b'MISSING')
        key=z.hexdigest();target=cache/(key+'.mp4');hit=target.is_file() and target.stat().st_size>0 and not args.cold;hits+=int(hit);tasks.append((i,target,hit))
    server=None;workdir=tempfile.TemporaryDirectory(prefix='mk-worker-')
    if not args.fresh_per_scene and any(not h3 for _,_,h3 in tasks):
        try:server=Server(worker_dir())
        except Exception as e:print('persistent worker unavailable, falling back to fresh images:',e,file=sys.stderr);server=None
    def isolated(i,target):
        tt=pathlib.Path(workdir.name)/('render-%03d.mp4'%i)
        ee=env|dict(MK_MODE='scene',MK_SCENE=str(i),MK_TARGET=str(tt),MK_PRESET=preset)
        r=subprocess.run([str(ROOT/'scripts/fresh_snap.sh'),str(ROOT/'scripts/spec_worker.st')],cwd=ROOT,env=ee,capture_output=True,text=True)
        (cache/(target.stem+'.log')).write_text(r.stdout+r.stderr)
        if r.returncode or 'WORKER-ERROR' in r.stdout or not tt.exists():raise RuntimeError('worker failed scene '+str(i)+' '+r.stdout[-600:])
        return tt,[l for l in r.stdout.splitlines() if l.startswith('PROFILE')]
    def one(t):
        i,target,hit=t
        if hit:return dict(scene=i,cache='hit',seconds=0)
        st=time.perf_counter()
        if server is not None:
            tt=pathlib.Path(workdir.name)/('render-%03d.mp4'%i)
            try:text=server.run(dict(spec=str(spec),mode='scene',scene=i,target=str(tt),w=w,h=h,fps=fps,preset=preset,memo=1))
            except Exception as e:
                print('persistent job failed (%s); retrying isolated'%e,file=sys.stderr);tt,profile=isolated(i,target)
            else:profile=[text];(cache/(target.stem+'.log')).write_text(text+'\n')
        else:tt,profile=isolated(i,target)
        if not tt.exists():raise RuntimeError('no output for scene '+str(i))
        subprocess.run(['ffprobe','-v','error',str(tt)],check=True,capture_output=True)
        os.replace(tt,target)
        return dict(scene=i,cache='miss',seconds=round(time.perf_counter()-st,3),profile=profile)
    try:
        with concurrent.futures.ThreadPoolExecutor(max_workers=max(1,args.jobs)) as pool:results=list(pool.map(one,tasks))
    finally:
        if server is not None:server.stop()
    concat_start=time.perf_counter()
    with tempfile.NamedTemporaryFile(mode='w',suffix='.txt',dir=cache,delete=False) as f:
        for i,p,hit in tasks:f.write("file '"+str(p)+"'\n")
        manifest=f.name
    try:subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',manifest,'-c','copy','-movflags','+faststart',str(out)],check=True)
    finally:pathlib.Path(manifest).unlink()
    report=dict(mode=args.mode,width=w,height=h,fps=fps,preset=preset,jobs=args.jobs,persistent=server is not None,worker_reused=bool(server is not None and server.reused),snapshot_seconds=snap_seconds,hits=hits,misses=len(tasks)-hits,scenes=results,concat_seconds=round(time.perf_counter()-concat_start,3),wall_seconds=round(time.perf_counter()-started,3),output=str(out))
    out.with_suffix('.profile.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
if __name__=='__main__':main()
