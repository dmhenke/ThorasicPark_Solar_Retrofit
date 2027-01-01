# ThorasicPark solar retrofit: string sizing, DC/AC ratios, and energy estimate
# Base R only. Assumptions are flagged; replace with measured values when known.
# Current design: LONGi Hi-MO X10 650 W (sections v5-v6). Sections v1-v4 model the dropped
# 435 W TOPCon / microinverter plans and are kept for reference only.

set.seed(27514)

## ---- Site / design constants -------------------------------------------
t_min_c  <- -14     # design low, approx. ASHRAE extreme annual mean min, RDU (ASSUMPTION; verify)
t_cell_hot <- 70    # hot cell temperature for min Vmp check (ground mount, open rack)
inv_vmax <- 600     # Tesla Solar Inverter max DC input (V)
inv_mppt_min <- 60  # Tesla MPPT lower bound (V)
inv_imp  <- 13      # Tesla max operating current per MPPT (A)
inv_isc  <- 17      # Tesla max short-circuit current per MPPT (A)
inv_dcac_max <- 1.7 # Tesla allowable DC/AC ratio

## ---- Modules -------------------------------------------------------------
mods <- data.frame(
  model  = c("LG285N1C-G3 (existing)", "Qcells Q.TRON BLK M-G2+ 435", "AIKO Neostar 2P A470-MAH54Mw"),
  pmax   = c(285, 435, 470),
  voc    = c(39.0, 39.60, 41.18),
  isc    = c(9.68, 13.82, 14.32),
  vmp    = c(31.6, 33.14, 34.74),
  imp    = c(9.09, 13.13, 13.54),
  b_voc  = c(-0.31, -0.24, -0.24),   # %/C
  g_pmax = c(-0.42, -0.30, -0.29),   # %/C
  a_isc  = c(0.03, 0.04, 0.05),      # %/C
  L_mm   = c(1640, 1722, 1757),
  W_mm   = c(1000, 1134, 1134),
  stringsAsFactors = FALSE
)
mods$area_m2   <- mods$L_mm * mods$W_mm / 1e6
mods$w_per_m2  <- mods$pmax / mods$area_m2
mods$voc_cold  <- mods$voc * (1 + mods$b_voc / 100 * (t_min_c - 25))
mods$max_series <- floor(inv_vmax / mods$voc_cold)
# Vmp temp coefficient approximated as gamma - alpha
mods$vmp_hot   <- mods$vmp * (1 + (mods$g_pmax - mods$a_isc) / 100 * (t_cell_hot - 25))
print(mods[, c("model","w_per_m2","voc_cold","max_series","vmp_hot")], digits = 4)

## ---- Array envelope (ASSUMED 3 rows x 14 landscape; confirm on site) -----
rows <- 3; cols <- 14; gap_mm <- 20
env <- function(L, W) c(width_m = (cols * L + (cols - 1) * gap_mm) / 1000,
                        height_m = (rows * W + (rows - 1) * gap_mm) / 1000)
env_tab <- t(sapply(seq_len(nrow(mods)), function(i) env(mods$L_mm[i], mods$W_mm[i])))
rownames(env_tab) <- mods$model
env_tab <- cbind(env_tab,
                 d_width_m  = env_tab[, "width_m"]  - env_tab[1, "width_m"],
                 d_height_m = env_tab[, "height_m"] - env_tab[1, "height_m"])
print(round(env_tab, 3))

## ---- Proposed stringing: 6 strings x 7 modules (each row split in half) --
n_series <- 7; n_strings <- 6
str_tab <- data.frame(
  model = mods$model[2:3],
  string_voc_cold = n_series * mods$voc_cold[2:3],
  string_vmp_hot  = n_series * mods$vmp_hot[2:3],
  imp_vs_limit    = mods$imp[2:3] / inv_imp,
  isc_vs_limit    = mods$isc[2:3] / inv_isc,
  dc_kw           = n_series * n_strings * mods$pmax[2:3] / 1000
)
print(str_tab, digits = 4)

## ---- Inverter pairings (AC kW) -------------------------------------------
pairings <- list(
  "2 x Tesla 5.0 (10.0 kW AC)" = c(5.0, 5.0),
  "2 x Tesla 5.7 (11.4 kW AC)" = c(5.7, 5.7),
  "Tesla 7.6 + 5.0 (12.6 kW AC)" = c(7.6, 5.0)
)
# modules per inverter: split 42 by AC share in whole 7-module strings
dcac <- do.call(rbind, lapply(names(pairings), function(p) {
  ac <- pairings[[p]]
  s1 <- if (ac[1] > ac[2]) 4 else 3; s2 <- n_strings - s1
  do.call(rbind, lapply(2:3, function(i) {
    dc1 <- s1 * n_series * mods$pmax[i] / 1000
    dc2 <- s2 * n_series * mods$pmax[i] / 1000
    data.frame(pairing = p, model = mods$model[i],
               ratio_inv1 = dc1 / ac[1], ratio_inv2 = dc2 / ac[2],
               ok = max(dc1 / ac[1], dc2 / ac[2]) <= inv_dcac_max)
  }))
}))
print(dcac, digits = 3)

## ---- Annual energy: Monte Carlo over uncertain inputs ---------------------
# Baseline specific yield from installer's 2015 projection: 14,171 kWh / 11.97 kWp
sy_nom <- 14171 / 11.97
N <- 1e5
sy        <- rnorm(N, sy_nom, 0.06 * sy_nom)         # site/model uncertainty (ASSUMPTION, 1 sd = 6%)
lg_deg    <- runif(N, 0.004, 0.008)                  # LG real-world degradation/yr
lg_age    <- 2026.9 - 2016.1
lg_state  <- (1 - 0.015) * (1 - lg_deg)^(lg_age - 1) # first-year loss ~1.5% then linear-ish
lg_kwh    <- 11.97 * sy * lg_state

temp_gain <- runif(N, 0.010, 0.020)  # better temp coeff + low light vs LG (ASSUMPTION)
yr1_loss  <- 0.015
clip <- function(ratio) {            # NC fixed-tilt clipping loss vs DC/AC (ASSUMPTION ranges)
  if (ratio <= 1.3) runif(N, 0.00, 0.01) else
  if (ratio <= 1.65) runif(N, 0.02, 0.05) else runif(N, 0.05, 0.09)
}
new_kwh <- function(dc_kw, ratio) dc_kw * sy * (1 + temp_gain) * (1 - yr1_loss) * (1 - clip(ratio))

q_dc <- 42 * 435 / 1000
scen <- list(
  "LG today (est.)"                 = lg_kwh,
  "Qcells x42 on 2x5.7 kW (1.60)"   = new_kwh(q_dc, 1.60),
  "Qcells x42 on 2x5.0 kW (1.83*)"  = new_kwh(q_dc, 1.83)
)
summ <- t(sapply(scen, function(x) c(median = median(x), lo90 = unname(quantile(x, 0.05)),
                                      hi90 = unname(quantile(x, 0.95)))))
print(round(summ, -1))
gain <- scen[[2]] - scen[[1]]
cat(sprintf("Gain (Qcells/2x5.7 vs LG today): median %.0f kWh/yr, 90%% interval %.0f to %.0f\n",
            median(gain), quantile(gain, .05), quantile(gain, .95)))
cat(sprintf("Ratio new/old: median %.2f, 90%% interval %.2f to %.2f\n",
            median(scen[[2]]/scen[[1]]), quantile(scen[[2]]/scen[[1]], .05), quantile(scen[[2]]/scen[[1]], .95)))

## ---- v2: uncapped / DIY scenarios ----------------------------------------
# APsystems DS3 (880 VA per 2 modules): DC/AC = 870/880 = 0.99 -> clipping only in rare
# over-irradiance events (ASSUMPTION 0-0.5%). Efficiency penalty vs Tesla CEC 98%: DS3 ~96.5%.
clip_none <- runif(N, 0, 0.005)
ds3_kwh  <- q_dc * sy * (1 + temp_gain) * (1 - yr1_loss) * (1 - clip_none) * (0.965 / 0.98)
# 2 x Tesla 7.6 kW: DC/AC 1.20 -> clipping 0-1%
t76_kwh  <- q_dc * sy * (1 + temp_gain) * (1 - yr1_loss) * (1 - runif(N, 0, 0.01))
scen2 <- list("Qcells x42 + 21 x APsystems DS3 (0.99)" = ds3_kwh,
              "Qcells x42 + 2 x Tesla 7.6 (1.20)"      = t76_kwh)
print(round(t(sapply(scen2, function(x) c(median = median(x), lo90 = unname(quantile(x, .05)),
                                          hi90 = unname(quantile(x, .95))))), -1))
d <- ds3_kwh - scen[[2]]
cat(sprintf("DS3 vs Tesla 2x5.7: median %+.0f kWh/yr (90%% %+.0f to %+.0f)\n", median(d), quantile(d,.05), quantile(d,.95)))
# AC / branch sizing for DS3 split across Powerwall backup limit (7.68 kW third-party per PW)
ds3_va <- 880; n_ds3 <- 21; per_branch <- 6   # 6 per 30 A #10 branch at 240 V (datasheet)
backup_units <- floor(7680 / ds3_va); grid_units <- n_ds3 - backup_units
feeder <- function(u) { a <- u * 3.7; c(units = u, kW = u * ds3_va / 1000, amps = a, ocpd_min = a * 1.25) }
print(rbind(backup_side = feeder(backup_units), grid_side = feeder(grid_units), total = feeder(n_ds3)))
cat(sprintf("Branches needed: backup %d, grid %d\n", ceiling(backup_units/per_branch), ceiling(grid_units/per_branch)))

## ---- v3: keep 2 x SMA SB5000TL-US-22 + add DS3 for the remainder ---------
# SMA: 12 Qcells each (1 string x 12, 5.22 kW <= 5.3 kW max usable DC) -> uncapped; CEC ~96.5-97% (ASSUMPTION)
# DS3: 18 Qcells on 9 units (7.92 kVA) -> uncapped
sma_mods <- 24; ds3_mods <- 42 - sma_mods
s_voc <- 12 * mods$voc_cold[2]; s_vmp_hot <- 12 * mods$vmp_hot[2]; s_vmp_stc <- 12 * mods$vmp[2]
cat(sprintf("SMA string of 12: Voc cold %.0f V (<600), Vmp STC %.0f V, Vmp hot %.0f V (MPP 175-480), DC %.2f kW (<=5.30)\n",
            s_voc, s_vmp_stc, s_vmp_hot, 12 * 435 / 1000))
eff_sma <- runif(N, 0.965, 0.970)
hyb_kwh <- (sma_mods * 0.435 * eff_sma / 0.98 + ds3_mods * 0.435 * 0.965 / 0.98) *
           sy * (1 + temp_gain) * (1 - yr1_loss) * (1 - clip_none)
