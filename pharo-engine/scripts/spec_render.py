#!/usr/bin/env python3
"""Cached, isolated scene renderer. Standard library only; ffmpeg is required."""
import argparse,concurrent.futures,hashlib,json,os,pathlib,subprocess,tempfile,time,sys
ROOT=pathlib.Path(__file__).resolve().parents[1]
def canonical(x):return json.dumps(x,ensure_ascii=False,sort_keys=True,separators=(',',':')).encode()
def fingerprint(d,scene,w,h,fps):
    # Source hashes form an automatic template/engine version; all render-affecting code.
    z=hashlib.sha256()
    for p in sorted((ROOT/'src').rglob('*.st')):
        if 'MK-Tests' not in str(p):z.update(str(p.relative_to(ROOT)).encode());z.update(p.read_bytes())
    z.update(canonical({k:v for k,v in d.items() if k not in ('scenes','output')}));z.update(canonical(scene));z.update(canonical([w,h,fps,'worker-v1-veryfast-crf23']))
    # Conservative dependency content hashing, including external source and positions.
    return z

def main():
    a=argparse.ArgumentParser();a.add_argument('spec',type=pathlib.Path);a.add_argument('--mode',choices=['full','preview','sheet'],default='preview');a.add_argument('--scene',type=int);a.add_argument('--jobs',type=int,default=1);a.add_argument('--out',type=pathlib.Path);a.add_argument('--cache',type=pathlib.Path,default=ROOT/'out/scene-cache');a.add_argument('--cold',action='store_true');args=a.parse_args()
    started=time.perf_counter();spec=args.spec.resolve();d=json.loads(spec.read_text());w,h,fps=(d.get('width',1920),d.get('height',1080),d.get('fps',20)) if args.mode=='full' else (640,360,6)
    cache=args.cache.resolve();cache.mkdir(parents=True,exist_ok=True);out=(args.out or ROOT/'out'/('preview-sheet.png' if args.mode=='sheet' else args.mode+'.mp4')).resolve();out.parent.mkdir(parents=True,exist_ok=True)
    # Worker input/outputs use safe internal temporary/cache names, never spec-derived shell text.
    env=os.environ.copy();env.update(MK_SPEC=str(spec),MK_W=str(w),MK_H=str(h),MK_FPS=str(fps))
    if args.mode=='sheet':
        with tempfile.TemporaryDirectory(prefix='mk-sheet-') as td:
            ee=env|dict(MK_MODE='sheet',MK_TARGET=td,MK_ONLY_SCENE=str(args.scene or 0));r=subprocess.run([str(ROOT/'scripts/fresh.sh'),str(ROOT/'scripts/load_repo.st'),str(ROOT/'scripts/spec_worker.st')],cwd=ROOT,env=ee,capture_output=True,text=True);print(r.stdout)
            if r.returncode or 'WORKER-ERROR' in r.stdout:raise RuntimeError('sheet worker failed')
            files=sorted(pathlib.Path(td).glob('scene-*.bgra'),key=lambda p:int(p.stem.split('-')[1]))
            if args.scene:files=[files[args.scene-1]]
            if not files:raise RuntimeError('no stills produced')
            # ffmpeg xstack via a numbered image sequence; no imaging dependency.
            seq=pathlib.Path(td)/'seq';seq.mkdir()
            for i,p in enumerate(files):
                subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','bgra','-s',f'{w}x{h}','-i',str(p),'-frames:v','1',str(seq/f'{i:03}.png')],check=True)
            cols=min(3,len(files));rows=(len(files)+cols-1)//cols
            subprocess.run(['ffmpeg','-v','error','-y','-framerate','1','-i',str(seq/'%03d.png'),'-vf',f'tile={cols}x{rows}', '-frames:v','1',str(out)],check=True)
        print(json.dumps(dict(mode='sheet',scenes=len(files),wall_seconds=round(time.perf_counter()-started,3),output=str(out))));return
    if any(sc.get('kind','').startswith('erd') for sc in d['scenes']):
        raise ValueError('Cached scene rendering currently supports independent generic scenes only; use spec_video.st for stateful ER layout scenes')
    tasks=[];hits=0
    for i,sc in enumerate(d['scenes'],1):
        if args.scene and i!=args.scene:continue
        z=fingerprint(d,sc,w,h,fps)
        for val in [sc.get('file'),d.get('positions'),d.get('pinned')]:
            if isinstance(val,str):
                p=(spec.parent/val).resolve();z.update(str(p).encode());z.update(p.read_bytes() if p.is_file() else b'MISSING')
        key=z.hexdigest();target=cache/(key+'.mp4');hit=target.is_file() and target.stat().st_size>0 and not args.cold;hits+=int(hit);tasks.append((i,target,hit))
    def run(t):
        i,target,hit=t
        if hit:return dict(scene=i,cache='hit',seconds=0)
        st=time.perf_counter();workdir=tempfile.TemporaryDirectory(prefix='mk-worker-');temp_target=pathlib.Path(workdir.name)/'render.mp4';ee=env|dict(MK_MODE='scene',MK_SCENE=str(i),MK_TARGET=str(temp_target))
        r=subprocess.run([str(ROOT/'scripts/fresh.sh'),str(ROOT/'scripts/load_repo.st'),str(ROOT/'scripts/spec_worker.st')],cwd=ROOT,env=ee,capture_output=True,text=True)
        (cache/(target.stem+'.log')).write_text(r.stdout+r.stderr)
        if r.returncode or 'WORKER-ERROR' in r.stdout or not temp_target.exists():raise RuntimeError('worker failed scene '+str(i)+' '+r.stdout[-600:])
        subprocess.run(['ffprobe','-v','error',str(temp_target)],check=True,capture_output=True)
        os.replace(temp_target,target);workdir.cleanup()
        profile=[l for l in r.stdout.splitlines() if l.startswith('PROFILE')]
        return dict(scene=i,cache='miss',seconds=round(time.perf_counter()-st,3),profile=profile)
    with concurrent.futures.ThreadPoolExecutor(max_workers=max(1,args.jobs)) as pool:results=list(pool.map(run,tasks))
    concat_start=time.perf_counter()
    with tempfile.NamedTemporaryFile(mode='w',suffix='.txt',dir=cache,delete=False) as f:
        for i,p,hit in tasks:f.write("file '"+str(p)+"'\n")
        manifest=f.name
    try:subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',manifest,'-c','copy','-movflags','+faststart',str(out)],check=True)
    finally:pathlib.Path(manifest).unlink()
    report=dict(mode=args.mode,width=w,height=h,fps=fps,jobs=args.jobs,hits=hits,misses=len(tasks)-hits,scenes=results,concat_seconds=round(time.perf_counter()-concat_start,3),wall_seconds=round(time.perf_counter()-started,3),output=str(out))
    out.with_suffix('.profile.json').write_text(json.dumps(report,indent=2));print(json.dumps(report,indent=2))
if __name__=='__main__':main()
