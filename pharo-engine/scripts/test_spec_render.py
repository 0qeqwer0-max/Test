import unittest,importlib.util,pathlib,json
s=importlib.util.spec_from_file_location('renderer',pathlib.Path(__file__).with_name('spec_render.py'));m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
class CacheTests(unittest.TestCase):
 def test_scene_content_changes_key(self):
  d=dict(format='mk-video-spec',version=1,scenes=[])
  a=m.fingerprint(d,dict(kind='title',text='a'),1920,1080,20).hexdigest()
  b=m.fingerprint(d,dict(kind='title',text='b'),1920,1080,20).hexdigest()
  self.assertNotEqual(a,b)
 def test_other_scene_and_output_do_not_change_key(self):
  sc=dict(kind='title',text='a');d=dict(format='mk-video-spec',scenes=[sc],output='a')
  a=m.fingerprint(d,sc,1920,1080,20).hexdigest();d['output']='b';d['scenes'].append(dict(kind='outro'))
  self.assertEqual(a,m.fingerprint(d,sc,1920,1080,20).hexdigest())
 def test_size_and_fps_change_key(self):
  self.assertNotEqual(m.fingerprint({}, {},640,360,6).hexdigest(),m.fingerprint({}, {},1920,1080,20).hexdigest())
 def test_key_order_does_not_change_key(self):
  self.assertEqual(m.canonical(dict(a=1,b=2)),m.canonical(dict(b=2,a=1)))
if __name__=='__main__':unittest.main()