cat(sprintf("Hybrid (2 SMA + 9 DS3): median %.0f kWh/yr, 90%% %.0f-%.0f\n",
            median(hyb_kwh), quantile(hyb_kwh, .05), quantile(hyb_kwh, .95)))
cat(sprintf("AC: 10.00 + %.2f = %.2f kW; DS3 feeder %.1f A cont., OCPD >= %.1f A\n",
            9 * 0.88, 10 + 9 * 0.88, 9 * 3.7, 9 * 3.7 * 1.25))

## ---- v4: Powerwall 2 retrofit options (budget vs optimal) ----------------
# PW2 rule: <= 7.68 kW AC third-party PV in backup circuit per Powerwall (smaller of AC or DC)
pw_limit <- 7.68
# Budget: 2 SMA (24 mods) + 9 DS3 (18 mods). 8 DS3 backup side, 1 DS3 + both SMA grid side.
b_backup <- 8 * 0.88; b_grid <- 10 + 1 * 0.88
# Optimal: 42 x Enphase IQ8P (475 VA each) -> backup side: max units with DC<=7.68 or AC<=7.68
iq8p_va <- 0.475; n_bk <- floor(pw_limit / iq8p_va)   # AC-limited count
o_backup <- n_bk * iq8p_va; o_grid <- (42 - n_bk) * iq8p_va
print(rbind(budget = c(backup_kW = b_backup, grid_kW = b_grid, total = b_backup + b_grid),
            optimal_IQ8P = c(o_backup, o_grid, o_backup + o_grid),
            optimal_DS3x21 = c(8 * 0.88, 13 * 0.88, 21 * 0.88)), digits = 4)
cat(sprintf("IQ8P units on backup side: %d (%d modules)\n", n_bk, n_bk))
eff_iq8p <- runif(N, 0.965, 0.975)  # CEC ~97% (ASSUMPTION; verify datasheet)
iq_kwh <- q_dc * sy * (1 + temp_gain) * (1 - yr1_loss) * (1 - clip_none) * (eff_iq8p / 0.98)
res <- list("Budget: 2 SMA + 9 DS3" = hyb_kwh, "Optimal: 42 IQ8P" = iq_kwh,
            "Alt: 21 DS3" = ds3_kwh, "LG today" = lg_kwh)
print(round(t(sapply(res, function(x) c(median = median(x), lo90 = unname(quantile(x, .05)),
                                        hi90 = unname(quantile(x, .95))))), -1))
dd <- iq_kwh - hyb_kwh
cat(sprintf("Optimal - Budget: median %+.0f kWh/yr (90%% %+.0f to %+.0f)\n", median(dd), quantile(dd,.05), quantile(dd,.95)))
g <- hyb_kwh - lg_kwh
cat(sprintf("Budget - LG today: median %+.0f kWh/yr (90%% %+.0f to %+.0f)\n", median(g), quantile(g,.05), quantile(g,.95)))

## ---- v5: LONGi Hi-MO X10 Scientist LR7-72HVD-650M + non-micro options -----
# Datasheet (STC): Voc 54.22, Isc 15.14, Vmp 44.87, Imp 14.49; 2382 x 1134 mm; 33.5 kg;
# beta_Voc -0.200 %/C, gamma_Pmax -0.260 %/C, alpha_Isc +0.050 %/C; bifacial 70 +/- 5 %.
lx <- list(p = 650, voc = 54.22, isc = 15.14, vmp = 44.87, imp = 14.49,
           b_voc = -0.200, g = -0.260, a = 0.050, L = 2382, W = 1134, kg = 33.5)
lx$voc_cold <- lx$voc * (1 + lx$b_voc / 100 * (t_min_c - 25))
lx$vmp_hot  <- lx$vmp * (1 + (lx$g - lx$a) / 100 * (t_cell_hot - 25))
lx$vmp_cold <- lx$vmp * (1 - (lx$g - lx$a) / 100 * (25 - t_min_c))
cat(sprintf("Hi-MO X10 650: Voc cold %.2f V, Vmp hot %.2f V, Vmp cold %.2f V\n",
            lx$voc_cold, lx$vmp_hot, lx$vmp_cold))
cat(sprintf("Max modules/string at 600 V: %d; min for 175 V MPP (SMA): %d\n",
            floor(600 / lx$voc_cold), ceiling(175 / lx$vmp_hot)))

## Fit on existing racking. The LG layout is NOT confirmed; two hypotheses:
##   H1: 3 rows x 14 landscape (23.22 x 3.04 m)   H2: 2 rows x 21 portrait (21.40 x 3.30 m)
gap <- 0.020
envs <- rbind(H1_3x14_landscape = c(w = 14 * 1.640 + 13 * gap, h = 3 * 1.000 + 2 * gap),
              H2_2x21_portrait  = c(w = 21 * 1.000 + 20 * gap, h = 2 * 1.640 + 1 * gap))
fit <- function(w, h, mw, mh, oh) {   # oh = allowed overhang (m) on EACH side, each axis
  n_c <- floor((w + 2 * oh + gap) / (mw + gap)); n_r <- floor((h + 2 * oh + gap) / (mh + gap))
  c(cols = n_c, rows = n_r, n = n_c * n_r)
}
fit_tab <- do.call(rbind, lapply(rownames(envs), function(e) {
  do.call(rbind, lapply(c(0, 0.2, 0.4), function(oh) {
    ls <- fit(envs[e, "w"], envs[e, "h"], lx$L / 1000, lx$W / 1000, oh)   # landscape
    pt <- fit(envs[e, "w"], envs[e, "h"], lx$W / 1000, lx$L / 1000, oh)   # portrait
    data.frame(layout = e, overhang_m = oh,
               landscape_n = ls["n"], landscape_grid = paste0(ls["rows"], "x", ls["cols"]),
               portrait_n = pt["n"], portrait_grid = paste0(pt["rows"], "x", pt["cols"]),
               best_kWdc = max(ls["n"], pt["n"]) * lx$p / 1000, row.names = NULL)
  }))
}))
print(fit_tab)
cat(sprintf("Load change at 30 modules: mass %.0f kg vs LG %.0f kg; area %.1f m2 vs %.1f m2\n",
            30 * lx$kg, 42 * 16.8, 30 * lx$L * lx$W / 1e6, 42 * 1.640 * 1.000))

## Inverter fit checks for one string of n modules
chk <- function(n) c(n = n, voc_cold = n * lx$voc_cold, vmp_hot = n * lx$vmp_hot,
                     vmp_cold = n * lx$vmp_cold, kWdc = n * lx$p / 1000)
print(round(rbind(chk(7), chk(8), chk(9), chk(10)), 1))
cat("Current limits vs Imp 14.49 A: SMA US-22 15 A/MPPT OK; Tesla SI 13 A/MPPT (26 A jumpered) ",
    "-> jumper needed; SMA US-41 10 A and Fronius GEN24 MPPT2 12 A -> current-limited\n")

## Energy, 30 modules (19.5 kW DC). Specific yield scaled from installer projection.
n_lx <- 30; lx_dc <- n_lx * lx$p / 1000
bif   <- runif(N, 0.03, 0.08)          # rear-side gain, ground mount over grass (ASSUMPTION)
tg_lx <- runif(N, 0.020, 0.035)        # temp-coefficient gain vs LG (-0.26 vs -0.42 %/C) (ASSUMPTION)
base_lx <- sy * (1 + tg_lx) * (1 + bif) * (1 - 0.01)   # 1 % first-year loss
e_sma   <- runif(N, 0.965, 0.970) / 0.98
# A) 2 SMA (8 each) + Tesla SI 7.6 (2 x 7 on jumpered MPPT pairs, DC/AC 1.20)
optA <- (16 * 0.65 * e_sma * (1 - runif(N, 0, 0.01)) +          # SMA: rare current limit w/ bifacial
         14 * 0.65 * (1 - runif(N, 0, 0.01))) * base_lx           # Tesla: 0-1 % clipping
# B) 2 x Tesla SI 7.6 (8+8 | 7+7, all jumpered), DC/AC 1.37 and 1.20
optB <- (16 * 0.65 * (1 - runif(N, 0.01, 0.03)) + 14 * 0.65 * (1 - runif(N, 0, 0.01))) * base_lx
# C) 2 SMA + Victron chain for 14 modules: MPPT -> 48 V LFP -> 2 x MultiPlus-II 48/5000 (8 kW AC)
#    chain efficiency ~0.92-0.94 relative to Tesla 98 % (ASSUMPTION)
optC <- (16 * 0.65 * e_sma + 14 * 0.65 * runif(N, 0.92, 0.94) / 0.98) * base_lx
# D) Microinverter reference: 15 x DS3 (880 VA per two 650 W modules, DC/AC 1.48)
optD <- (30 * 0.65 * (0.965 / 0.98) * (1 - runif(N, 0.05, 0.09))) * base_lx
res5 <- list("A: 2 SMA + Tesla SI 7.6" = optA, "B: 2 x Tesla SI 7.6" = optB,
             "C: 2 SMA + Victron chain" = optC, "D: 15 x DS3 (micro, ref.)" = optD,
             "LG today" = lg_kwh)
print(round(t(sapply(res5, function(x) c(median = median(x), lo90 = unname(quantile(x, .05)),
                                         hi90 = unname(quantile(x, .95))))), -1))
for (nm in c("B: 2 x Tesla SI 7.6", "C: 2 SMA + Victron chain", "D: 15 x DS3 (micro, ref.)")) {
  dd <- res5[[nm]] - optA
  cat(sprintf("%s minus A: median %+.0f kWh/yr (90%% %+.0f to %+.0f)\n", nm,
              median(dd), quantile(dd, .05), quantile(dd, .95)))
}
cat(sprintf("Per-module scaling: A at 27 modules ~ %.0f kWh/yr median\n", median(optA) * 27 / 30))

## ---- v6: reuse of the existing SMA SB5000TL-US-22 (owner's manual values) --
# Manual datasheet (240 V): max usable DC 5300 W; max DC 600 V; rated MPPT 175-480 V;
# MPPT operating 125-500 V; 2 MPP trackers, 15 A each (30 A total); AC 5000 W;
# trip window 59.3-60.5 Hz; CEC 96.5 %; certs UL 1741 / IEEE 1547 (no SA/SB).
# Original interconnection: 11.97 kW DC, 9.576 kW net AC, online 2016-02-01.
sma <- list(pdc = 5300, vmax = 600, mppt_lo = 175, mppt_hi = 480, op_lo = 125, imax = 15)
sma_chk <- function(n) c(n = n, kWdc = n * lx$p / 1000,
                         voc_cold_ok = n * lx$voc_cold <= sma$vmax,
                         vmp_hot_ok  = n * lx$vmp_hot  >= sma$mppt_lo,
                         vmp_cold_ok = n * lx$vmp_cold <= sma$mppt_hi,
                         dc_ok       = n * lx$p <= sma$pdc,
                         imp_ok      = lx$imp <= sma$imax)
