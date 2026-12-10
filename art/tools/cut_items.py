"""Cut a 4x4 magenta item sheet into 16 sprites (256px, centred, transparent).
usage: python cut_items.py raw/items_raw.png sprites/items_raw/ name1,name2,...(16)"""
import sys,os
from PIL import Image, ImageFilter
import numpy as np
from scipy import ndimage
src,out=sys.argv[1],sys.argv[2]; names=sys.argv[3].split(',') if len(sys.argv)>3 else [f"{i:02d}" for i in range(16)]
os.makedirs(out,exist_ok=True)
im=np.array(Image.open(src).convert('RGB')).astype(float)
r,g,b=im[...,0],im[...,1],im[...,2]
# magenta-ness: high r & b, low g
mag=np.clip((np.minimum(r,b)-g-60)/80,0,1)          # 1 = pure bg
alpha=1-mag
solid=alpha>0.5
# despill: pull magenta tint out of semi-transparent edge pixels
spill=np.clip(np.minimum(r,b)-g,0,None)*(1-alpha)
im2=im.copy(); im2[...,0]-=spill*0.8; im2[...,2]-=spill*0.8; im2=np.clip(im2,0,255)
H,W=solid.shape; ch,cw=H//4,W//4
cells=[]
for k in range(16):
    y0,x0=(k//4)*ch,(k%4)*cw
    m=solid[y0:y0+ch,x0:x0+cw]
    lab,n=ndimage.label(ndimage.binary_dilation(m,iterations=3))
    if n==0: cells.append(None); continue
    sizes=ndimage.sum(m,lab,range(1,n+1)); big=sizes.max()
    keep=np.isin(lab,[i+1 for i,s in enumerate(sizes) if s>big*0.03])   # drop specks, keep sparkles/flames
    a=(alpha[y0:y0+ch,x0:x0+cw]*keep)
    a=np.where(a>0.85,1,a); a=np.where(a<0.15,0,a)
    rgba=np.dstack([im2[y0:y0+ch,x0:x0+cw],a*255]).astype(np.uint8)
    ys,xs=np.nonzero(a>0.1); cells.append(Image.fromarray(rgba).crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1)))
S=256; pad=int(os.environ.get("PAD","12"))
for k,c in enumerate(cells):
    sc=(S-2*pad)/max(c.size); c2=c.resize((max(1,round(c.width*sc)),max(1,round(c.height*sc))),Image.LANCZOS)
    can=Image.new('RGBA',(S,S),(0,0,0,0)); can.paste(c2,((S-c2.width)//2,(S-c2.height)//2),c2)
    can.save(f"{out}/{names[k]}.png")
print(out,len(cells))
