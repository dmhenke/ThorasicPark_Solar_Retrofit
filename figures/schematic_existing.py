# One-line schematic of the EXISTING system. Source: installer's 2015 one-line diagram (sheets PV1.0, PV1.1;
# owner copy, not in this repo) and the 2021 Powerwall work order. Writes schematic_existing.svg.
# Letters A-J match the installer's feeder schedule. Solid = documented; dashed amber = undocumented.
INK, GR, GN, AM = '#1d2330', '#5b6472', '#047857', '#c2410c'
COL = ['#2563eb', '#dc2626', '#10b981', '#f59e0b']
o = []
def T(x, y, t, s=11, c=GR, a='start', b=0):
    o.append(f'<text x="{x}" y="{y}" font-size="{s}" fill="{c}" text-anchor="{a}"' + (' font-weight="600"' if b else '') + f'>{t}</text>')
def R(x, y, w, h, f='#ffffff', st=INK, d=''):
    o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="5" fill="{f}" stroke="{st}" stroke-width="1.4"' + (f' stroke-dasharray="{d}"' if d else '') + '/>')
def L(p, c=INK, w=1.6, d=''):
    o.append(f'<polyline points="{p}" fill="none" stroke="{c}" stroke-width="{w}"' + (f' stroke-dasharray="{d}"' if d else '') + '/>')
def tag(x, y, k):
    o.append(f'<circle cx="{x}" cy="{y}" r="10" fill="#ffffff" stroke="{INK}" stroke-width="1.3"/>'); T(x, y + 4, k, 11, INK, 'middle', 1)

o.append('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 870 1230" width="100%" role="img" aria-label="One-line schematic of the existing system: four strings of LG modules, a junction box, two SMA Sunny Boy inverters, a 125 amp load center, a 60 amp fused AC disconnect, the 200 amp service panel and the Duke meter, with the undocumented 2021 Tesla Gateway and Powerwall 2 shown dashed" font-family="system-ui, sans-serif">')
T(30, 26, 'Existing system one-line: 11.97 kW DC, 10.0 kW AC, 240 V single-phase', 15, INK, b=1)
T(30, 46, 'Circled letters match the schedule at the bottom. Solid = documented. Dashed = undocumented.', 12)

# strings, drawn electrically (the diagram does not show which physical modules form each string)
for i, n in enumerate((11, 10, 11, 10)):
    y, c, xr = 70 + 44 * i, COL[i], 776 - 30 * i
    T(30, y + 12, f'String {i+1}', 12, INK, b=1); T(30, y + 27, f'{n} in series, {n*285/1000:.3f} kW', 10.5)
    L(f'172,{y+13} 190,{y+13}', GN, 1.4, '7 3 2 3')
    for k in range(n):
        x = 190 + 40 * k
        o.append(f'<rect x="{x}" y="{y}" width="34" height="26" fill="{c}" fill-opacity="0.18" stroke="{c}" stroke-width="1.3"/>')
        if k < n - 1: L(f'{x+34},{y+13} {x+40},{y+13}', c, 1.8)
    xe = 190 + 40 * (n - 1) + 34
    L(f'{xe},{y+13} {xr},{y+13} {xr},262', c, 1.8)                       # one pole
    L(f'207,{y+26} 207,{y+33} {xr-8},{y+33} {xr-8},262', c, 1.8)         # return
T(660, 77, '+ / &#8722;', 10, GR, 'middle')
L('227,64 227,83', INK, 0.8, '2 2'); tag(227, 60, 'A'); L('172,83 172,283 600,283', GN, 1.4, '7 3 2 3'); tag(400, 283, 'B')
tag(797, 236, 'C'); L('787,236 678,236', INK, 0.8, '2 2')

R(600, 262, 200, 44); T(700, 280, 'Junction box at the array', 12, INK, 'middle', 1); T(700, 296, 'SolaDeck 0786, terminal block', 10.5, GR, 'middle')
L('700,306 700,342 170,342 170,376'); L('460,342 460,376'); tag(700, 325, 'D'); tag(315, 342, 'E')
T(716, 329, 'all 4 circuits in one conduit', 10.5)

for x, n, s in ((40, 1, 'Strings 1 and 2 (11 + 10)'), (330, 2, 'Strings 3 and 4 (11 + 10)')):
    R(x, 376, 260, 104); T(x+12, 395, f'Inverter {n}: SMA SB5000TL-US-22', 12, INK, b=1)
    T(x+12, 413, s, 11, INK); T(x+12, 429, 'One string per input, 15 A limit each')
    T(x+12, 445, '5.0 kW, 22 A AC, 600 V DC maximum'); T(x+12, 461, 'Built-in DC disconnect'); T(x+12, 474, 'Arc-fault protection (UL 1699B)', 10)
    L(f'{x+90},480 {x+90},584'); tag(x+90, 532, 'G')
    L(f'{x+205},480 {x+205},516'); tag(x+205, 499, 'F')
    R(x+150, 516, 110, 36); T(x+205, 531, 'Backup outlet', 11, INK, 'middle', 1); T(x+205, 545, '120 V, daytime only', 10, GR, 'middle')

R(40, 584, 550, 62); T(275, 610, 'PV load center: 125 A, main-lug', 12, INK, 'middle', 1); T(52, 636, 'Both outputs combine here: 44 A. One 2-pole breaker per inverter.', 10.5)
for x in (130, 420):
    R(x-34, 594, 68, 24, '#f1f2f4'); T(x, 610, '30 A max', 10.5, INK, 'middle')