print(rbind(sma_chk(5), sma_chk(6), sma_chk(7), sma_chk(8), sma_chk(9)))
# Bifacial rear gain raises operating current: Imp x (1 + 0.03..0.08) vs 15 A
cat(sprintf("Imp with 3-8%% rear gain: %.2f-%.2f A (SMA limit 15 A)\n", lx$imp * 1.03, lx$imp * 1.08))
# Option A at 27 and 30 modules: SMA takes 16 (1 x 8 each); Tesla SI 7.6 takes the rest
for (n_tot in c(27, 30)) {
  rest <- n_tot - 16; s1 <- ceiling(rest / 2); s2 <- rest - s1
  cat(sprintf("N=%d: SMA 2 x 8 (10.40 kW DC, 10.0 kW AC) + Tesla SI strings %d + %d (%.2f kW DC, DC/AC %.2f); Vmp hot of shorter string %.0f V\n",
              n_tot, s1, s2, rest * 0.65, rest * 0.65 / 7.6, s2 * lx$vmp_hot))
}

## ---- v7: cost estimates per inverter option (30 LONGi modules) ------------
# Each item is a uniform(low, high) planning range in USD, drawn independently.
# Sources (Dec 2026 retail listings): Tesla SI 7.6 $1,437-2,300; MultiPlus-II 48/5000 120V UL
# $1,307-1,540; SmartSolar MPPT RS 450/200 ~$2,133; APsystems DS3 $197-245.
# ASSUMPTIONS (no quote found): LONGi 650 W US landed $0.25-0.50/W; 48 V 10 kWh LFP $1.6-3.0k;
# Tesla commissioning by certified installer $0.5-1.5k; ECU-R gateway $150-250.
set.seed(27515)
cost_items <- list(
  common = list(modules     = c(30 * 650 * 0.25, 30 * 650 * 0.50),
                racking_bos = c(1500, 4000),   # rail changes, clamps, DC wire, MC4, breakers
                elec_permit = c(1500, 4000)),  # electrician tie-in, permit, inspection
  A = list(tesla_si      = c(1437, 2300),
           commissioning = c(500, 1500),
           sma_rewire    = c(300, 800)),       # move SMA output to grid side, AC parts
  B = list(tesla_si_x2   = c(2 * 1437, 2 * 2300),
           commissioning = c(500, 1500)),
  C = list(mppt_rs_450_200 = c(2000, 2400),
           multiplus_x2    = c(2 * 1307, 2 * 1540),
           battery_10kWh   = c(1600, 3000),
           cerbo_gx        = c(250, 400),
           dc_dist_fusing  = c(400, 800),
           sma_rewire      = c(300, 800)),
  D = list(ds3_x15       = c(15 * 197, 15 * 245),
           ecu_r         = c(150, 250),
           trunk_access  = c(300, 600)))
draw <- function(items) Reduce(`+`, lapply(items, function(r) runif(N, r[1], r[2])))
common <- draw(cost_items$common)
kwh <- list(A = optA, B = optB, C = optC, D = optD)
cost_tab <- do.call(rbind, lapply(c("A", "B", "C", "D"), function(o) {
  inv <- draw(cost_items[[o]]); tot <- inv + common
  usd_per_kwh <- tot / kwh[[o]]            # upfront $ per first-year kWh
  data.frame(option = o,
             inverter_med = median(inv), inverter_lo = quantile(inv, .05), inverter_hi = quantile(inv, .95),
             total_med = median(tot), total_lo = quantile(tot, .05), total_hi = quantile(tot, .95),
             usd_per_kwh_med = median(usd_per_kwh), row.names = NULL)
}))
num <- sapply(cost_tab, is.numeric); cost_tab[num] <- round(cost_tab[num], 2); print(cost_tab)
cat(sprintf("Common items (modules + racking/BOS + electrician/permit): median $%.0f (90%% %.0f-%.0f)\n",
            median(common), quantile(common, .05), quantile(common, .95)))

## ---- v8: layout confirmed from the owner's-manual photo; more inverter options --
# Photo (manual cover) traced with a perspective transform: 3 rows x 14 LG modules,
# landscape, on N-S rails over horizontal pipes. About 28 rail end caps (~2 per LG module,
# mean pitch ~0.8 m). Fit therefore uses hypothesis H1 (23.22 x 3.04 m):
#   3 x 10 landscape = 30 modules (24.0 x 3.44 m: +0.39 m each end, +0.40 m up-slope; needs
#   longer N-S rails and rail re-spacing to LONGi clamp zones)  -> maximum
#   3 x 9  = 27 modules (21.6 x 3.44 m; inside the existing E-W extent)
#   3 x 8  = 24 modules (19.2 x 3.44 m; compact variant for a ~5 kW third inverter)
set.seed(27516)
lay <- data.frame(layout = c("3x10", "3x9", "3x8"), n = c(30, 27, 24))
lay$w_m <- c(10, 9, 8) * 2.382 + (c(10, 9, 8) - 1) * 0.02
lay$h_m <- 3 * 1.134 + 2 * 0.02
lay$kWdc <- lay$n * 0.65
lay$ext_each_end_m <- pmax(0, (lay$w_m - 23.22) / 2)
print(lay, digits = 3)

# Options for the modules NOT on the two SMAs (SMAs keep 2 x 8 in every case).
#   E: Solis-1P7.6K-4G-US (UL 1741 SB; 3 MPPT x 14 A) -> current-limited vs Imp 14.49 A (+ rear gain)
#   F: 24-module variant: SMA 2 x 8 + Fronius Primo GEN24 5.0 (MPPT1 22 A) with 1 x 8
#   G: SMA 2 x 8 + EG4 18kPV hybrid (25/15/15 A) taking 2 x 7, no battery (grid-tie mode)
#   H: EG4 18kPV alone, 3 x 10 (12 kW AC limit -> heavy clipping), SMAs retired
eff <- function(cec) cec / 0.98
optE <- (16 * 0.65 * e_sma * (1 - runif(N, 0, 0.01)) +
         14 * 0.65 * eff(0.975) * (1 - runif(N, 0.01, 0.04))) * base_lx      # 14 A current limit
optF <- (16 * 0.65 * e_sma * (1 - runif(N, 0, 0.01)) +
          8 * 0.65 * eff(0.965) * (1 - runif(N, 0, 0.01))) * base_lx      # 5.2 kW DC on 5.0 kW AC
optG <- (16 * 0.65 * e_sma * (1 - runif(N, 0, 0.01)) +
         14 * 0.65 * eff(0.969) * (1 - runif(N, 0, 0.01))) * base_lx
optH <- (30 * 0.65 * eff(0.969) * (1 - runif(N, 0.08, 0.13))) * base_lx        # 19.5 kW DC on 12 kW AC
res8 <- list("A: 2 SMA + Tesla SI 7.6" = optA, "E: 2 SMA + Solis 7.6K" = optE,
             "F: 24 mod, 2 SMA + Fronius GEN24 5.0" = optF, "G: 2 SMA + EG4 18kPV" = optG,
             "H: EG4 18kPV only (30 mod)" = optH)
print(round(t(sapply(res8, function(x) c(median = median(x), lo90 = unname(quantile(x, .05)),
                                         hi90 = unname(quantile(x, .95))))), -1))

# Costs (uniform ranges, USD). Prices: Solis 1P7.6K-4G-US $1,326-1,800; Fronius GEN24 5.0
# $1,617-1,884; EG4 18kPV $3,600-4,898; Solis 1P5K-4G-US $1,173-1,451 (14 A, not modelled).
common24 <- list(modules = c(24 * 650 * 0.25, 24 * 650 * 0.50), racking_bos = c(1200, 3500),
                 elec_permit = c(1500, 4000))
items8 <- list(
  E = list(solis_7k6 = c(1326, 1800), sma_rewire = c(300, 800), misc = c(200, 500)),
  F = list(gen24_5k = c(1617, 1884), sma_rewire = c(300, 800), misc = c(200, 500)),
  G = list(eg4_18kpv = c(3600, 4898), sma_rewire = c(300, 800), misc = c(200, 500)),
  H = list(eg4_18kpv = c(3600, 4898), misc = c(200, 500)))
com30 <- draw(cost_items$common); com24 <- draw(common24)
kwh8 <- list(E = optE, F = optF, G = optG, H = optH)
cost8 <- do.call(rbind, lapply(names(items8), function(o) {
  inv <- draw(items8[[o]]); tot <- inv + if (o == "F") com24 else com30
  data.frame(option = o, inverter_med = median(inv), inverter_lo = quantile(inv, .05),
             inverter_hi = quantile(inv, .95), total_med = median(tot),
             total_lo = quantile(tot, .05), total_hi = quantile(tot, .95),
             usd_per_kwh_med = median(tot / kwh8[[o]]), row.names = NULL)
}))
num <- sapply(cost8, is.numeric); cost8[num] <- round(cost8[num], 2); print(cost8)

## ---- v9: fewer inverters ---------------------------------------------------
# Inverter count excludes the Powerwall (its own battery inverter is not a PV input).
#   B (2): 2 x Tesla SI 7.6, all on the backup side (Tesla SI is exempt from the 7.68 kW cap)
#   K (2): keep the 2 SMAs only, 16 modules (2 x 8); no third inverter
#   S (1): Sol-Ark 15K-2P-N (UL 1741 SB): 3 MPPT x 26 A, 500 V max -> strings <= 8;
#          MPPT1 2 x 8 in parallel (29 A, self-limited to 26 A), MPPT2 1 x 7, MPPT3 1 x 7;
#          15 kW AC vs 19.5 kW DC. Grid side only (grid-forming hybrid, > 7.68 kW).
#   X (1): EG4 FlexBOSS21: 26/26/15 A, full-power MPPT 250-440 V; same stringing as S;
#          16 kW AC with PV. Grid side only.
set.seed(27517)
optK <- 16 * 0.65 * e_sma * (1 - runif(N, 0, 0.01)) * base_lx
optS <- (16 * 0.65 * (1 - runif(N, 0.02, 0.05)) + 14 * 0.65) * eff(0.965) *
        (1 - runif(N, 0.01, 0.03)) * base_lx
optX <- (16 * 0.65 * (1 - runif(N, 0.02, 0.05)) + 7 * 0.65 + 7 * 0.65 * (1 - runif(N, 0, 0.02))) *
        eff(0.969) * (1 - runif(N, 0.005, 0.02)) * base_lx
