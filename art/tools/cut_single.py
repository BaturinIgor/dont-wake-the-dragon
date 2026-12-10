"""Key one magenta single-object image -> 512px sprite (transparent, centred, bottom-anchored).
usage: python cut_single.py raw/st_x.png sprites/stations/st_x.png"""
import sys,os
from PIL import Image
import numpy as np
from scipy import ndimage
src,dst=sys.argv[1],sys.argv[2]; os.makedirs(os.path.dirname(dst),exist_ok=True)
im=np.array(Image.open(src).convert('RGB')).astype(float); r,g,b=im[...,0],im[...,1],im[...,2]
mag=np.clip((np.minimum(r,b)-g-60)/80,0,1); alpha=1-mag; solid=alpha>0.5
spill=np.clip(np.minimum(r,b)-g,0,None)*(1-alpha)
im[...,0]-=spill*0.8; im[...,2]-=spill*0.8; im=np.clip(im,0,255)
lab,n=ndimage.label(ndimage.binary_dilation(solid,iterations=3))
sizes=ndimage.sum(solid,lab,range(1,n+1)); big=sizes.max()
keep=np.isin(lab,[i+1 for i,s in enumerate(sizes) if s>big*0.004])  # keep smoke puffs/sparkles
a=alpha*keep; a=np.where(a>0.85,1,a); a=np.where(a<0.15,0,a)
rgba=np.dstack([im,a*255]).astype(np.uint8); ys,xs=np.nonzero(a>0.1)
c=Image.fromarray(rgba).crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
S=512;pad=8;sc=(S-2*pad)/max(c.size); c=c.resize((round(c.width*sc),round(c.height*sc)),Image.LANCZOS)
can=Image.new('RGBA',(S,S),(0,0,0,0)); can.paste(c,((S-c.width)//2,S-pad-c.height),c); can.save(dst)
print(dst,n)
