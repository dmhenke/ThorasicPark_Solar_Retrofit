# Powerwall 2 retrofit: design options (LONGi Hi-MO X10 650 W)

As of January 1, 2027. The goal is maximum output with all-new modules; household use does not set the size. The current plan is 30 Trina Vertex N 630 W in three rows on extended rails; the three-row LONGi Hi-MO X10 design below is plan A. The site (`index.html`) presents the same content with a chart.

## Constraints

- **Third-party PV per Powerwall:** at most 7.68 kW AC inside the backup circuit. PV outside the backup circuit is limited only by the utility.
- **SMA SB5000TL-US-22:** not supported by SMA for frequency-shift curtailment in an outage, so both SMAs go on the grid side of the Gateway.
- **Victron MultiPlus-II:** not recommended. It cannot use the Powerwall 2 as a battery, it cannot share the backup bus with the Powerwall, and its US listing is UL 1741 without Supplement SA/SB.
- **Federal 25D credit:** none for expenditures after December 31, 2025.
- **Duke Energy:** legacy Rider NM customers move to Rider NMB in January 2027 [automatically](https://www.duke-energy.com/home/products/renewable-energy/nc-solar-net-metering), for [up to 15 years from the original application](https://publicstaff.nc.gov/public-staff-divisions/energy-division/electric-section/net-metering). That application is dated December 2015, so the term should end around December 2030. Duke's FAQ says [a larger system does not affect grandfathering](https://www.duke-energy.com/business/products/renewables/generate-your-own/utility-scale-interconnection), but it does not cover changes made after December 31, 2026, when Rider NMB closes to new applications. Get the answer in writing.

## Open items

1. Which side of the Gateway the SMAs land on today. Follow the cable that leaves the 60 A fused disconnect.
2. Whether Duke counts the Powerwall toward the 20 kW inverter-process limit.
3. Clamp zones of the new modules against the existing rail spacing.
4. Whether the Tesla app needs a separate solar meter with solar on both sides of the Gateway.
5. The rapid-shutdown exemption for the ground mount, to be confirmed with the AHJ.
6. Whether an upgrade filed in 2027 stays on Rider NMB (in writing from Duke).
7. Actual yearly production since 2021, which settles the two 2015 estimates (below).
8. The current rating of the junction box terminal block, and the insulation resistance of the four DC circuits.

## Existing system, confirmed from the 2015–2016 permit set

One-line schematic with conductor schedule: [`figures/schematic_existing.svg`](../figures/schematic_existing.svg), drawn by `figures/schematic_existing.py`.

| Item | Documented |
|---|---|
| Modules | 42 × LG285N1C-G3, 11.97 kW DC, 30° tilt, due south |
| Strings | 2 × 10 and 2 × 11, one per SMA input (11 + 10 per inverter follows from the DC disconnect label) |
| DC wiring | 10 AWG PV wire to a SolaDeck 0786 junction box, then 8 × 10 AWG THWN-2 in one 3/4 in EMT |
| Inverters | 2 × SB5000TL-US-22, 22 A each, on 10 AWG; one Secure Power outlet each |
| AC side | 125 A main-lug load center, 6 AWG, 60 A fused disconnect, taps in the 200 A service panel |
| Approvals | Requested December 2015 (10 kW AC maximum export); inspections passed February 5, 2016; energizing approved February 24, 2016 |

**What it settles** (R model, section v13):
- **DC wiring can probably be reused.** Each LONGi string needs 18.9–20.4 A of derated ampacity against about 25.5 A available. The conduit holds the four circuits that options A, B, E and P need, but no fifth.
- **The AC feeder is full with the two SMAs** (44 A × 1.25 = 55 A on 60 A fuses). Option A's Tesla inverter needs its own circuit, as planned. Option B at full power needs 80 A and cannot reuse it.
- **The taps are probably ahead of the main breaker**, because a 200 A panel with a 200 A main normally allows only a 40 A solar breaker. The drawing does not say.
- **Not covered:** the 2021 Powerwall work, so the Gateway's position is still unknown.

**Two production estimates.** The state filing says 14,171 kWh/yr (used in this model); the Duke application says 17,698. With the higher one, every energy figure rises 25%: option A gives 30,570 kWh/yr (90%: 27,470–33,690) and today's array 16,430. The ranking does not change, and $ per first-year kWh falls about 20%.

## Maximum output: the current plan

Model: `analysis/retrofit_calcs.R`, section v20. The site (`index.html#max-output`) has the parts list and links. Medians with 90% intervals, self-managed, extended rails.

| Option | DC | kWh/yr (90%) | Project (90%) | Status |
|---|---:|---:|---:|---|
| 36 Trina 630 W, 4 × 9 | 22.7 kW | 27,730 (24,910–30,580) | $21,130 (18,840–23,420) plus any footing work | Screening only; engineer must approve |
| 30 LONGi 650 W, 3 × 10 | 19.5 kW | 24,480 (21,990–26,980) | $17,760 (15,400–20,120) | Blocked: UL status, racking list, US stock |
| 30 Jinko 635 W, 3 × 10 | 19.1 kW | 23,640 (21,240–26,060) | $17,850 (16,340–19,370) | Backup; listed in stock |
| **30 Trina 630 W, 3 × 10** | **18.9 kW** | **23,450 (21,070–25,850)** | **$16,370 (14,650–18,090)** | **Lead choice; confirm stock** |
| 36 Qcells 410 W, 3 × 12 | 14.8 kW | 16,620 (14,960–18,280) | $10,580 (9,110–12,060) | Lowest cost |

- **Strings:** 8 + 8 on the Sunny Boys, 7 + 7 on a Tesla Solar Inverter 7.6 with jumpered inputs, on the four existing circuits.
- **Current:** 15.5 A, or 16.0–16.7 A with rear-side gain, against the Sunny Boys' 15 A; 0.5–3% loss assumed on those strings.
- **Clamps:** 420–520 mm from each module end.
- **Duke's size rule:** net metering is capped at 20 kW AC or the home's estimated maximum demand. By that formula, 17.6 kW needs 20,040 kWh of use a year and 20 kW needs 22,780.

## Lower-cost alternatives on the existing rails

### Three rows on the measured rails

The owner measured the rails at **3.36 m** on January 1, 2027, replacing a 3.18–3.30 m photo estimate. Three rows of modules up to about 1,090 mm wide fit without new rails; three rows of 1,134 mm modules need 3.49 m and do not. Model: section v17. Medians with 90% intervals, self-managed.

| Option (36 modules, 3 × 12) | Inverters | kWh/yr (90%) | Project (90%) | $ per first-year kWh |
|---|---|---:|---:|---:|
| **Qcells Q.PEAK DUO BLK ML-G10+ 410 W, 14.8 kW** | 2 existing SMA, 4 strings of 9; 2–5% clipping assumed | 16,620 (14,960–18,280) | $10,580 (9,110–12,060) | 0.64 |
| The same modules | 2 SMA (11 each) + Tesla 7.6 (7 + 7) | 17,220 (15,520–18,930) | $14,500 (12,760–16,240) | 0.84 |
| REC Alpha Pure 2 430 W, 15.5 kW | 2 SMA (11 each) + Tesla 7.6 (7 + 7) | 18,450 (16,620–20,280) | $19,410 (17,750–21,070) | 1.05 |

- **First choice: Qcells on the existing inverters, if 36 can be bought at $0.53/W ($216 each) or less.** Otherwise the Jinko below. Qcells makes about 2,070 kWh/yr more (1,600–2,570) for about $720 more (−350 to 1,780).
- **Prices on January 1, 2027:** Qcells $167.28 each on clearance ($0.41/W) and 32 for $6,112 ($0.47/W); $0.79/W elsewhere. REC was out of stock at the dealers checked.
- **Confirm first:** 36 in stock, the warranty on clearance stock, clamp positions, SMA's view of 7.4 kW DC per inverter, and a structural check (792 kg against 706 kg today).

### Large modules in two rows

Model: `analysis/retrofit_calcs.R`, sections v14 and v15. Medians with 90% intervals; self-managed cost with US-stock modules. The two-row options reuse the existing rails, four DC circuits and both Sunny Boys.

| Rank | Module | Layout / DC | East–west fit | kWh/yr (90%) | Project (90%) | US supply on January 1, 2027 |
|---|---|---:|---|---:|---:|---|
| **1** | Jinko Eagle G6B 590 W, JKM590N-72HL4-BDV (TOPCon, 2278 × 1134 mm) | 2 × 10 / 11.8 kW | 0.13 m inside each end | 14,540 (13,060–16,030) | $9,870 (8,700–11,030) | Listed as available at two dealers, $331–342 |
| **2** | Canadian Solar CS6.2-66TB-620HR (TOPCon, 2382 × 1134 mm) | 2 × 10 / 12.4 kW | 0.39 m past each end | 15,160 (13,620–16,720) | $10,810 (9,720–11,910) | 360 listed at one dealer, $370.50 |
| **3** | LONGi Hi-MO X10 650 W, LR7-72HVD-650M (back contact) | 2 × 10 / 13.0 kW | 0.39 m past each end | 15,890 (14,270–17,540) | $9,990 (8,340–11,650), price assumed | None confirmed |
| More output | Jinko Eagle G6B 590 W | 3 × 10 / 17.7 kW | 0.13 m inside each end | 22,110 (19,870–24,370) | $18,970 (17,030–20,920) | As rank 1; needs 3.49 m rails and a third inverter |

- **Diagnose first.** Rank 1 makes only about 10% more than today's array would if healthy (13,160 kWh/yr). A failed string circuit would limit new modules too.
- **Why Jinko leads among the two-row modules:** it stays inside the present outline, and its 13.8–14.4 A with rear-side gain is under the Sunny Boys' 15 A limit. The other two reach 14.9–15.6 A.
- **LONGi moves to first** if UL-listed stock already in the US turns up at $0.50/W or less.
- **Buy from a US dealer.** A new Alibaba import of 22 Jinko modules comes to about $10,880 after duty, against about $6,870 for 20 from US stock with freight.
- **TOPCon caveats:** weaker damp-heat results in lab tests (choose glass-glass), and First Solar's patent suits continue in federal court, although it moved to withdraw its import complaint in September 2026.

## Design: LONGi Hi-MO X10 Scientist 650 W on string inverters

Module: LR7-72HVD-650M, 2382 × 1134 mm, 33.5 kg, Voc 54.22 V, Imp 14.49 A. Microinverters clip heavily at this module size (DS3 DC/AC 1.48; IQ8P 1.37), so the options below use string inverters.

**Fit on the existing racking.** The LG layout is 3 × 14 landscape on 3.36 m rails. Up to 30 modules fit (3 × 10 landscape, with up to 0.4 m of overhang per side), but three rows need rails of about 3.5 m. On the existing rails, the limit is 20 modules in two rows. Check the clamp zones, the higher weight (1,005 kg against 706 kg) and the larger wind area (81 m² against 69 m²).

**Stringing.** At −14 °C, Voc is 58.45 V per module, so a 600 V string takes at most 10. The SMA SB5000TL-US-22 (15 A per MPPT) takes one string of 8. The Tesla Solar Inverter needs two MPPTs jumpered (26 A) per string. The SMA US-41 series (10 A) and Fronius GEN24 MPPT2 (12 A) are current-limited.

| Option (30 modules) | AC | Median kWh/yr (90%) |
|---|---:|---:|
| A. 2 SMA (2 × 8, grid side) + Tesla SI 7.6 (2 × 7, backup side) — recommended | 17.6 kW | 24,480 (21,990–26,980) |
| B. 2 × Tesla SI 7.6 | 15.2 kW | 24,450 (21,970–26,950) |
| C. 2 SMA + Victron MPPT → 48 V battery → 2 × MultiPlus-II | 18.0 kW | 24,010 (21,580–26,470) |
| D. 15 × DS3 microinverters (comparison) | 13.2 kW | 22,680 (20,340–25,060) |

**Victron.** Victron has no PV-to-AC grid-tie inverter. It needs its own battery, it cannot act as the Powerwall's controller (only Tesla devices can), it loses 4–6% in conversion, and its UL 1741 listing lacks Supplement SB. Not recommended.

**Tesla Solar Inverter.** It is excluded from the Powerwall's 7.68 kW cap on third-party solar, so it can sit on the backup side, and the Gateway controls it directly.

## Reusing the existing Sunny Boys (checked against the owner's manual)

Both inverters are the SB 5000TL-US-22. The original system was interconnected as 11.97 kW DC with a 10 kW AC maximum export (the state filing lists 9.576 kW net AC). Datasheet values at 240 V: max usable DC 5,300 W; max DC voltage 600 V; rated MPPT range 175–480 V; 2 trackers at 15 A each; AC 5,000 W; grid trip window 59.3–60.5 Hz; certified UL 1741 / IEEE 1547 (no SA/SB).

- **One string of 8 per inverter fits:** 468 V cold, 309–402 V Vmp, 5.2 kW DC. A string of 9 would exceed the 5.3 kW limit.
- **Brief current clipping is likely.** Rear-side gain lifts Imp to about 14.9–15.7 A against the 15 A limit, so expect under 1%/yr of clipping.
- **Both inverters go on the grid side of the Gateway.** They trip when the Powerwall shifts frequency in an outage. No document shows how they connect to the Gateway today, so confirm on site.
- **Tesla Solar Inverter 7.6 on the backup side takes the rest:** 2 strings of 7 if 30 modules fit (DC/AC 1.20), or 6 + 5 if 27 fit (DC/AC 0.94).
- **Interconnection:** ask Duke whether the existing UL 1741 inverters (no SB) can stay on a modified application.

## Cost estimates (30 modules, hardware plus install)

Monte Carlo over uniform line-item ranges (`analysis/retrofit_calcs.R`, section v7). Values are medians with 90% intervals, in USD.

| Option | Inverter system | Total project | Upfront $ per first-year kWh |
|---|---:|---:|---:|
| A. 2 SMA + Tesla SI 7.6 | 3,420 (2,740–4,100) | 16,230 (13,280–19,160) | 0.66 |
| B. 2 × Tesla SI 7.6 | 4,740 (3,790–5,680) | 17,550 (14,540–20,550) | 0.72 |
| C. 2 SMA + Victron (MPPT RS 450/200, 2 × MultiPlus-II, 10 kWh LFP, Cerbo GX) | 8,820 (8,050–9,600) | 21,640 (18,670–24,580) | 0.90 |
| D. 15 × DS3 | 3,970 (3,600–4,330) | 16,780 (13,890–19,650) | 0.74 |

Every total includes 30 LONGi modules at $0.25–0.50/W, racking changes and balance of system ($1.5–4k), and an electrician, permit and inspection ($1.5–4k): a median of $12,810 (90%: 9,960–15,660). The module price is an assumption, since no US retail quote was found. The Tesla commissioning, battery and ECU-R prices are also assumptions. No federal tax credit applies.

## Existing layout, confirmed from the owner's-manual photo

A perspective transform fitted to the manual's cover photo (residual ≤2 px) matches every module joint: **3 rows × 14 LG modules in landscape, 23.2 m × 3.04 m**, on a pipe-frame ground mount with north–south rails. About 28 rail end caps show along the front edge, roughly two per LG module at about 0.8 m average pitch (an estimate). Figures: `figures/fig1_existing_overlay.jpg` and `figures/fig2_proposed_overlay.jpg`.

| LONGi layout (landscape) | Modules | DC | Footprint | Racking work |
|---|---:|---:|---|---|
| **3 × 10 (maximum)** | **30** | **19.5 kW** | 24.0 × 3.44 m | Longer N–S rails, rails re-spaced to LONGi clamp zones, +0.39 m past each end |
| 3 × 9 | 27 | 17.6 kW | 21.6 × 3.44 m | Longer rails and re-spacing; within today's E–W extent |
| 3 × 8 (compact) | 24 | 15.6 kW | 19.2 × 3.44 m | As 3 × 9; suits a ~5 kW third inverter |
| 2 × 10 | 20 | 13.0 kW | 24.0 × 2.29 m | Existing rail length; +0.39 m past each end |

## Proposed wiring (option A, 30 modules)

- **S1:** top row, columns 1–8, to SMA #1, MPPT A.
- **S2:** middle row, columns 1–8, to SMA #2, MPPT A.
- **S3:** bottom row, columns 1–7, to Tesla Solar Inverter 7.6, MPPT 1+2 (jumpered).
- **S4:** the near-end block (bottom 8–10, middle 9–10, top 9–10), to Tesla Solar Inverter 7.6, MPPT 3+4 (jumpered).
- **AC side:** each SMA feeds a 30 A 2-pole breaker (10 AWG) in the existing 125 A PV load center, then passes through the existing 60 A fused disconnect to the Gateway's grid side. The Tesla inverter feeds a 40 A 2-pole breaker (8 AWG) on the Gateway's backup side.
- **DC home runs:** the four existing 10 AWG circuits, after testing (sizing current 23.7 A per string).

All conductor and breaker sizes are indicative.

## More inverter options (section v8 of the R model)

| Option | Third inverter | kWh/yr (90%) | Total project $ (90%) | $ per first-year kWh |
|---|---|---:|---:|---:|
| A | Tesla Solar Inverter 7.6 | 24,480 (21,990–26,980) | 16,230 (13,280–19,160) | 0.66 |
| **E** | Solis-1P7.6K-4G-US (14 A MPPTs, slight clipping) | 24,190 (21,730–26,670) | **15,280** (12,420–18,130) | **0.63** |
| F | 24 modules + Fronius Primo GEN24 5.0 (~5 kW) | 19,450 (17,480–21,430) | 13,600 (11,120–16,090) | 0.70 |
| G | EG4 18kPV beside the SMAs (grid side, no battery) | 24,350 (21,880–26,840) | 17,960 (15,040–20,880) | 0.74 |
| H | EG4 18kPV alone, SMAs retired (12 kW AC cap) | 21,910 (19,640–24,240) | 17,420 (14,510–20,320) | 0.79 |

- **E** is the cheapest way to finish 30 modules, but the Gateway can't control it or show it in the Tesla app.
- **F** has the lowest cost but gives up about 5,000 kWh/yr.
- **EG4 hybrids** duplicate the Powerwall's battery-inverter role and are poor value here. G's 22 kW nameplate also exceeds Duke's 20 kW simplified-review limit unless its output is capped.

## Original build and fewer-inverter options

**The original build.** The 2016 system used two SMA SB5000TL-US-22 inverters, as the one-line diagram and the Duke application confirm. They are **AC-coupled**: their outputs land in panels that the 2021 Tesla Backup Gateway meters and switches. They don't feed the Powerwall's own inverter (a Powerwall 2 has no DC input). Which Gateway side each is on is not documented.

| Option | Inverters | Solar during an outage | kWh/yr (90%) | Total project $ (90%) |
|---|---:|---|---:|---:|
| A: 2 SMA + Tesla SI 7.6 | 3 | 7.6 kW | 24,480 (21,990–26,980) | 16,230 (13,280–19,160) |
| **B: 2 × Tesla SI 7.6** | **2** | **15.2 kW (all modules)** | 24,450 (21,970–26,950) | 17,550 (14,560–20,540) |
| K: 2 SMA only, 16 modules | 2 | none | 12,980 (11,660–14,300) | 7,800 (6,020–9,580) |
| S: Sol-Ark 15K-2P-N | 1 | none (grid side) | 23,460 (21,050–25,870) | 19,620 (16,750–22,490) |
| X: EG4 FlexBOSS21 | 1 | none (grid side) | 23,670 (21,270–26,120) | 17,070 (14,210–19,910) |

- **B** is the best fewer-inverter design. It costs about $1,300 more than A.
- **K** produces about what the array makes today.
- **Single hybrids (S, X)** must sit on the grid side, so the Powerwall gets no solar during an outage.

## Side by side: installer re-panel proposal (Aug 2026) vs this plan

Model: `analysis/retrofit_calcs.R`, section v10. "Turnkey" adds $6,000–8,309 of contractor labor and 7.5% sales tax on hardware to this plan's self-managed cost.

| | Installer Q1 | Installer Q2 (quoted) | Plan A | Plan B | Plan E |
|---|---|---|---|---|---|
| Modules | 36 × Q.CELLS 410 W | 36 × Q.CELLS 410 W | 30 × LONGi 650 W | 30 × LONGi 650 W | 30 × LONGi 650 W |
| DC / AC | 14.76 / 10.0 kW | 14.76 / 11.4 kW | 19.5 / 17.6 kW | 19.5 / 15.2 kW | 19.5 / 17.6 kW |
| Inverters | 2 existing SMA | 2 Tesla SI 7.6 derated to 5.7 | 2 SMA + Tesla SI 7.6 | 2 Tesla SI 7.6 | 2 SMA + Solis 7.6K |
| Solar during an outage | undocumented | 11.4 kW | 7.6 kW | 15.2 kW | 7.6 kW |
| kWh/yr (90%) | 16,640 (14,990–18,300) | 17,380 (15,670–19,100) | 24,480 (21,990–26,980) | 24,450 (21,970–26,950) | 24,190 (21,730–26,670) |
| Price | ≈ $25,080 (derived) | $31,007 incl. tax | $16,240 self / $24,090 turnkey | $17,560 / $25,540 | $15,280 / $23,100 |
| $ per first-year kWh | 1.51 | 1.78 | 0.66 / 0.98 | 0.72 / 1.04 | 0.63 / 0.95 |
| Workmanship warranty | 5 yr | 5 yr | none if self-installed | none if self-installed | none if self-installed |

Questions for the installer:
1. How much would the 1.48 DC/AC ratio on the existing SMAs clip each year?
2. Is the 5.7 kW Tesla setting there to reuse the existing 60 A feeder? Two inverters at 24 A need exactly 60 A; two at 7.6 kW need 80 A. Tesla offers [the setting to avoid electrical upgrades](https://energylibrary.tesla.com/docs/Public/Solar/Inverter/InstallManual/en-us/GUID-F4AE4F3D-4786-4692-B32C-78805363ACDD.html).
3. The Tesla inverters are quoted at $2,758 each against $1,437–2,300 retail. Is that their best price?
4. Which exact Q.CELLS model is quoted? If it is the 1,045 mm wide Q.PEAK DUO ML-G10+, 3 × 12 = 36 modules need 3.23 m rails; the existing ones measure 3.36 m, so they fit.
5. Can the $125 LG claim admin fee be waived, as offered for the testing visit?
6. Is the 7.5% tax applied to labor as well as materials?

**Warranty status:**
- LG power output: active to about 2041. The floor in year 11 is 90.0% (256.5 W per module).
- LG product: 10 years, very likely expired in early 2026. The diagram, the Duke application and the datasheet all name the N1C-G3; only a heading in the manual says S1C-G4. Check one serial-number label.
- SMA inverters: expired in 2026.
- Installer workmanship: 5 years; the 2021 Powerwall work's coverage ends around the end of 2026.

**Before paying for per-panel testing:** check the Tesla production history and the SMA per-input readings, check for soiling, and run string-level I-V traces. On December 31, 2026 at 2:59 PM the inverters showed 1,633 and 1,597 W, about 60% of a clear-sky expectation. The owner reports almost no shade. The leading suspect is one lost string per inverter, to be confirmed with per-input volts and amps.

## Module sourcing: direct-import pallet vs buying in the US

No modules are in hand for this project; all will be bought new. For reference, the owner's September 2025 Alibaba purchase was 36 LONGi Hi-MO X10 bifacial modules (640–670 W) at $72 each plus about $2,500 shipping: $5,092, or $141 per module ($0.22/W). Only 30 fit the racking, which leaves 6 spares and works out to $0.26 per installed watt. Model: `analysis/retrofit_calcs.R`, section v11.

| Module source | 30 modules | $/installed W | Plan A self / turnkey | Plan B | Plan E |
|---|---:|---:|---:|---:|---:|
| M0 US distributor, assumed $0.25–0.50/W | $7,310 | 0.37 | $16,220 / $24,070 | $17,540 / $25,530 | $15,270 / $23,090 |
| **M1 pallet at Sep-2025 price** | **$5,590** | 0.29 | **$14,510 / $22,210** | **$15,820 / $23,670** | **$13,550 / $21,240** |
| M2 same pallet imported now from China (no AD/CVD) | $16,830 | 0.86 | $25,750 / $34,300 | $27,060 / $35,760 | $24,790 / $33,320 |
| M3 US stock at post-Dec 2026 prices ($0.40–0.60/W) | $9,750 | 0.50 | $18,660 / $26,690 | $19,980 / $28,140 | $17,710 / $25,710 |

**Duties on a China-origin pallet entering after Dec 4, 2026** (36 × 650 W at $72 each):
- Section 232 minimum import price of $0.38/W, charged as a specific duty when no qualifying US sale is certified: $8,892.
- Section 232 15% ad valorem: $389.
- Section 301 on Chinese cells and modules, 50%: $1,296.
- Section 301 forced-labor duty: 0–12.5%; whether it stacks on Section 232 goods is unclear.
- China-wide antidumping rate of 238.95% if it applies: about $6,190 more.

The Section 201 safeguard expired on Feb 6, 2026, and the IEEPA tariffs were struck down on Feb 20, 2026. If the 2025 entry paid IEEPA duties, ask the customs broker about a refund.

**Checks before buying a pallet:**
- A UL 61730 listing on the nameplate (export versions may carry IEC only).
- A usable LONGi warranty (grey-market modules may not have one).
- The power bin and part number against the string design (at most 8 in series, so 600 V is not at risk).
- Liftgate or forklift delivery for a pallet of about 1.3 t.

**What this shows:** the 2025 pallet price takes about $1,700 off each plan. It is only realistic for modules already inside the US before Dec 4, 2026. A new import costs more than the installer's entire quote.

## Recycling and disposal of the 42 existing panels

Start point: ZIP 27514. Model: `analysis/retrofit_calcs.R`, section v16. The site has the full contact details, rules and removal checklist.

**Recommendation:** test the panels, sell or donate the ones that pass, and recycle the rest. Call Metech Recycling in Creedmoor first. Keep every panel until the array is diagnosed, the LG output-warranty claim is settled in writing, and the new array has permission to operate.

**Load:** 706 kg (1,556 lb), 85 cubic feet, two pallets of 21.

| Option | Road miles, one way (est.) | Net cost for 42 (90%) | Status |
|---|---:|---:|---|
| Sell the good ones, recycle the rest | 30 | −$230 (−1,090 to 500) | Assumes 15–32 pass and sell at $20–60 |
| Metech Recycling, Creedmoor, 919-528-6000 | 30 | $1,390 (820–1,960) | Recycles panels; homeowner terms to confirm |
| SolarPanelRecycling.com, Salisbury, 888-737-2635 | 100 | $1,470 (900–2,030) | Recycles panels; homeowner terms to confirm |
| Recycler pickup, two pallets | – | $1,730 (1,120–2,350) | Minimum load to confirm |
| Mecklenburg County drop-off, Charlotte | 140 | not estimated | Up to 10 panels; email first for more; began as a 2025 pilot |
| Donate working panels | varies | hauling only | Acceptance to confirm |
| Lined landfill | none confirmed | not estimated | Last resort |

- No recycler has quoted. The $15–45 per panel fee is a range from 2026 consumer guides. These costs are not in the project totals.
- **Landfill ban:** since December 1, 2026, [G.S. 130A-309.10(n)](https://www.ncleg.gov/EnactedLegislation/Statutes/HTML/BySection/Chapter_130A/GS_130A-309.10.html) bars solar panels from unlined landfills, including construction-and-demolition landfills. The Orange County landfill is a construction-and-demolition landfill.
- **Lead solder** can make older panels hazardous waste. Confirm household treatment with the state Hazardous Waste Section, 919-707-8200.
- **Quote Q2** lists labor to remove 42 panels but no disposal line. Ask who takes them, where, and at what price.

## Extending the racking

Only needed for three rows of 1,134 mm modules; the 36 Qcells fit the rails as they are. Rails measure 132 in (3.36 m). Three rows need at least 138 in, so the target is **140 in (3.56 m)**, 20 rails. Model: `analysis/retrofit_calcs.R`, section v18. The site (`index.html#rails`) has the full steps, a drawing and part links.

| Method | Main parts | Parts cost (90%) | Trade-off |
|---|---|---:|---|
| **1. Extend:** cut 24 existing rails and re-join them into 20, one splice each | 20 × BOSS XR1000-BOSS-01-M1 | $330 (270–400) | Cheapest; 20 joints, and old rails must be sound |
| **2. Replace:** cut 20 new 14 ft rails to 140 in | 20 × XR-1000-168A | $2,240 (1,750–2,730) | Simplest; no joints |

**Recommendation:** test one splice in an old rail. If it fits tightly and IronRidge accepts the re-use in writing, extend, which saves about $1,910 (1,410–2,410). Otherwise replace. Labor is excluded.

- **Splice rule:** anywhere except the outside cantilever (past the last pipe), so a stub on the rail end is not allowed.
- **Cut plan, per six rails:** two at 70/62 in, two at 78/54, two at 86/46. Join 70 + 70, 2 × (78 + 62) and 2 × (86 + 54) for five 140 in rails. Four sets make 20. The count of 28 existing rails comes from a photo.
- **Structure first:** three rows of Jinko add 12% area and 32% weight; LONGi adds 18% and 42%. IronRidge's North Carolina letter covers a four-row design with pipes 7.5 ft apart, modules up to 98.5 in long and 3 psf. Confirm with an engineer, including piers and footings.
- **Module approval:** the IronRidge manual lists the Jinko JKM590N-72HL4-BDV; the LONGi LR7-72HVD was not found.
- **East–west:** pipes probably do not need to grow. If they do, the overhang limit is 40% of the maximum pier spacing, with limits on where pipe may be joined.
- **If the check fails:** keep the rails and use the 36 Qcells or two rows of large modules.

## Needs for a 650 W class module (LONGi LR7-72HVD-650M or equivalent)

Model: `analysis/retrofit_calcs.R`, section v19. The site (`index.html#needs-650`) has the full list. Self-managed costs; modules assumed at $0.40–0.60/W.

| | 20 modules, two rows | 30 modules, three rows |
|---|---|---|
| Rails | 20 existing, moved sideways | 20 at 140 in, extended or new |
| Inverters and strings | 2 Sunny Boys, 4 strings of 5 | 2 Sunny Boys (8 + 8) + Tesla 7.6 (7 + 7) |
| Weight (today 706 kg) | 670 kg | 1,005 kg |
| kWh/yr (90%) | 15,890 (14,270–17,540) | 24,480 (21,990–26,980) |
| Project (90%) | $10,000 (8,350–11,660) | $17,760 (15,400–20,120) extended rails; $19,670 (17,250–22,070) new rails |

- **Count:** about 795 kWh/yr per module (713–877). Matching a healthy 2016 array takes 17 (16–18); 20,000 kWh/yr takes 26 (23–28).
- **Clamps:** 500–600 mm from each module end, so the outer rail stays 0.11–0.21 m inside today's edge and the pipes need no extension.
- **Against 36 Qcells:** 30 modules make about 7,850 kWh/yr more (6,880–8,890) for about $7,180 more (4,400–9,950); 20 modules make about 720 kWh/yr less (210–1,240) for a similar price.
- **Blocking issues:** the datasheet lists UL 61730 but LONGi's manual lists IEC only; the module was not found in the IronRidge list; no US stock was confirmed.

## Whole-home backup: option P (Powerwall 2 + Powerwall 3)

Requirement: a 200 A whole-house connection, no generator, and a 10 kW load held for at least 1 hour on batteries alone. Today's Powerwall 2 is limited to 5 kW. Since September 2026 (software 26.26 or later) Tesla supports one Powerwall 3 alongside up to four Powerwall 2 units. Model: `analysis/retrofit_calcs.R`, section v12; medians with 90% intervals. Schematic: `whole-home-backup.html#thorasicpark`.

| Option | Hours at 10 kW | kWh/yr | Total project $ |
|---|---:|---:|---:|
| **P. Powerwall 2 + Powerwall 3 (recommended)** | 2.38 (2.27–2.50) | 22,290 (19,930–24,730) | 27,400 (23,640–31,160) |
| P+. P plus one Expansion battery | 3.64 (3.50–3.79) | 22,780 (20,290–25,370) | 35,200 (31,140–39,270) |
| Y. EG4 FlexBOSS21 + GridBOSS + 2 × 16 kWh, Powerwall 2 retired | 2.38 (2.34–2.41) | 23,670 (21,270–26,120) | 29,880 (26,680–33,070) |

- **Stringing (P, P+):** S1 (8) on MPPT 1+2, S2 (8) on MPPT 5+6, S3 and S4 (7 each, in parallel) on MPPT 3+4. This needs a Powerwall 3 labeled 15 A per input.
- **Retired:** both Sunny Boys. No Tesla Solar Inverter is needed.
- **Confirm:** the Gateway is a Backup Gateway 2; how Duke counts battery nameplate toward its 20 kW and maximum-demand limits; which rider applies after December 31, 2026.