res9 <- list("A (3 inv)" = optA, "E (3 inv)" = optE, "B (2 inv)" = optB, "K (2 inv, 16 mod)" = optK,
             "S Sol-Ark 15K (1 inv)" = optS, "X FlexBOSS21 (1 inv)" = optX)
print(round(t(sapply(res9, function(x) c(median = median(x), lo90 = unname(quantile(x, .05)),
                                         hi90 = unname(quantile(x, .95))))), -1))
common16 <- list(modules = c(16 * 650 * 0.25, 16 * 650 * 0.50), racking_bos = c(800, 2500),
                 elec_permit = c(1000, 3000))
items9 <- list(B = cost_items$B,
               K = list(sma_rewire = c(0, 500)),
               S = list(solark_15k = c(6016, 6900), misc = c(200, 500)),
               X = list(flexboss21 = c(3600, 4199), misc = c(200, 500)))
kwh9 <- list(B = optB, K = optK, S = optS, X = optX)
cost9 <- do.call(rbind, lapply(names(items9), function(o) {
  inv <- draw(items9[[o]]); tot <- inv + if (o == "K") draw(common16) else com30
  data.frame(option = o, inverter_med = median(inv), inverter_lo = quantile(inv, .05),
             inverter_hi = quantile(inv, .95), total_med = median(tot),
             total_lo = quantile(tot, .05), total_hi = quantile(tot, .95),
             usd_per_kwh_med = median(tot / kwh9[[o]]), row.names = NULL)
}))
num <- sapply(cost9, is.numeric); cost9[num] <- round(cost9[num], 2); print(cost9)

## ---- v10: installer re-panel quote (Aug 2026) vs this plan ------------------
# Installer proposal: remove 42 LG; install 36 x Q.CELLS 410 W (14.76 kW DC) on the existing racking.
#   Q1: keep the 2 SMA SB5000TL-US-22 (installer: "small amount of clipping"); price not stated.
#   Q2: 2 x Tesla Solar Inverter 7.6 derated to 5.7 kW (11.4 kW AC): $28,844 + 7.5 % tax = $31,007.30.
#   Line items (Q2): labor $8,309; modules $13,569; 2 Tesla SI $5,516; 96 clamps $459; 24 sleeves $16;
#   BOS $200; plans & permitting $650; LG claim admin $125.
set.seed(27518)
q_dc2 <- 36 * 0.410
q_base <- sy * (1 + temp_gain) * (1 - 0.015)                       # monofacial TOPCon, 1.5 % yr-1 loss
optQ1 <- q_dc2 * q_base * e_sma * (1 - runif(N, 0.02, 0.05))       # 7.38 kW DC per 5 kW SMA (DC/AC 1.48)
optQ2 <- q_dc2 * q_base * (1 - runif(N, 0.00, 0.01))               # DC/AC 1.29 on 11.4 kW AC
q2_total <- 31007.30
q1_total_derived <- q2_total - 5516 * 1.075                         # upper bound: removes inverters + their tax only
# Turnkey-equivalent for this plan: add contractor labour for module swap (installer's own $8,309
# includes 2 inverters; use $6,000-8,309) plus 7.5 % sales tax on hardware (ASSUMPTION).
labour <- runif(N, 6000, 8309)
tax_hw <- function(hw) 0.075 * hw
hwA <- 30 * 650 * runif(N, 0.25, 0.50) + runif(N, 1437, 2300)       # modules + Tesla SI
hwB <- 30 * 650 * runif(N, 0.25, 0.50) + 2 * runif(N, 1437, 2300)
hwE <- 30 * 650 * runif(N, 0.25, 0.50) + runif(N, 1326, 1800)
totA <- draw(cost_items$A) + com30; totB <- draw(cost_items$B) + com30; totE <- draw(items8$E) + com30
side <- list(
  "Installer Q1 (36 Q.CELLS, 2 SMA)"      = list(kwh = optQ1, cost = rep(q1_total_derived, N)),
  "Installer Q2 (36 Q.CELLS, 2 Tesla 5.7)" = list(kwh = optQ2, cost = rep(q2_total, N)),
  "A self-managed"                        = list(kwh = optA, cost = totA),
  "A turnkey-equivalent"                  = list(kwh = optA, cost = totA + labour + tax_hw(hwA)),
  "B self-managed"                        = list(kwh = optB, cost = totB),
  "B turnkey-equivalent"                  = list(kwh = optB, cost = totB + labour + tax_hw(hwB)),
  "E self-managed"                        = list(kwh = optE, cost = totE),
  "E turnkey-equivalent"                  = list(kwh = optE, cost = totE + labour + tax_hw(hwE)))
sbs <- do.call(rbind, lapply(names(side), function(k) {
  x <- side[[k]]
  data.frame(scenario = k, kwh_med = median(x$kwh), kwh_lo = quantile(x$kwh, .05), kwh_hi = quantile(x$kwh, .95),
             cost_med = median(x$cost), cost_lo = quantile(x$cost, .05), cost_hi = quantile(x$cost, .95),
             usd_per_kwh = median(x$cost / x$kwh), row.names = NULL)
}))
num <- sapply(sbs, is.numeric); sbs[num] <- round(sbs[num], 2); print(sbs)
cat(sprintf("Installer Q2: $/W DC %.2f; modules $%.0f each ($%.2f/W); Tesla SI $%.0f each\n",
            q2_total / (q_dc2 * 1000), 13569 / 36, 13569 / (q_dc2 * 1000), 5516 / 2))

## ---- v11: module sourcing, including a direct-import pallet ------------------
# Owner's reference purchase (Sep 2025, Alibaba): LONGi Hi-MO X10 640-670 W bifacial, $72/module,
# 36 per pallet, shipping ~$2,500 -> $5,092 delivered ($141/module; $0.218/W at 650 W).
# Only 30 fit the racking (3 x 10), so a pallet leaves 6 spares (valued at $0 here).
# Tariff regime for entries on or after 2026-12-04 (China-origin modules, HTSUS 8541.43):
#   Sec 232 polysilicon: minimum import price $0.38/W; without a certified first US sale at or above
#     the MIP, a specific duty equal to the MIP applies; plus 15% ad valorem on entered value.
#   Sec 301 (China): 50% on cells, whether or not assembled into modules.
#   Sec 301 forced-labor (Jul 2026): 12.5% for China; whether it stacks on Sec 232 goods is unclear (0-12.5%).
#   AD/CVD orders on Chinese CSPV cells/modules: China-wide AD 238.95% unless the exporter has a
#     separate rate. Reported separately below (not in the M2 draw).
#   Sec 201 safeguard expired 2026-02-06; IEEPA tariffs struck down 2026-02-20.
set.seed(27519)
w30 <- 30 * 650; w36 <- 36 * 650
mod_scen <- list(
  "M0 domestic, current assumption ($0.25-0.50/W)" = 30 * 650 * runif(N, 0.25, 0.50),
  "M1 pallet at Sep-2025 landed price"           = 36 * 72 + runif(N, 2500, 3500),
  "M2 same pallet imported now (no AD/CVD)"      = {
       fob <- 36 * runif(N, 69, 75)
       fob + runif(N, 2500, 3500) + runif(N, 300, 700) +             # freight; broker + single-entry bond
       0.38 * w36 + 0.15 * fob + 0.50 * fob + runif(N, 0, 0.125) * fob },
  "M3 US-stock modules at post-MIP prices ($0.40-0.60/W)" = 30 * 650 * runif(N, 0.40, 0.60))
adcvd_extra <- 2.3895 * 36 * 72                                     # China-wide AD on FOB value
other_common <- draw(cost_items$common[c("racking_bos", "elec_permit")])
invA <- draw(cost_items$A); invB <- draw(cost_items$B); invE <- draw(items8$E)
hw_inv <- list(A = runif(N, 1437, 2300), B = 2 * runif(N, 1437, 2300), E = runif(N, 1326, 1800))
src <- do.call(rbind, lapply(names(mod_scen), function(s) {
  m <- mod_scen[[s]]
  do.call(rbind, lapply(c("A", "B", "E"), function(o) {
    inv <- switch(o, A = invA, B = invB, E = invE); k <- switch(o, A = optA, B = optB, E = optE)
    tot <- m + other_common + inv
    turn <- tot + labour + 0.075 * (m + hw_inv[[o]])
    data.frame(modules = s, plan = o, modules_med = median(m), modules_per_W = median(m) / w30,
               total_med = median(tot), total_lo = quantile(tot, .05), total_hi = quantile(tot, .95),
               turnkey_med = median(turn), turnkey_lo = quantile(turn, .05), turnkey_hi = quantile(turn, .95),
               usd_per_kwh = median(tot / k), usd_per_kwh_turnkey = median(turn / k), row.names = NULL)
  }))
}))
num <- sapply(src, is.numeric); src[num] <- round(src[num], 2); print(src)
cat(sprintf("M1 reference: $%.0f for 36 = $%.0f/module, $%.3f/W; per installed module (30) $%.0f, $%.3f/W\n",
            36 * 72 + 2500, (36 * 72 + 2500) / 36, (36 * 72 + 2500) / w36,
            (36 * 72 + 2500) / 30, (36 * 72 + 2500) / w30))
cat(sprintf("M2 duty breakdown at $72 FOB: MIP specific $%.0f; 15%% s232 $%.0f; 50%% s301 $%.0f; AD (China-wide) +$%.0f\n",
            0.38 * w36, 0.15 * 36 * 72, 0.50 * 36 * 72, adcvd_extra))

## ---- v12: whole-home backup options (10 kW load for >= 1 h, no generator) ---
# Requirement: carry the whole 200 A service from the grid; in an outage hold a 10 kW load for at least 1 h
# on batteries alone. Today's single Powerwall 2 is limited to 5 kW continuous, so A, B and E do not qualify at night.
#   P : keep the Powerwall 2; add 1 Powerwall 3. All 30 modules go to the Powerwall 3's own DC inputs;
#       SMAs retired, no Tesla Solar Inverter. Tesla supports the mix from software 26.26 (service manual, 2026-10-21).
#   P+: as P, plus 1 Powerwall 3 Expansion (13.5 kWh, no added power).
#   Y : retire the Powerwall 2; EG4 FlexBOSS21 + GridBOSS + 2 x WallMount 314 Ah (same hardware as Utah build B).
# Powerwall 3: 11.5 kW AC, 20 kW DC max; sends a further 5 kW DC (8 kW with an Expansion) to its battery if not full.
# ASSUMPTIONS: clipping ranges; Powerwall 2 capacity fade 5-20 %; 2-7 % loss of capacity at high power; labor ranges.
set.seed(27520)
optPx  <- 30 * 0.65 * eff(0.975) * (1 - runif(N, 0.03, 0.12)) * base_lx
optP <- 30 * 0.65 * eff(0.975) * (1 - runif(N, 0.06, 0.13)) * base_lx
optY  <- optX
q90 <- function(x) c(median = median(x), lo90 = unname(quantile(x, .05)), hi90 = unname(quantile(x, .95)))
cat("Energy, kWh/yr\n")
print(round(t(sapply(list(A = optA, B = optB, `P+` = optPx, P = optP, Y = optY), q90)), -1))

