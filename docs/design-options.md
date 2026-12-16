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
