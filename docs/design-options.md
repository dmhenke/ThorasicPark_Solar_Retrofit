# Powerwall 2 retrofit: design options

As of December 15, 2026. The site (`index.html`) presents the same content with a chart.

## Constraints

- **Third-party PV per Powerwall:** at most 7.68 kW AC inside the backup circuit. PV outside the backup circuit is limited only by the utility.
- **SMA SB5000TL-US-22:** not supported by SMA for frequency-shift curtailment in an outage, so both SMAs go on the grid side of the Gateway.
- **Victron MultiPlus-II:** not recommended. It cannot use the Powerwall 2 as a battery, it cannot share the backup bus with the Powerwall, and its US listing is UL 1741 without Supplement SA/SB.
- **Federal 25D credit:** none for expenditures after December 31, 2025.
- **Duke Energy:** legacy Rider NM customers move to Rider NMB in January 2027, and Rider NMB closes to new applications on December 31, 2026.

## Budget configuration

- 42 × 435 W TOPCon modules, 18.27 kW DC.
- 2 × SMA SB5000TL-US-22 (kept), each taking one string of 12 modules: Voc cold 520 V, Vmp hot 337 V, 5.22 kW DC.
- 9 × APsystems DS3 (880 VA) on the remaining 18 modules.
- Backup side: 8 DS3 = 7.04 kW. Grid side: 2 SMA + 1 DS3 = 10.88 kW. Total 17.92 kW AC, no clipping.

## Optimal configuration

- The same 42 modules.
- 42 × Enphase IQ8P (475 VA). Backup side: 16 units = 7.60 kW. Grid side: 26 units = 12.35 kW. Total 19.95 kW AC.
- Lower-cost variant: 21 × DS3, 18.48 kW AC.

## Energy (median kWh/yr, 90% interval)

| Scenario | Median | 90% interval |
|---|---:|---:|
| Current LG array | 13,160 | 11,840–14,490 |
| Budget | 21,270 | 19,170–23,380 |
| Optimal (IQ8P) | 21,350 | 19,250–23,470 |
| Variant (21 DS3) | 21,240 | 19,150–23,350 |

Optimal minus budget: +79 kWh/yr (−26 to +184). Budget minus current array: +8,110 kWh/yr (+7,272 to +8,959).

## Open items

1. Which side of the Gateway the SMAs land on today.
2. Whether Duke counts the Powerwall toward the 20 kW inverter-process limit.
3. Clamp zones of the new modules against the existing rail spacing.
4. Whether the Tesla app needs a separate solar meter with solar on both sides of the Gateway.
5. The rapid-shutdown exemption for the ground mount, to be confirmed with the AHJ.

## Plan update: LONGi Hi-MO X10 Scientist 650 W with string inverters

Module: LR7-72HVD-650M, 2382 × 1134 mm, 33.5 kg, Voc 54.22 V, Imp 14.49 A. Microinverters clip heavily at this module size (DS3 DC/AC 1.48; IQ8P 1.37), so the options below use string inverters.

**Fit on the existing racking.** The LG layout is unconfirmed. If it is 3 × 14 landscape, 30 modules fit (3 × 10 landscape, with up to 0.4 m of overhang per side). If it is 2 × 21 portrait, 27 fit (3 × 9). Without three landscape rows, the range is 16–20 modules. Check the clamp zones, the higher weight (1,005 kg against 706 kg) and the larger wind area (81 m² against 69 m²).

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

Both inverters are the SB 5000TL-US-22. The original system was interconnected as 11.97 kW DC and 9.576 kW net AC. Datasheet values at 240 V: max usable DC 5,300 W; max DC voltage 600 V; rated MPPT range 175–480 V; 2 trackers at 15 A each; AC 5,000 W; grid trip window 59.3–60.5 Hz; certified UL 1741 / IEEE 1547 (no SA/SB).

- **One string of 8 per inverter fits:** 468 V cold, 309–402 V Vmp, 5.2 kW DC. A string of 9 would exceed the 5.3 kW limit.
- **Brief current clipping is likely.** Rear-side gain lifts Imp to about 14.9–15.7 A against the 15 A limit, so expect under 1%/yr of clipping.
- **Both inverters go on the grid side of the Gateway.** They trip when the Powerwall shifts frequency in an outage. Neither manual shows how they connect to the Gateway today, so confirm on site.
- **Tesla Solar Inverter 7.6 on the backup side takes the rest:** 2 strings of 7 if 30 modules fit (DC/AC 1.20), or 6 + 5 if 27 fit (DC/AC 0.94).
- **Interconnection:** ask Duke whether the existing UL 1741 inverters (no SB) can stay on a modified application.
# Powerwall 2 retrofit: design options

As of December 15, 2026. The site (`index.html`) presents the same content with a chart.

## Constraints

- **Third-party PV per Powerwall:** at most 7.68 kW AC inside the backup circuit. PV outside the backup circuit is limited only by the utility.
- **SMA SB5000TL-US-22:** not supported by SMA for frequency-shift curtailment in an outage, so both SMAs go on the grid side of the Gateway.
- **Victron MultiPlus-II:** not recommended. It cannot use the Powerwall 2 as a battery, it cannot share the backup bus with the Powerwall, and its US listing is UL 1741 without Supplement SA/SB.
- **Federal 25D credit:** none for expenditures after December 31, 2025.
- **Duke Energy:** legacy Rider NM customers move to Rider NMB in January 2027, and Rider NMB closes to new applications on December 31, 2026.

## Budget configuration

- 42 × 435 W TOPCon modules, 18.27 kW DC.
- 2 × SMA SB5000TL-US-22 (kept), each taking one string of 12 modules: Voc cold 520 V, Vmp hot 337 V, 5.22 kW DC.
- 9 × APsystems DS3 (880 VA) on the remaining 18 modules.
- Backup side: 8 DS3 = 7.04 kW. Grid side: 2 SMA + 1 DS3 = 10.88 kW. Total 17.92 kW AC, no clipping.

## Optimal configuration

- The same 42 modules.
- 42 × Enphase IQ8P (475 VA). Backup side: 16 units = 7.60 kW. Grid side: 26 units = 12.35 kW. Total 19.95 kW AC.
- Lower-cost variant: 21 × DS3, 18.48 kW AC.

## Energy (median kWh/yr, 90% interval)

| Scenario | Median | 90% interval |
|---|---:|---:|
| Current LG array | 13,160 | 11,840–14,490 |
| Budget | 21,270 | 19,170–23,380 |
| Optimal (IQ8P) | 21,350 | 19,250–23,470 |
| Variant (21 DS3) | 21,240 | 19,150–23,350 |

Optimal minus budget: +79 kWh/yr (−26 to +184). Budget minus current array: +8,110 kWh/yr (+7,272 to +8,959).

## Open items

1. Which side of the Gateway the SMAs land on today.
2. Whether Duke counts the Powerwall toward the 20 kW inverter-process limit.
3. Clamp zones of the new modules against the existing rail spacing.
4. Whether the Tesla app needs a separate solar meter with solar on both sides of the Gateway.
5. The rapid-shutdown exemption for the ground mount, to be confirmed with the AHJ.