pw2 <- 13.5 * runif(N, 0.80, 0.95); pw3 <- 13.5 * runif(N, 0.95, 1.00); hp <- runif(N, 0.93, 0.98)
eg4 <- 2 * 51.2 * 314 / 1000 * 0.80 * runif(N, 0.92, 0.95)
run <- list("P+"                       = (pw2 + 2 * pw3) * hp / 10,
            "P+, Powerwall 2 offline"   = 2 * pw3 * hp / 10,
            "P"                        = (pw2 + pw3) * hp / 10,
            "P, Powerwall 2 offline"  = pw3 * hp / 10,
            "Y"                        = eg4 / (10 + 0.12))
cat("Hours at 10 kW from full, no sun\n"); print(round(t(sapply(run, q90)), 2))
cat("Hours at 11.5 kW (10 kW + 1.5 kW house) from full, no sun\n")
print(round(t(sapply(list(`P+` = run$`P+` * 10 / 11.5, P = run$P * 10 / 11.5, Y = eg4 / 11.62), q90)), 2))
cat("Reserve (share of full) for 1 h at 11.5 kW, median and 95th percentile\n")
print(round(sapply(list(`P+` = 11.5 / ((pw2 + 2 * pw3) * hp), P = 11.5 / ((pw2 + pw3) * hp),
                        Y = 0.20 + 0.80 * 11.62 / eg4), function(x) c(median = median(x), p95 = unname(quantile(x, .95)))), 2))

items12 <- list(
  `P+` = list(pw3 = c(8200, 11959), expansion = c(5900, 8200), commissioning = c(500, 1500),
            battery_labor = c(2000, 6000), sma_removal = c(100, 400)),
  P  = list(pw3 = c(8200, 11959), commissioning = c(500, 1500),
            battery_labor = c(1500, 5000), sma_removal = c(100, 400)),
  Y  = list(flexboss21 = c(3600, 4199), gridboss = c(1800, 2000), breakers_bus_fuses = c(450, 1000),
            batteries = c(2 * 3140, 2 * 3750), battery_labor = c(1500, 4000), pw2_sma_removal = c(400, 1400)))
kwh12 <- list(`P+` = optPx, P = optP, Y = optY)
cost12 <- do.call(rbind, lapply(names(items12), function(o) {
  add <- draw(items12[[o]]); tot <- add + com30
  data.frame(option = o, system_med = median(add), system_lo = quantile(add, .05), system_hi = quantile(add, .95),
             total_med = median(tot), total_lo = quantile(tot, .05), total_hi = quantile(tot, .95),
             usd_per_kwh_med = median(tot / kwh12[[o]]), row.names = NULL)
}))
num <- sapply(cost12, is.numeric); cost12[num] <- round(cost12[num], 2); print(cost12)

# Duke NMB/RSC cap: lesser of 20 kW AC or estimated maximum demand = annual kWh / 8760 / 0.13.
cat("Annual kWh needed for Duke's demand test, by AC nameplate\n")
ac <- c("P, solar inverter only (11.5)" = 11.5, "Y (16)" = 16, "P, plus Powerwall 2 (16.5)" = 16.5, "20 kW cap" = 20)
print(round(ac * 0.13 * 8760))
# Strings: 8 + 8 + (7 in parallel with 7). LONGi Voc 54.22 V -> 58.45 V at -14 C (section v5).
cat(sprintf("Cold Voc: 8 in series %.0f V, 7 in series %.0f V (limit 550 V); parallel pair Imp %.1f A (30 A per jumpered pair)\n",
            8 * 58.45, 7 * 58.45, 2 * 14.49))

## ---- v13: checks against the 2016 permit set (one-line diagram, interconnection request) ---
# Documented as built: 42 x LG285N1C-G3 in 4 strings (2 x 10, 2 x 11); #10 PV wire to a junction box; then
#   8 x #10 THWN-2 + #8 ground in one 3/4" EMT; each SMA on #10 to a 125 A main-lug load center;
#   #6 THWN-2 through a 60 A fused disconnect to taps in the 200 A service panel. Tilt 30, azimuth 180.
cat("\nv13. Checks against the 2016 permit set\n")

# (a) String voltage at the designer's low temperature (-7.3 C) and at this model's -14 C
vc <- function(voc, b, t) voc * (1 + b / 100 * (t - 25))
print(round(rbind(
  "LG, 11 in series"    = 11 * c(at_m7.3C = vc(39.0, -0.31, -7.3), at_m14C = vc(39.0, -0.31, -14)),
  "LG, 10 in series"    = 10 * c(vc(39.0, -0.31, -7.3), vc(39.0, -0.31, -14)),
  "LONGi, 8 in series"  =  8 * c(vc(lx$voc, lx$b_voc, -7.3), vc(lx$voc, lx$b_voc, -14)),
  "LONGi, 7 in series"  =  7 * c(vc(lx$voc, lx$b_voc, -7.3), vc(lx$voc, lx$b_voc, -14))), 1))

# (b) Reuse of the #10 DC conductors. NEC 310.16: #10 Cu = 40 A at 90 C, 35 A at 75 C.
#     8 current-carrying conductors in one raceway: x 0.70; ambient 36-40 C: x 0.91.
#     Test 1: 1.25 x Isc <= derated 90 C ampacity. Test 2: 1.25 x 1.25 x Isc <= 75 C terminal ampacity.
amp90 <- 40 * 0.70 * 0.91
for (g in c(0, 0.08)) { i <- lx$isc * (1 + g)
  cat(sprintf("#10 DC conductor, rear gain %.0f%%: 1.25 x Isc = %.1f A vs %.1f A derated; 1.56 x Isc = %.1f A vs 35 A\n",
              100 * g, 1.25 * i, amp90, 1.5625 * i)) }
# Conduit fill (NEC ch. 9): 8 x #10 THWN-2 (0.0211 in2) + 1 x #8 (0.0366) in 3/4" EMT (40% = 0.213 in2)
cat(sprintf("Conduit fill: %.3f in2 of 0.213 in2 allowed (%.0f%% of the allowance)\n",
            8 * 0.0211 + 0.0366, 100 * (8 * 0.0211 + 0.0366) / 0.213))

# (c) Existing AC feeder: 60 A fuses, #6 THWN-2. Continuous current x 1.25 must not exceed 60 A.
ac_amps <- c("2 SMA (today; options A, E, K)" = 2 * 22, "2 Tesla SI at 7.6 kW (option B)" = 2 * 32,
             "2 Tesla SI at 5.7 kW (installer Q2)" = 2 * 24, "2 SMA + Tesla SI 7.6 on one feeder" = 2 * 22 + 32)
print(data.frame(continuous_A = ac_amps, min_fuse_A = ac_amps * 1.25, fits_60A = ac_amps * 1.25 <= 60))
# 120% busbar rule, 200 A bus and 200 A main: largest breaker-connected PV source
cat(sprintf("Largest PV breaker on a 200 A bus with a 200 A main: %.0f A\n", 1.2 * 200 - 200))

# (d) The 2015 filings disagree on yield: 14,171 kWh/yr (state report, used above) and
#     17,698 kWh/yr (Duke request). Every energy result scales with yield; ranking does not change.
k <- 17698 / 14171
cat(sprintf("Yield: %.0f vs %.0f kWh/kWp; ratio %.3f\n", 14171 / 11.97, 17698 / 11.97, k))
hi <- list("LG today" = lg_kwh, A = optA, B = optB, E = optE, P = optP,
           "Installer Q1" = optQ1, "Installer Q2" = optQ2)
print(round(t(sapply(hi, function(x) c(q90(x), q90(k * x)))), -1))
cat("Columns 1-3: base case (14,171). Columns 4-6: high case (17,698).\n")
cat(sprintf("$ per first-year kWh, base / high: A %.2f / %.2f; B %.2f / %.2f; E %.2f / %.2f; Installer Q2 %.2f / %.2f\n",
            median(totA / optA), median(totA / (k * optA)), median(totB / optB), median(totB / (k * optB)),
            median(totE / optE), median(totE / (k * optE)), median(q2_total / optQ2), median(q2_total / (k * optQ2))))

# (e) LG output warranty floor from the datasheet: 97% in year 1, then 0.7 points a year (80.2% at year 25)
yr <- c(1, 11, 12, 25); fl <- 97 - 0.7 * (yr - 1)
print(data.frame(year = yr, floor_pct = fl, floor_W = round(285 * fl / 100, 1)))

## ---- v14: module options ranked by fit on the existing frame (January 2027) ----------------
# Question: which module needs the least racking work? Rows run in landscape across N-S rails, so the
# binding dimension is rows x module WIDTH. Required rail = module stack + 1 in (25.4 mm) at each end.
# Existing rail length: 3.36 m, MEASURED by the owner on January 1, 2027 (close to a stock 11 ft, 132 in rail).
# It replaces a 3.18-3.30 m estimate from the manual's cover photo. Repeat on two more rails before ordering.
set.seed(27521)
cat("\nv14. Module options by fit on the existing frame\n")
ew_now <- 14 * 1.640 + 13 * gap; rail_meas <- 3.36
fx <- data.frame(
  option = c("LG285 today", "X10 650, 2 rows", "X10 650, 3 rows", "HJT 480 (166 mm), 3 rows",
             "HJT 400 (166 mm), 3 rows", "REC Alpha Pure 2 430, 3 rows", "Qcells G10+ 410, 3 rows",
             "HJT 730 (210 mm), 2 rows", "LONGi S10 510, 3 rows", "Jinko 5.0 510, 3 rows"),
  P  = c(285, 650, 650, 480, 400, 430, 410, 730, 510, 510),
  L  = c(1640, 2382, 2382, 2094, 1755, 1865, 1879, 2384, 1800, 1762),
  W  = c(1000, 1134, 1134, 1038, 1038, 1040, 1045, 1303, 1134, 1134),
  kg = c(16.8, 33.5, 33.5, 27.0, 23.5, 21.7, 22.0, NA, 23.5, 22.0),
  rows = c(3, 2, 3, 3, 3, 3, 3, 2, 3, 3), cols = c(14, 10, 10, 11, 13, 12, 12, 10, 13, 13))
