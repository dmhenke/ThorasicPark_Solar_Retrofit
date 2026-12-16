# Figure script for the ThorasicPark site. The source photo (cover of the private owner's manual) is not in this repo;
# extract it with: pdfimages -f 1 -l 1 -j "<manual>.pdf" p1  (image p1-001.jpg).
import numpy as np, cv2
# plane coords (u along row from FAR/left end, v up-slope from bottom), metres
L, W, G = 1.640, 1.000, 0.020
Wtot = 14*L + 13*G; Htot = 3*W + 2*G
plane = np.array([[0,0],[0,Htot],[Wtot,0],[Wtot,W+G/2],[Wtot,2*W+1.5*G]],np.float32)
img   = np.array([[80,400],[193,327],[921,549],[1032,440],[1130,347.5]],np.float32)
H,_ = cv2.findHomography(plane,img,0)
np.save('H.npy',H)
def P(u,v):
    p=H@np.array([u,v,1.0]); return p[:2]/p[2]
for name,(u,v),obs in zip(['BL','TL','BR','R1','R2'],plane,img): print(name, P(u,v).round(1), obs)
print('TR predicted', P(Wtot,Htot).round(1))