L('300,646 300,678'); tag(300, 662, 'H')
R(40, 678, 550, 46); T(52, 697, 'AC disconnect: 2-pole with 60 A fuses, outdoor (NEMA 3R)', 12, INK, b=1); T(52, 714, 'Load: 44 A &#215; 1.25 = 55 A, so no room for another inverter', 10.5)
L('300,724 300,758'); tag(300, 741, 'I')
R(40, 758, 550, 62); T(52, 777, 'Service panel: 200 A main breaker (existing)', 12, INK, b=1); T(52, 794, 'PV joined by listed wire taps, not by a breaker', 10.5); T(52, 810, 'Side of the main breaker: not stated', 10.5, AM)
L('590,789 688,789'); tag(616, 789, 'J')
o.append(f'<circle cx="710" cy="789" r="22" fill="#ffffff" stroke="{INK}" stroke-width="1.5"/>'); T(710, 794, 'kWh', 11, INK, 'middle', 1)
L('732,789 780,789'); T(786, 786, 'Duke Energy', 11.5, INK, b=1); T(786, 801, 'grid')
T(710, 828, 'Bidirectional meter', 10.5, GR, 'middle')
L('110,820 110,842', GN); L('96,842 124,842', GN, 2); L('101,847 119,847', GN, 2); L('106,852 114,852', GN, 2); T(134, 848, 'Existing grounding system')

R(630, 392, 220, 240, 'none', AM, '6 4'); T(740, 411, 'Added 2021, no wiring diagram', 11, AM, 'middle', 1)
R(650, 424, 180, 48); T(740, 444, 'Tesla Powerwall 2', 12, INK, 'middle', 1); T(740, 461, '13.5 kWh, 5 kW', 10.5, GR, 'middle')
L('740,472 740,506'); R(650, 506, 180, 48); T(740, 526, 'Tesla Backup Gateway', 12, INK, 'middle', 1); T(740, 543, 'model to be read from label', 10.5, GR, 'middle')
T(740, 580, 'Position unknown: ahead of the', 10.5, AM, 'middle'); T(740, 595, 'service panel, or feeding a', 10.5, AM, 'middle'); T(740, 610, 'separate backup panel', 10.5, AM, 'middle')
L('660,632 660,789', AM, 1.6, '6 4'); T(670, 712, 'connects near here', 10.5, AM)

# conductor schedule and string ratings
def table(y, title, cols, rows):
    T(30, y, title, 12.5, INK, b=1); y += 20
    for x, h in cols: T(x, y, h, 10.5, GR, b=1)
    L(f'30,{y+6} 850,{y+6}', GR, 1)
    for row in rows:
        y += 19
        for (x, _), v in zip(cols, row): T(x, y, v, 11, INK)
    return y
y = table(890, 'Conductor schedule (all copper)', [(30, 'Run'), (62, 'From &#8594; to'), (330, 'Conductors'), (520, 'Ground'), (680, 'Conduit')], [
    ('A', 'Module to module', 'Factory leads', '&#8212;', '&#8212;'),
    ('B', 'Array ground to junction box', '&#8212;', '1 &#215; #6 bare', '&#8212;'),
    ('C', 'Each string to junction box', '2 &#215; #10 PV wire', '&#8212;', '&#8212;'),
    ('D', 'Junction box to inverter area', '8 &#215; #10 THWN-2', '1 &#215; #8 THWN-2', '3/4 in EMT'),
    ('E', 'To each inverter (DC)', '4 &#215; #10 THWN-2', '1 &#215; #8 THWN-2', '3/4 in EMT'),
    ('F', 'Inverter to backup outlet', '4 &#215; #14 THWN-2', '1 &#215; #14 THWN-2', '3/4 in liquid-tight'),
    ('G', 'Inverter to load center', '3 &#215; #10 THWN-2', '1 &#215; #10 THWN-2', '3/4 in EMT'),
    ('H', 'Load center to AC disconnect', '3 &#215; #6 THWN-2', '1 &#215; #10 THWN-2', '3/4 in EMT'),
    ('I', 'AC disconnect to service panel', '3 &#215; #6 THWN-2', 'none listed', '3/4 in PVC'),
    ('J', 'Service panel to meter', 'Existing', 'Existing', 'Existing')])
y = table(y + 34, 'String ratings (LG285N1C-G3)', [(30, 'String'), (180, 'Operating point'), (330, 'Maximum at &#8722;7.3 &#176;C'), (520, 'Maximum current'), (680, 'Power')], [
    ('11 modules', '347.6 V, 9.09 A', '472 V', '12.10 A', '3,135 W'), ('10 modules', '316.0 V, 9.09 A', '429 V', '12.10 A', '2,850 W')])
T(30, 1216, 'String-to-inverter pairing follows from the DC disconnect label (two strings, 472 V, 18.18 A). Not a stamped design; verify on site.', 10.5)
o.append('</svg>')
svg = '\n'.join(o)
if __name__ == '__main__':
    import os
    here = os.path.dirname(os.path.abspath(__file__))
    k = svg.index('>') + 1
    open(os.path.join(here, 'schematic_existing.svg'), 'w').write(svg[:k] + '<rect width="870" height="1230" fill="#ffffff"/>' + svg[k:])
