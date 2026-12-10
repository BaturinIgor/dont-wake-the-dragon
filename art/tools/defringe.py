"""Remove 1px magenta-ish fringe: pixels on the alpha edge get their purple tint pulled to neutral and alpha softened."""
import sys
from PIL import Image
import numpy as np
from scipy import ndimage
for f in sys.argv[1:]:
    a=np.array(Image.open(f).convert('RGBA')).astype(float)
    al=a[...,3]/255; core=ndimage.binary_erosion(al>0.5,iterations=1)
    edge=(al>0)&~core
    r,g,b=a[...,0],a[...,1],a[...,2]; p=np.clip(np.minimum(r,b)-g,0,None)
    for c in (0,2): a[...,c]=np.where(edge,a[...,c]-p,a[...,c])
    a[...,3]=np.where(edge,a[...,3]*0.55,a[...,3])
    Image.fromarray(np.clip(a,0,255).astype(np.uint8)).save(f)
print(len(sys.argv)-1)