fx$n      <- fx$rows * fx$cols
fx$kWdc   <- fx$n * fx$P / 1000
fx$ew_m   <- (fx$cols * fx$L + (fx$cols - 1) * 1000 * gap) / 1000
fx$over_m <- (fx$ew_m - ew_now) / 2                                  # past each end; negative = inside
fx$stack_m <- (fx$rows * fx$W + (fx$rows - 1) * 1000 * gap) / 1000
fx$rail_m <- fx$stack_m + 2 * 0.0254
fx$area_m2 <- fx$n * fx$L * fx$W / 1e6
fx$mass_kg <- fx$n * fx$kg
fx$rail_ok <- ifelse(fx$rail_m <= rail_meas, "yes", "no")
print(format(fx[, c("option", "n", "kWdc", "ew_m", "over_m", "stack_m", "rail_m", "rail_ok", "mass_kg", "area_m2")],
             digits = 3), row.names = FALSE)

# Stringing. F1: 20 X10, four strings of 5 on the four existing circuits, both SMAs, no third inverter.
#            F2: 33 HJT 480 W, strings 9 + 9 (SMAs) and 8 + 7 (Tesla SI 7.6), also four circuits.
hj <- list(p = 480, voc = 53.74, isc = 10.82, vmp = 46.08, imp = 10.43, b_voc = -0.22, g = -0.24, a = 0.04)
hv <- function(m, n) c(voc_cold = n * m$voc * (1 + m$b_voc / 100 * (t_min_c - 25)),
                       vmp_hot = n * m$vmp * (1 + (m$g - m$a) / 100 * (t_cell_hot - 25)), kWdc = n * m$p / 1000)
print(round(rbind("X10, 5 in series" = hv(lx, 5), "HJT, 9 in series" = hv(hj, 9), "HJT, 7 in series" = hv(hj, 7)), 1))
cat(sprintf("F1: DC/AC per SMA %.2f (6.5 kW DC on 5 kW AC; usable DC 5.3 kW)\n", 6.5 / 5))
cat(sprintf("HJT Imp with 3-9%% rear gain: %.1f-%.1f A (SMA 15 A, Tesla 13 A per input: no jumpers)\n",
            hj$imp * 1.03, hj$imp * 1.09))

# Energy. Same yield model as v5. ASSUMPTIONS: F1 clipping 1-4 % (DC/AC 1.30 on 5.3 kW usable DC);
# HJT rear gain 3-9 % (85 % bifacial).
optF1 <- 20 * 0.65 * e_sma * (1 - runif(N, 0.01, 0.04)) * base_lx
optF2 <- (18 * 0.48 * e_sma + 15 * 0.48) * (1 - runif(N, 0, 0.01)) *
         sy * (1 + tg_lx) * (1 + runif(N, 0.03, 0.09)) * (1 - 0.01)
e14 <- list("LG today, if healthy" = lg_kwh, "F1: 20 X10, 2 rows, 2 SMA" = optF1,
            "F2: 33 HJT, 3 rows, 2 SMA + Tesla" = optF2, "A: 30 X10, 3 rows, new rails" = optA)
print(round(t(sapply(e14, q90)), -1))

# Landed cost of a new China-origin import (same duty stack as M2, v11); AD/CVD reported separately.
land <- function(n, p, fob_lo, fob_hi) {
  fob <- n * p * runif(N, fob_lo, fob_hi)                            # $/W FOB from Alibaba listings
  c_all <- fob * (1 + 0.15 + 0.50 + runif(N, 0, 0.125)) + 0.38 * n * p + runif(N, 2500, 3500) + runif(N, 300, 700)
  list(cost = c_all, ad = 2.3895 * median(fob), fob = median(fob), mip = 0.38 * n * p)
}
im <- list(F1 = land(22, 650, 0.11, 0.15), F2 = land(36, 480, 0.14, 0.20), A = land(36, 650, 0.11, 0.15))
print(round(t(sapply(im, function(x) c(fob = x$fob, mip = x$mip, q90(x$cost), ad_extra = x$ad))), -1))

# Total project, self-managed. F1/F2 reuse the rails ($300-1,200 for clamps, sleeves, wire); A needs new ones.
# F1 has no new inverter, so electrician and permit use option K's $1,000-3,000.
rk <- list(F1 = runif(N, 300, 1200), F2 = runif(N, 300, 1200), A = runif(N, 1500, 4000))
el <- list(F1 = runif(N, 1000, 3000), F2 = runif(N, 1500, 4000), A = runif(N, 1500, 4000))
iv <- list(F1 = runif(N, 0, 500), F2 = draw(cost_items$A), A = draw(cost_items$A))
kw <- list(F1 = optF1, F2 = optF2, A = optA)
us <- list(F1 = 20 * 650 * runif(N, 0.40, 0.60), A = 30 * 650 * runif(N, 0.40, 0.60))
t14 <- do.call(rbind, lapply(names(kw), function(o) {
  one <- function(m, s) { tot <- m + rk[[o]] + el[[o]] + iv[[o]]; q <- round(q90(tot), -1)
    data.frame(option = o, modules = s, median = q[[1]], lo90 = q[[2]], hi90 = q[[3]],
               usd_per_kwh = round(median(tot / kw[[o]]), 2)) }
  r <- one(im[[o]]$cost, "new import, before AD/CVD")
  if (!is.null(us[[o]])) r <- rbind(r, one(us[[o]], "US stock, $0.40-0.60/W"))
  r
}))
print(t14)

## ---- v15: selection revisited with TOPCon allowed (January 1, 2027) ---------------------------
# Two-row options on the existing rails, both SMAs, strings of 5 on the four existing circuits.
#   T1: 20 Jinko Eagle G6B JKM590N-72HL4-BDV (TOPCon, 2278 x 1134 mm, 31.0 kg); US dealers $0.50-0.58/W
#   T2: 20 Canadian Solar CS6.2-66TB-620 (TOPCon, 2382 x 1134 mm, 33.4 kg); US dealer $0.59/W
#   F1: 20 LONGi X10 650 W (v14); no US stock confirmed, $0.40-0.60/W is an ASSUMPTION
#   T3: 30 Jinko Eagle G6B in 3 rows, new rails, third inverter as in plan A
# ASSUMPTIONS: clipping T1 0.5-2 %, T2 1-3 %; temperature gain vs LG 1.5-3 % (-0.29 %/C); freight $300-700.
set.seed(27522)
cat("\nv15. Selection with TOPCon allowed\n")
je <- list(p = 590, voc = 52.9, isc = 14.07, vmp = 44.16, imp = 13.36, b_voc = -0.25, g = -0.29, a = 0.045)
cs <- list(p = 620, voc = 49.7, isc = 15.56, vmp = 43.0, imp = 14.42, b_voc = -0.25, g = -0.29, a = 0.05)
print(round(rbind("Jinko 590, 5 in series" = hv(je, 5), "Canadian 620, 5 in series" = hv(cs, 5),
                  "LONGi X10 650, 5 in series" = hv(lx, 5), "Jinko 590, 8 in series" = hv(je, 8)), 1))
cat(sprintf("Imp with 3-8%% rear gain, limit 15 A: Jinko 590 %.1f-%.1f, Canadian 620 %.1f-%.1f, X10 650 %.1f-%.1f A\n",
            je$imp * 1.03, je$imp * 1.08, cs$imp * 1.03, cs$imp * 1.08, lx$imp * 1.03, lx$imp * 1.08))
g2 <- data.frame(option = c("T1 Jinko 590", "T2 Canadian 620", "F1 X10 650"), L = c(2278, 2382, 2382), kg = c(31.0, 33.4, 33.5))
g2$ew_m <- (10 * g2$L + 180) / 1000; g2$past_end_m <- (g2$ew_m - ew_now) / 2
g2$mass_kg <- 20 * g2$kg; g2$area_m2 <- 20 * g2$L * 1134 / 1e6; print(g2, digits = 4)
tg_tc <- runif(N, 0.015, 0.030)
base_tc <- sy * (1 + tg_tc) * (1 + bif) * (1 - 0.01)
optT1 <- 20 * 0.59 * e_sma * (1 - runif(N, 0.005, 0.02)) * base_tc
optT2 <- 20 * 0.62 * e_sma * (1 - runif(N, 0.01, 0.03)) * base_tc
optT3 <- (16 * 0.59 * e_sma + 14 * 0.59) * (1 - runif(N, 0, 0.01)) * base_tc
fr <- runif(N, 300, 700)
m15 <- list(T1 = 20 * 590 * runif(N, 0.50, 0.58) + fr, T2 = 20 * 620 * runif(N, 0.57, 0.61) + fr,
            F1 = 20 * 650 * runif(N, 0.40, 0.60) + fr, T3 = 30 * 590 * runif(N, 0.50, 0.58) + fr)
k15 <- list(T1 = optT1, T2 = optT2, F1 = optF1, T3 = optT3)
t15 <- do.call(rbind, lapply(names(m15), function(o) {
  s <- if (o == "T3") "A" else "F1"
  tot <- m15[[o]] + rk[[s]] + el[[s]] + iv[[s]]
  k <- round(q90(k15[[o]]), -1); m <- round(q90(m15[[o]]), -1); q <- round(q90(tot), -1)
  data.frame(option = o, kwh = k[[1]], kwh_lo = k[[2]], kwh_hi = k[[3]], mod = m[[1]], mod_lo = m[[2]], mod_hi = m[[3]],
             total = q[[1]], tot_lo = q[[2]], tot_hi = q[[3]], usd_per_kwh = round(median(tot / k15[[o]]), 2))
}))
print(t15)
i1 <- land(22, 590, 0.09, 0.13)
cat(sprintf("T1 as a new Alibaba import (22 modules): $%.0f (90%% %.0f-%.0f) before AD/CVD of about $%.0f\n",
            median(i1$cost), quantile(i1$cost, .05), quantile(i1$cost, .95), i1$ad))
d21 <- optF1 - optT1
cat(sprintf("X10 minus Jinko 590: %+.0f kWh/yr (90%% %+.0f to %+.0f)\n", median(d21), quantile(d21, .05), quantile(d21, .95)))

## ---- v16: removing the 42 existing LG modules from the site (January 1, 2027) -------------------
# Datasheet: 1640 x 1000 x 35 mm, 16.8 +/- 0.5 kg each. Start point: ZIP 27514.
# ASSUMPTIONS (no recycler has quoted; every price below must be replaced by a quote):
#   recycling fee $15-45 per module (range in 2026 consumer guides); truck or trailer hire $60-150 per day;
#   road distance = 1.2 x great circle; $0.30-0.70 per mile; pickup of two pallets $250-700;
#   resale: 15-32 of 42 pass testing and sell locally at $20-60 each, the rest are recycled.
set.seed(27523)
cat("\nv16. Disposal of the 42 existing modules\n")
n_old <- 42; kg_old <- 16.8
cat(sprintf("Load: %.0f kg (%.0f lb, %.2f short tons); %.1f m3 (%.0f cubic feet); 2 pallets of 21, %.0f kg and %.2f m of modules each\n",
            n_old * kg_old, n_old * kg_old * 2.20462, n_old * kg_old * 2.20462 / 2000,
            n_old * 1.64 * 0.035, n_old * 1.64 * 0.035 * 35.3147, 21 * kg_old, 21 * 0.035))
