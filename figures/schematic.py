# Figure script for the ThorasicPark site. The source photo (cover of the private owner's manual) is not in this repo;
# extract it with: pdfimages -f 1 -l 1 -j "<manual>.pdf" p1  (image p1-001.jpg).
LL,WW,G=2.382,1.134,0.020; s=34.0
x0,y0=30,82
COL={'S1':'#f59e0b','S2':'#dc2626','S3':'#2563eb','S4':'#10b981'}
def string_of(r,c):
    if r==2 and c<8: return 'S1'
    if r==1 and c<8: return 'S2'
    if r==0 and c<7: return 'S3'
    return 'S4'
def rect(r,c):
    x=x0+c*(LL+G)*s; y=y0+(2-r)*(WW+G)*s; return x,y,LL*s,WW*s
def ctr(r,c):
    x,y,w,h=rect(r,c); return x+w/2,y+h/2
order={'S1':[(2,c) for c in range(8)],'S2':[(1,c) for c in range(8)],
       'S3':[(0,c) for c in range(7)],'S4':[(0,7),(0,8),(0,9),(1,9),(1,8),(2,8),(2,9)]}
o=[]
W=870; Hh=640
o.append(f'<svg viewBox="0 0 {W} {Hh}" width="100%" role="img" aria-label="Plan-view schematic of the 30-module LONGi array, four strings, and the three inverters before the Tesla Gateway" font-family="system-ui, sans-serif">')
o.append('<defs><marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M0,0 L10,5 L0,10 z" fill="#1d2330"/></marker></defs>')
o.append(f'<text x="{x0}" y="26" font-size="15" font-weight="600" fill="#1d2330">Plan view (to scale, looking down on the array) &#8594; DC strings &#8594; inverters &#8594; AC to the Tesla Gateway</text>')
o.append(f'<text x="{x0}" y="46" font-size="12" fill="#5b6472">3 rows &#215; 10 LONGi Hi-MO X10 650 W, landscape, 24.0 m &#215; 3.44 m; up-slope is up; column 1 = far end in the photo.</text>')
o.append(f'<text x="{x0}" y="62" font-size="12" fill="#5b6472">Dashed rectangle = existing LG outline (23.2 m &#215; 3.04 m). Each coloured line is one series string; each arrow below is its +/&#8722; home-run pair.</text>')
# old outline
ow=(14*1.64+13*0.02)*s; oh=(3*1.0+2*0.02)*s; nw=(10*LL+9*G)*s; nh=(3*WW+2*G)*s
ox=x0+(nw-ow)/2; oy=y0+(nh-oh)/2
o.append(f'<rect x="{ox:.1f}" y="{oy:.1f}" width="{ow:.1f}" height="{oh:.1f}" fill="none" stroke="#1d2330" stroke-dasharray="5 4" stroke-width="1.2"/>')
for r in range(3):
    for c in range(10):
        x,y,w,h=rect(r,c); st=string_of(r,c)
        o.append(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" fill="{COL[st]}" fill-opacity="0.18" stroke="{COL[st]}" stroke-width="1.5"/>')
for st,seq in order.items():
    pts=' '.join(f'{ctr(*p)[0]:.1f},{ctr(*p)[1]:.1f}' for p in seq)
    o.append(f'<polyline points="{pts}" fill="none" stroke="{COL[st]}" stroke-width="2.2"/>')
    for k,p in enumerate(seq):
        cx,cy=ctr(*p); o.append(f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="3" fill="{COL[st]}"/>')
    (fx,fy),(lx,ly)=ctr(*seq[0]),ctr(*seq[-1])
    o.append(f'<text x="{fx-14:.1f}" y="{fy+4:.1f}" font-size="12" font-weight="700" fill="{COL[st]}" text-anchor="end">+</text>')
    o.append(f'<text x="{lx+10:.1f}" y="{ly+4:.1f}" font-size="12" font-weight="700" fill="{COL[st]}">&#8722;</text>')
    mx,my=ctr(*seq[len(seq)//2]); o.append(f'<text x="{mx:.1f}" y="{my-8:.1f}" font-size="11" font-weight="700" fill="#1d2330" text-anchor="middle">{st}</text>')
# column numbers
for c in range(10):
    x,y,w,h=rect(0,c); o.append(f'<text x="{x+w/2:.1f}" y="{y+h+13:.1f}" font-size="10" fill="#5b6472" text-anchor="middle">{c+1}</text>')
yb=y0+nh+22
o.append(f'<text x="{x0}" y="{yb+6}" font-size="11" fill="#5b6472">Home runs: reuse the 4 existing 10 AWG circuits (one 3/4 in conduit) after testing; extend S3 and S4 if the Tesla inverter is mounted elsewhere.</text>')
o.append(f'<text x="{x0}" y="{yb+21}" font-size="11" fill="#5b6472">No module-level rapid-shutdown devices on a freestanding ground mount (confirm with the AHJ).</text>')
# inverters
iy=yb+52; ih=118
inv=[('SMA #1 SB5000TL-US-22','Existing. S1: 1 &#215; 8 on MPPT A','5.2 kW DC / 5.0 kW AC',40,230,['S1']),
     ('SMA #2 SB5000TL-US-22','Existing. S2: 1 &#215; 8 on MPPT A','5.2 kW DC / 5.0 kW AC',285,230,['S2']),
     ('Tesla Solar Inverter 7.6 (new)','S3 on MPPT 1+2, S4 on MPPT 3+4 (jumpered, 26 A)','9.1 kW DC / 7.6 kW AC',540,300,['S3','S4'])]
for name,l1,l2,x,w,sts in inv:
    o.append(f'<rect x="{x}" y="{iy}" width="{w}" height="{ih}" rx="6" fill="#ffffff" stroke="#1d2330" stroke-width="1.5"/>')
    o.append(f'<text x="{x+10}" y="{iy+20}" font-size="12.5" font-weight="700" fill="#1d2330">{name}</text>')
    o.append(f'<text x="{x+10}" y="{iy+40}" font-size="11" fill="#1d2330">{l1}</text>')
    o.append(f'<text x="{x+10}" y="{iy+57}" font-size="11" fill="#1d2330">{l2}</text>')
    o.append(f'<text x="{x+10}" y="{iy+76}" font-size="10.5" fill="#5b6472">Integrated DC disconnect &#183; ' + ('trips at &gt;60.5 Hz' if 'SMA' in name else 'controlled by Gateway') + '</text>')
    o.append(f'<text x="{x+10}" y="{iy+93}" font-size="10.5" fill="#5b6472">' + ('AC out 22 A max &#8594; 30 A 2-pole, 10 AWG' if 'SMA' in name else 'AC out 32 A max &#8594; 40 A 2-pole, 8 AWG') + '</text>')
    for k,st in enumerate(sts):
        seq=order[st]; (lx,ly)=ctr(*seq[-1])
        tx=x+30+k*110; dx={'S1':-7,'S2':7}.get(st,0); hx=lx+dx
        o.append(f'<path d="M{hx:.1f},{ly+6:.1f} L{hx:.1f},{yb-10} M{hx:.1f},{yb+26} L{hx:.1f},{iy-16-6*k} L{tx},{iy-16-6*k} L{tx},{iy}" fill="none" stroke="{COL[st]}" stroke-width="2" stroke-dasharray="6 3" marker-end="url(#arr)"/>')
# AC side
ay=iy+ih+50
o.append(f'<rect x="40" y="{ay}" width="455" height="62" rx="6" fill="#f1f2f4" stroke="#1d2330"/>')
o.append(f'<text x="52" y="{ay+22}" font-size="12.5" font-weight="700" fill="#1d2330">Existing PV load center (125 A) and 60 A fused disconnect</text>')
o.append(f'<text x="52" y="{ay+42}" font-size="11" fill="#1d2330">2 &#215; 30 A 2-pole breakers &#8594; Gateway GRID (non-backup) side &#183; 10.0 kW AC</text>')
o.append(f'<rect x="540" y="{ay}" width="300" height="62" rx="6" fill="#ecfdf5" stroke="#047857"/>')
o.append(f'<text x="552" y="{ay+22}" font-size="12.5" font-weight="700" fill="#047857">40 A 2-pole breaker (backup side)</text>')
o.append(f'<text x="552" y="{ay+42}" font-size="11" fill="#1d2330">&#8594; to Gateway BACKUP side &#183; 7.6 kW AC</text>')
for x in (155,400):
    o.append(f'<line x1="{x}" y1="{iy+ih}" x2="{x}" y2="{ay-2}" stroke="#1d2330" stroke-width="2" marker-end="url(#arr)"/>')
o.append(f'<line x1="690" y1="{iy+ih}" x2="690" y2="{ay-2}" stroke="#047857" stroke-width="2" marker-end="url(#arr)"/>')
ny=ay+90
o.append(f'<text x="40" y="{ny}" font-size="11" fill="#5b6472">S1, S2: 8 &#215; 650 W = 5.2 kW; Voc 468 V at &#8722;14 &#176;C; Vmp 309&#8211;402 V.   S3, S4: 7 &#215; 650 W = 4.55 kW; Voc 409 V; Vmp 270&#8211;352 V.</text>')
o.append(f'<text x="40" y="{ny+17}" font-size="11" fill="#5b6472">Every string: Imp 14.49 A, Isc 15.14 A; DC conductor sizing current Isc &#215; 1.25 &#215; 1.25 = 23.7 A.</text>')
o.append(f'<text x="40" y="{ny+34}" font-size="11" fill="#5b6472">Conductor and breaker sizes are indicative; a licensed electrician sizes the final design for run length and code.</text>')
o.append('</svg>')
open('schematic.svg','w').write('\n'.join(o))
open('schematic_preview.html','w').write('<!DOCTYPE html><html><body style="background:#fff;margin:20px;max-width:920px">'+'\n'.join(o)+'</body></html>')
print('ok', len('\n'.join(o)))
