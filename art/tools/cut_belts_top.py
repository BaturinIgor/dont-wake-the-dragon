"""Cut belts_top.png (2x2: straight up, T-splitter, bridge, corner bottom->right) into 256px tiles that touch the right edges."""
import sys,os
from PIL import Image
import numpy as np
src,out=sys.argv[1],sys.argv[2]; os.makedirs(out,exist_ok=True)
im=np.array(Image.open(src).convert('RGB')).astype(float); r,g,b=im[...,0],im[...,1],im[...,2]
mag=np.clip((np.minimum(r,b)-g-60)/80,0,1); a=1-mag
sp=np.clip(np.minimum(r,b)-g,0,None)*(1-a); im[...,0]-=sp*0.8; im[...,2]-=sp*0.8
a=np.where(a>0.85,1,np.where(a<0.15,0,a))
rgba=Image.fromarray(np.dstack([np.clip(im,0,255),a*255]).astype(np.uint8))
H,W=a.shape; c=W//2
# name, anchor: where the cropped piece sits in the tile (x: 'c' centre, y: 'b' bottom / 'c'), scale by: 'h' height, 'w' width, 'm' max side
spec=[("belt_straight","c","c","h"),("belt_splitter","c","b","w"),("belt_bridge","c","c","m"),("belt_corner","r","b","m")]
S=256
for k,(n,ax,ay,by) in enumerate(spec):
    x0,y0=(k%2)*c,(k//2)*c; cell=rgba.crop((x0,y0,x0+c,y0+c)); al=np.array(cell)[...,3]
    ys,xs=np.nonzero(al>25); p=cell.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
    sc={"h":S/p.height,"w":S/p.width,"m":S/max(p.size)}[by]
    p=p.resize((max(1,round(p.width*sc)),max(1,round(p.height*sc))),Image.LANCZOS)
    t=Image.new('RGBA',(S,S),(0,0,0,0))
    px={"c":(S-p.width)//2,"r":S-p.width}[ax]; py={"c":(S-p.height)//2,"b":S-p.height}[ay]
    t.paste(p,(px,py),p); t.save(f"{out}/{n}.png"); print(n,p.size)