gc_mi <- function(la, lo, la0 = 35.97, lo0 = -79.03) { r <- pi / 180
  3958.8 * acos(sin(la * r) * sin(la0 * r) + cos(la * r) * cos(la0 * r) * cos((lo - lo0) * r)) }
# Approximate town coordinates, good to a few miles
mi <- 1.2 * c(Creedmoor = gc_mi(36.12, -78.68), Salisbury = gc_mi(35.67, -80.50), Charlotte = gc_mi(35.31, -80.93))
cat("Estimated one-way road miles:", paste(names(mi), round(mi, -1), collapse = ", "), "\n")
fee <- runif(N, 15, 45); hire <- runif(N, 60, 150); permile <- runif(N, 0.30, 0.70)
haul <- function(m) hire + 2 * m * permile
n_ok <- round(runif(N, 15, 32)); price <- runif(N, 20, 60)
disp <- list("Recycle, self-haul to Creedmoor" = n_old * fee + haul(mi[["Creedmoor"]]),
             "Recycle, self-haul to Salisbury" = n_old * fee + haul(mi[["Salisbury"]]),
             "Recycle, pickup of two pallets" = n_old * fee + runif(N, 250, 700),
             "Sell the good ones, recycle the rest" = (n_old - n_ok) * fee + haul(mi[["Creedmoor"]]) - n_ok * price)
t16 <- t(sapply(disp, function(x) round(q90(x), -1))); colnames(t16) <- c("median", "lo90", "hi90")
cat("Net cost in $ (negative = income)\n"); print(t16)

## ---- v17: three rows of narrow modules on the measured 3.36 m rails (January 1, 2027) -----------
# The measurement confirms that 3 rows x 12 of 1,040-1,045 mm wide modules fit without new rails.
#   N1: 36 Qcells Q.PEAK DUO BLK ML-G10+ 410 W (PERC, 1879 x 1045 mm, 22.0 kg), both SMAs, 4 strings of 9
#   N2: the same 36 modules, SMAs 11 + 11 and a Tesla Solar Inverter 7.6 with 7 + 7 (no inverter cap)
#   N3: 36 REC Alpha Pure 2 430 W (HJT, 1865 x 1040 mm, 21.7 kg), strings as N2
# Prices, January 1, 2027: Qcells $167.28 (A1 SolarStore, clearance, $0.41/W) and 32 for $6,112 with shipping
# (Tower Solar, $0.47/W); $0.79/W elsewhere. REC $308-355 ($0.72-0.83/W), out of stock at the dealers checked.
# ASSUMPTIONS: Qcells $0.41-0.55/W; clipping N1 2-5 % (as v10, DC/AC 1.48), N2 and N3 0-1 %;
# temperature gain vs LG: Qcells 1.0-1.7 % (-0.34 %/C), REC 2.2-3.8 % (-0.24 %/C); first-year loss 1.5 % and 1 %;
# no rear-side gain (opaque backsheets); freight $300-700; racking, electrical and inverter items as v14.
set.seed(27524)
cat("\nv17. Three rows of narrow modules on the measured 3.36 m rails\n")
cat(sprintf("Rail needed for 3 rows of 1134 mm modules: %.2f m, %.0f cm more than measured; widest module that fits 3 rows: %.0f mm\n",
            3 * 1.134 + 2 * gap + 2 * 0.0254, 100 * (3 * 1.134 + 2 * gap + 2 * 0.0254 - rail_meas),
            1000 * (rail_meas - 2 * 0.0254 - 2 * gap) / 3))
qc <- list(p = 410, voc = 45.37, isc = 11.20, vmp = 37.64, imp = 10.89, b_voc = -0.27, g = -0.34, a = 0.04)
rc <- list(p = 430, voc = 49.3,  isc = 10.81, vmp = 42.8,  imp = 10.05, b_voc = -0.24, g = -0.24, a = 0.04)
print(round(rbind("Qcells, 9 in series" = hv(qc, 9), "Qcells, 11 in series" = hv(qc, 11), "Qcells, 7 in series" = hv(qc, 7),
                  "REC, 11 in series" = hv(rc, 11), "REC, 7 in series" = hv(rc, 7)), 1))
g3 <- data.frame(option = c("Qcells 410", "REC 430"), L = c(1879, 1865), W = c(1045, 1040), kg = c(22.0, 21.7))
g3$ew_m <- (12 * g3$L + 220) / 1000; g3$past_end_m <- (g3$ew_m - ew_now) / 2
g3$rail_m <- (3 * g3$W + 40 + 50.8) / 1000; g3$mass_kg <- 36 * g3$kg; g3$area_m2 <- 36 * g3$L * g3$W / 1e6
print(g3, digits = 4)
tg_q <- runif(N, 0.010, 0.017); tg_r <- runif(N, 0.022, 0.038)
base_q <- sy * (1 + tg_q) * (1 - 0.015); base_r <- sy * (1 + tg_r) * (1 - 0.01)
optN1 <- 36 * 0.41 * e_sma * (1 - runif(N, 0.02, 0.05)) * base_q
optN2 <- (22 * 0.41 * e_sma + 14 * 0.41) * (1 - runif(N, 0, 0.01)) * base_q
optN3 <- (22 * 0.43 * e_sma + 14 * 0.43) * (1 - runif(N, 0, 0.01)) * base_r
mq <- 36 * 410 * runif(N, 0.41, 0.55) + fr; mr <- 36 * 430 * runif(N, 0.72, 0.83) + fr
k17 <- list(N1 = optN1, N2 = optN2, N3 = optN3, T1 = optT1)
bos <- list(N1 = rk$F1 + el$F1 + iv$F1, N2 = rk$F2 + el$F2 + iv$F2, N3 = rk$F2 + el$F2 + iv$F2,
            T1 = rk$F1 + el$F1 + iv$F1)
m17 <- list(N1 = mq, N2 = mq, N3 = mr, T1 = m15$T1)
c17 <- Map(`+`, m17, bos)
t17 <- do.call(rbind, lapply(names(k17), function(o) {
  k <- round(q90(k17[[o]]), -1); m <- round(q90(m17[[o]]), -1); q <- round(q90(c17[[o]]), -1)
  data.frame(option = o, kwh = k[[1]], kwh_lo = k[[2]], kwh_hi = k[[3]], mod = m[[1]], mod_lo = m[[2]], mod_hi = m[[3]],
             total = q[[1]], tot_lo = q[[2]], tot_hi = q[[3]], usd_per_kwh = round(median(c17[[o]] / k17[[o]]), 2))
}))
print(t17)
dif <- function(a, b, u) cat(sprintf("%s: %+.0f (90%% %+.0f to %+.0f)\n", u, median(a - b), quantile(a - b, .05), quantile(a - b, .95)))
dif(optN1, optT1, "N1 minus Jinko T1, kWh/yr"); dif(c17$N1, c17$T1, "N1 minus Jinko T1, $")
dif(optN2, optN1, "N2 minus N1 (third inverter), kWh/yr"); dif(c17$N2, c17$N1, "N2 minus N1 (third inverter), $")
at_lo <- 36 * 167.28 + fr + bos$N1
cat(sprintf("N1 at the $167.28 listing: $%.0f (90%% %.0f-%.0f)\n", median(at_lo), quantile(at_lo, .05), quantile(at_lo, .95)))
be <- (median(c17$T1 / optT1) * median(optN1) - median(fr + bos$N1)) / (36 * 410)
cat(sprintf("Qcells price at which N1 and Jinko T1 cost the same per first-year kWh: $%.2f/W ($%.0f per module)\n", be, be * 410))

## ---- v18: extending the racking for three rows of 1,134 mm modules (January 1, 2027) ------------
# Rails today: 132 in (3.36 m). Needed: 138 in minimum, 140 in target. 20 rails (10 columns x 2).
# Rule: BOSS splice (12 in long) anywhere except the outside cantilever, so it must sit between the cross pipes.
# R1: cut and re-join existing rails. Each set of 6 rails (two each cut 70/62, 78/54, 86/46) makes 5 rails:
#     70+70, 2 x (78+62), 2 x (86+54); the two 46 in pieces are left over.
# R2: 20 new 14 ft (168 in) XR1000 rails cut to 140 in.
# ASSUMPTIONS: 28 existing rails (counted from the photo); BOSS $7.77-13.68 and 14 ft rail $68.94-123.52
# (listings, January 1, 2027); blade and consumables $60-120; parcel $15-40; rail freight $150-300. Labor excluded.
set.seed(27525)
cat("\nv18. Extending the racking\n")
kerf <- 0.125
joins <- rbind(c(70, 70), c(78, 62), c(78, 62), c(86, 54), c(86, 54))
rail_in <- rowSums(joins) - kerf                                     # worst case: whole kerf lost from one joint
for (ps in c(90, 108)) {                                            # cross-pipe spacing 7.5 ft or 9 ft
  ov <- (140 - ps) / 2
  clr <- min(pmin(joins[, 1] - ov, 140 - joins[, 1] - ov)) - 6       # splice edge to the nearest pipe
  cat(sprintf("Pipes %.1f ft apart: rail overhang %.0f in (%.2f m) today, %.0f in (%.2f m) at 140 in; splice edge at least %.0f in from a pipe\n",
              ps / 12, (132 - ps) / 2, (132 - ps) / 2 * 0.0254, ov, ov * 0.0254, clr))
}
cat(sprintf("Re-joined rails: %.1f in or longer, against 138 in needed; 24 rails cut, 20 made, 20 splices, 4 of 28 left whole\n", min(rail_in)))
r1 <- 20 * runif(N, 7.77, 13.68) + runif(N, 60, 120) + runif(N, 15, 40)
r2 <- 20 * runif(N, 68.94, 123.52) + runif(N, 60, 120) + runif(N, 150, 300)
print(round(rbind("R1 cut and re-join existing rails" = q90(r1), "R2 new 14 ft rails" = q90(r2), "R2 minus R1" = q90(r2 - r1)), -1))
q3 <- data.frame(option = c("Jinko 590, 3 x 10", "LONGi 650, 3 x 10"), L = c(2278, 2382), kg = c(31.0, 33.5))
q3$area_m2 <- 30 * q3$L * 1134 / 1e6; q3$area_pct <- 100 * (q3$area_m2 / 68.88 - 1)
q3$mass_kg <- 30 * q3$kg; q3$mass_pct <- 100 * (q3$mass_kg / 705.6 - 1)
q3$past_end_m <- ((10 * q3$L + 180) / 1000 - ew_now) / 2
q3$rail_past_end_m <- q3$past_end_m - q3$L / 4000                     # outer rail with quarter-point clamps; negative = inside
print(q3, digits = 3)
t3c <- m15$T3 + rk$A + el$A + iv$A
dif(optT3, optN1, "3 x 10 Jinko minus 36 Qcells on existing rails, kWh/yr"); dif(t3c, c17$N1, "3 x 10 Jinko minus 36 Qcells, $")

