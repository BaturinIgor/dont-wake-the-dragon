"""Component cutter for irregular magenta sheets: every separate object -> out/<prefix>_NN.png (reading order), original scale (max side <= max)."""
import sys,os
from PIL import Image
import numpy as np
from scipy import ndimage
src,out,prefix=sys.argv[1:4]; mx=int(sys.argv[4]) if len(sys.argv)>4 else 512
os.makedirs(out,exist_ok=True)
im=np.array(Image.open(src).convert('RGB')).astype(float); r,g,b=im[...,0],im[...,1],im[...,2]
mag=np.clip((np.minimum(r,b)-g-60)/80,0,1); a=1-mag
sp=np.clip(np.minimum(r,b)-g,0,None)*(1-a); im[...,0]-=sp*0.8; im[...,2]-=sp*0.8
a=np.where(a>0.85,1,np.where(a<0.15,0,a))
rgba=Image.fromarray(np.dstack([np.clip(im,0,255),a*255]).astype(np.uint8))
lab,n=ndimage.label(ndimage.binary_dilation(a>0.5,iterations=6))
objs=ndimage.find_objects(lab); sizes=ndimage.sum(a>0.5,lab,range(1,n+1)); tot=a.size
items=[(s,i) for i,s in enumerate(objs) if sizes[i]>tot*0.002]
items.sort(key=lambda t:(round(t[0][0].start/60),t[0][1].start))
for k,(s,i) in enumerate(items):
    m=(lab[s]==i+1); c=np.array(rgba.crop((s[1].start,s[0].start,s[1].stop,s[0].stop))); c[...,3]=c[...,3]*m
    p=Image.fromarray(c)
    if max(p.size)>mx: sc=mx/max(p.size); p=p.resize((round(p.width*sc),round(p.height*sc)),Image.LANCZOS)
    p.save(f"{out}/{prefix}_{k:02d}.png"); print(k,s[1].start,s[0].start,p.size)
