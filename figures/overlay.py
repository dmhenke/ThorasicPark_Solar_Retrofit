# Figure script for the ThorasicPark site. The source photo (cover of the private owner's manual) is not in this repo;
# extract it with: pdfimages -f 1 -l 1 -j "<manual>.pdf" p1  (image p1-001.jpg).
import numpy as np
from PIL import Image, ImageDraw, ImageFont
H=np.load('H.npy')
S=2                                   # supersample factor
CROP=(36,26,1162,786)                 # trim the rounded frame of the manual's photo
base=Image.open('/home/claude/pdfimg/p1-001.jpg').convert('RGB').crop(CROP)
base=base.resize((base.width*S,base.height*S),Image.LANCZOS)
F=lambda s,b=False: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf'%('-Bold' if b else ''),s*S)
def P(u,v):
    p=H@np.array([u,v,1.0]); p=p[:2]/p[2]
    return ((p[0]-CROP[0])*S,(p[1]-CROP[1])*S)
def quad(u0,v0,w,h): return [P(u0,v0),P(u0+w,v0),P(u0+w,v0+h),P(u0,v0+h)]
def label(d,xy,text,fill=(255,255,255),bg=(20,24,32,215),size=15,bold=True,anchor='la'):
    f=F(size,bold); x,y=xy
    b=d.textbbox((x,y),text,font=f,anchor=anchor); pad=5*S
    d.rounded_rectangle((b[0]-pad,b[1]-pad,b[2]+pad,b[3]+pad),radius=4*S,fill=bg)
    d.text((x,y),text,font=f,fill=fill,anchor=anchor)
def title(d,img,t1,t2):
    d.rectangle((0,0,img.width,46*S),fill=(15,18,24,225))
    d.text((14*S,8*S),t1,font=F(17,True),fill=(255,255,255))
    d.text((14*S,28*S),t2,font=F(12),fill=(210,214,222))

L,W,G=1.640,1.000,0.020
Wold=14*L+13*G; Hold=3*W+2*G

# ---------- Figure 1: existing LG layout ----------
im=base.copy().convert('RGBA'); ov=Image.new('RGBA',im.size,(0,0,0,0)); d=ImageDraw.Draw(ov)
for r in range(3):
    for c in range(14):
        q=quad(c*(L+G),r*(W+G),L,W)
        d.polygon(q,fill=(0,200,255,38),outline=(0,230,255,255),width=2*S)
# column numbers on the bottom row (every module) and row labels at the far end
for c in range(14):
    x,y=P(c*(L+G)+L/2,W/2)
    if c>=2: d.text((x,y),str(c+1),font=F(11,True),fill=(255,255,255),anchor='mm')
label(d,(P(0,Hold)[0]-6*S,P(0,Hold)[1]-38*S),'Far end',size=12,bold=False)
label(d,(P(Wold*0.36,Hold)[0],P(Wold*0.36,Hold)[1]-58*S),'3 rows × 14 LG 285 W, landscape = 42 modules, 11.97 kW DC',size=14)
label(d,(P(Wold*0.36,Hold)[0],P(Wold*0.36,Hold)[1]-30*S),'Array 23.2 m × 3.04 m (along slope); ~28 N–S rails on front/rear pipes',size=12,bold=False)
x,y=P(Wold,-0.05); label(d,(x-10*S,y+40*S),'Bottom row numbered 1–14 from the far end',size=12,bold=False,anchor='ra')
title(d,im,'Existing array (2016): layout traced from the owner’s-manual photo',
      'Perspective transform fitted to 5 reference points (≤2 px residual). Overlay is to scale on the array plane.')
out=Image.alpha_composite(im,ov).convert('RGB').resize((base.width//S,base.height//S),Image.LANCZOS)
out.save('fig1_existing_overlay.jpg',quality=90)

# ---------- Figure 2: proposed LONGi 3 x 10 with strings ----------
LL,WW=2.382,1.134
ncol=10; Wnew=ncol*LL+(ncol-1)*G; Hnew=3*WW+2*G
u0=(Wold-Wnew)/2; v0=(Hold-Hnew)/2
COL={'S1':(245,158,11),'S2':(220,38,38),'S3':(37,99,235),'S4':(16,185,129)}
# string assignment: rows r=0 bottom, 1 middle, 2 top; columns c=0 far end .. 9 near end
def string_of(r,c):
    if r==2 and c<8: return 'S1'
    if r==1 and c<8: return 'S2'
    if r==0 and c<7: return 'S3'
    return 'S4'
im=base.copy().convert('RGBA'); ov=Image.new('RGBA',im.size,(0,0,0,0)); d=ImageDraw.Draw(ov)
# old outline (dashed)
oq=quad(0,0,Wold,Hold)
for a,b in zip(oq,oq[1:]+oq[:1]):
    n=40
    for k in range(0,n,2):
        p0=(a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n); p1=(a[0]+(b[0]-a[0])*(k+1)/n,a[1]+(b[1]-a[1])*(k+1)/n)
        d.line([p0,p1],fill=(255,255,255,230),width=2*S)
for r in range(3):
    for c in range(ncol):
        s=string_of(r,c); col=COL[s]
        q=quad(u0+c*(LL+G),v0+r*(WW+G),LL,WW)
        d.polygon(q,fill=col+(95,),outline=col+(255,),width=2*S)
        x,y=P(u0+c*(LL+G)+LL/2,v0+r*(WW+G)+WW/2)
        if c>=2: d.text((x,y),s,font=F(11,True),fill=(255,255,255),anchor='mm')
yl=P(Wold*0.30,Hnew)[1]
label(d,(P(Wold*0.30,Hnew)[0],yl-62*S),'Proposed: 3 rows × 10 LONGi Hi-MO X10 650 W, landscape = 30 modules, 19.5 kW DC',size=14)
label(d,(P(Wold*0.30,Hnew)[0],yl-34*S),'24.0 m × 3.44 m: +0.39 m each end, +0.40 m up-slope (dashed = existing LG outline)',size=12,bold=False)
lx,ly=30*S,(base.height-150*S)
items=[('S1','SMA #1 SB5000TL-US-22: 8 modules (top row 1–8)'),
       ('S2','SMA #2 SB5000TL-US-22: 8 modules (middle row 1–8)'),
       ('S3','Tesla Solar Inverter 7.6, MPPT 1+2: 7 modules (bottom row 1–7)'),
       ('S4','Tesla Solar Inverter 7.6, MPPT 3+4: 7 modules (near-end block)')]
d.rounded_rectangle((lx-8*S,ly-10*S,lx+470*S,ly+122*S),radius=6*S,fill=(15,18,24,215))
for i,(s,t) in enumerate(items):
    y=ly+i*28*S
    d.rectangle((lx,y,lx+22*S,y+16*S),fill=COL[s]+(255,))
    d.text((lx+30*S,y),f'{s}  {t}',font=F(12,True if i==0 else False),fill=(255,255,255))
title(d,im,'Proposed layout: 30 LONGi 650 W modules on the existing racking (option A stringing)',
      'Same perspective transform. Modules are drawn to scale; the near-end top corner lies outside the photo frame.')
out=Image.alpha_composite(im,ov).convert('RGB').resize((base.width//S,base.height//S),Image.LANCZOS)
out.save('fig2_proposed_overlay.jpg',quality=90)
print('ok')