## ---- v19: needs estimate for a 650 W class module, such as the LONGi LR7-72HVD (January 1, 2027) -
# L20: 2 rows x 10 on the existing rails, both SMAs, 4 strings of 5 (option F1 of v14).
# L30: 3 rows x 10 on 140 in rails (v18), SMAs 8 + 8, Tesla Solar Inverter 7.6 with 7 + 7 (option A of v5).
# LONGi DG manual V19 draft (2025-01-23): rails crossing the long frame, clamps 500-600 mm from each end, +5400/-2400 Pa test load.
# ASSUMPTIONS: module price $0.40-0.60/W (no US stock found); clamps, sleeves, wire and breakers $500-1,500 for L30; other items as v14-v18.
set.seed(27526)
cat("\nv19. Needs for a 650 W class module\n")
D <- c(0.500, 0.600); pe <- ((10 * 2.382 + 0.18) - ew_now) / 2
cat(sprintf("Clamps 500-600 mm in: rails of one module %.2f-%.2f m apart; outer rail %.2f-%.2f m inside today's array edge\n",
            2.382 - 2 * D[2], 2.382 - 2 * D[1], D[1] - pe, D[2] - pe))
per <- optF1 / 20                                                    # kWh per module per year on the SMAs
cat("Output per module, kWh/yr: "); print(round(q90(per)))
need <- rbind("Match a healthy 2016 array" = q90(lg_kwh / per), "14,171 kWh/yr (2016 state filing)" = q90(14171 / per),
              "20,000 kWh/yr" = q90(20000 / per), "25,000 kWh/yr" = q90(25000 / per))
print(round(need, 1))
fr19 <- runif(N, 300, 700); mp <- runif(N, 0.40, 0.60); b30 <- runif(N, 500, 1500)
items <- list(
  L20 = list(modules = 20 * 650 * mp + fr19, rails = 0 * mp, clamps_wire = rk$F1, inverter = iv$F1, elec_permit = el$F1),
  L30_extend = list(modules = 30 * 650 * mp + fr19, rails = r1, clamps_wire = b30, inverter = iv$A, elec_permit = el$A),
  L30_new = list(modules = 30 * 650 * mp + fr19, rails = r2, clamps_wire = b30, inverter = iv$A, elec_permit = el$A))
print(round(t(sapply(items, function(x) sapply(x, median))), -1))
tot <- lapply(items, function(x) Reduce(`+`, x)); k19 <- list(L20 = optF1, L30_extend = optA, L30_new = optA)
print(do.call(rbind, lapply(names(tot), function(o) { q <- round(q90(tot[[o]]), -1); k <- round(q90(k19[[o]]), -1)
  data.frame(option = o, kwh = k[[1]], kwh_lo = k[[2]], kwh_hi = k[[3]], total = q[[1]], tot_lo = q[[2]], tot_hi = q[[3]],
             usd_per_kwh = round(median(tot[[o]] / k19[[o]]), 2)) })))
dif(optA, optN1, "L30 minus 36 Qcells, kWh/yr"); dif(tot$L30_extend, c17$N1, "L30 (extended rails) minus 36 Qcells, $")
dif(optF1, optN1, "L20 minus 36 Qcells, kWh/yr"); dif(tot$L20, c17$N1, "L20 minus 36 Qcells, $")
cat(sprintf("Each $0.10/W on the module price moves L20 by $%.0f and L30 by $%.0f\n", 1300, 1950))
cat(sprintf("Mass: %.0f kg for 20, %.0f kg for 30 (today 706); module %.2f psf; widest module for 3 rows on 140 in rails %.0f mm\n",
            20 * 33.5, 30 * 33.5, 33.5 * 2.20462 / (2.382 * 1.134 * 10.7639), (140 * 25.4 - 50.8 - 40) / 3))
own <- lapply(items, function(x) Reduce(`+`, x[-1]))                 # the September 2025 pallet of 36, if unused and accepted
cat("Without buying modules, $:\n"); print(round(t(sapply(own, q90)), -1))

## ---- v20: maximum generation, all modules bought new (January 1, 2027) --------------------------
# Owner's goal: as much generation as possible; household use is not a sizing input; no modules in hand.
#   X30: 30 Trina Vertex N TSM-630NEG19RC.20 (TOPCon, 2382 x 1134 mm, 33 kg), 3 rows x 10 on 140 in rails;
#        SMAs 8 + 8, Tesla Solar Inverter 7.6 with 7 + 7. Sold as a pallet of 36, so 6 spares.
#   J30: the same with Jinko JKM635N-66HL4M-BDV, pallet of 36.
#   X36: 36 Trina, 4 rows x 9 on rails of 184 in cut from 17 ft; SMAs 8 + 8 and a new 10 kW inverter with 10 + 10
#        (20 kW AC in all). SCREENING ONLY: needs an engineer's approval of piers and footings, which are NOT priced.
# ASSUMPTIONS: Trina $0.32-0.40/W (two dealers, $7,346-7,519 a pallet), Jinko 635 $8,801-9,700 a pallet; freight and
# unloading $400-1,000 (Trina) or $899-1,300 (Jinko, from Nevada); SMA current limit costs 0.5-3 % on its strings;
# X36: 10 kW inverter $2,000-3,500, clipping 1-4 %, 17 ft rails $95-160 each, engineering $800-2,500, electrical $2,500-6,000.
set.seed(27527)
cat("\nv20. Maximum generation\n")
tr <- list(p = 630, voc = 48.9, isc = 16.38, vmp = 40.68, imp = 15.49, b_voc = -0.24, g = -0.29, a = 0.04)
jb <- list(p = 635, voc = 49.68, isc = 16.26, vmp = 41.16, imp = 15.43, b_voc = -0.25, g = -0.29, a = 0.045)
print(round(rbind("Trina 630, 8 in series" = hv(tr, 8), "Trina 630, 7 in series" = hv(tr, 7), "Trina 630, 10 in series" = hv(tr, 10),
                  "Jinko 635, 8 in series" = hv(jb, 8)), 1))
cat(sprintf("Trina Imp with 3-8%% rear gain: %.1f-%.1f A (SMA 15 A); #10 DC wire: 1.25 x Isc x 1.08 = %.1f A vs %.1f A derated; 1.56 x = %.1f A vs 35 A\n",
            tr$imp * 1.03, tr$imp * 1.08, 1.25 * 1.08 * tr$isc, amp90, 1.5625 * 1.08 * tr$isc))
cl <- 1 - runif(N, 0.005, 0.03); ct <- 1 - runif(N, 0, 0.01)
optX30 <- (16 * 0.630 * e_sma * cl + 14 * 0.630 * ct) * base_tc
optJ30 <- (16 * 0.635 * e_sma * cl + 14 * 0.635 * ct) * base_tc
optX36 <- (16 * 0.630 * e_sma * cl + 20 * 0.630 * eff(0.97) * (1 - runif(N, 0.01, 0.04))) * base_tc
pal_t <- 36 * 630 * runif(N, 0.32, 0.40) + runif(N, 400, 1000); pal_j <- runif(N, 8801, 9700) + runif(N, 899, 1300)
rest <- b30 + iv$A + el$A
c20 <- list("X30 Trina 630, extended rails" = pal_t + r1 + rest, "X30 Trina 630, new rails" = pal_t + r2 + rest,
            "J30 Jinko 635, extended rails" = pal_j + r1 + rest,
            "X36 Trina 630, 4 rows (footings excluded)" = pal_t + 18 * runif(N, 95, 160) + runif(N, 210, 420) + b30 +
              runif(N, 2000, 3500) + runif(N, 800, 2500) + runif(N, 2500, 6000))
k20 <- list(optX30, optX30, optJ30, optX36)
print(do.call(rbind, lapply(seq_along(c20), function(i) { q <- round(q90(c20[[i]]), -1); k <- round(q90(k20[[i]]), -1)
  data.frame(option = names(c20)[i], kwh = k[[1]], kwh_lo = k[[2]], kwh_hi = k[[3]], total = q[[1]], tot_lo = q[[2]], tot_hi = q[[3]],
             usd_per_kwh = round(median(c20[[i]] / k20[[i]]), 2)) })), right = FALSE)
dif(optX30, optN1, "X30 minus 36 Qcells, kWh/yr"); dif(c20[[1]], c17$N1, "X30 (extended rails) minus 36 Qcells, $")
dif(optX30, optT3, "X30 minus 30 Jinko 590, kWh/yr"); dif(optA, optX30, "30 LONGi 650 minus X30, kWh/yr")
dif(optX36, optX30, "X36 minus X30, kWh/yr"); dif(c20[[4]], c20[[1]], "X36 minus X30, $ (footings excluded)")
cat(sprintf("X30 against a healthy 2016 array: %+.0f%%\n", 100 * (median(optX30 / lg_kwh) - 1)))
g20 <- data.frame(option = c("X30", "X36"), rows = c(3, 4), cols = c(10, 9)); g20$n <- g20$rows * g20$cols
g20$kWdc <- g20$n * 0.63; g20$rail_in <- (g20$rows * 1134 + (g20$rows - 1) * 20 + 50.8) / 25.4
g20$ew_m <- (g20$cols * 2382 + (g20$cols - 1) * 20) / 1000; g20$area_m2 <- g20$n * 2.382 * 1.134; g20$mass_kg <- g20$n * 33
g20$area_pct <- 100 * (g20$area_m2 / 68.88 - 1); g20$mass_pct <- 100 * (g20$mass_kg / 705.6 - 1); print(g20, digits = 3)
cat(sprintf("X36: front edge drops %.2f m at 30 degrees; rail overhang past pipes 7.5 ft apart: %.0f in\n", (184 - 132) / 2 * 0.0254 * sin(pi / 6), (184 - 90) / 2))
cat(sprintf("Trina clamps 420-520 mm in (manual UM-M-0002 Ver. M, +5400/-2400 Pa): outer rail %.2f-%.2f m inside today's edge (10 columns)\n", 0.42 - pe, 0.52 - pe))
cat("Duke size test, yearly use needed (kWh) for 10.0, 17.6 and 20.0 kW AC:", round(c(10, 17.6, 20) * 0.13 * 8760), "\n")
