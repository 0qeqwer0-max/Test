import sys
W={'Regular':'Regular','Medium':'Medium','Bold':'Semi-Bold','Black':'Black'}
out=["| d |","d := Dictionary new."]
for ln in open(sys.argv[1],encoding='utf8'):
    ln=ln.rstrip('\n')
    if not ln.strip(): continue
    name,col,size,mw,wt,text=ln.split('|',5)
    r,g,b=[int(col[i:i+2],16)/255 for i in (1,3,5)]
    t=text.replace("'","''")
    out.append(f"d at: '{name}' put: {{ '{t}'. 'Noto Kufi Arabic {W.get(wt,wt)} {size}px'. #({r:.3f} {g:.3f} {b:.3f}). {mw} }}.")
out.append("Smalltalk globals at: #MKArSpecs put: d.")
open(sys.argv[2],'w',encoding='utf8').write('\n'.join(out))
