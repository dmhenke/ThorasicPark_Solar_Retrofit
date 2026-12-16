# ThorasicPark solar retrofit: string sizing, DC/AC ratios, and energy estimate
# Base R only. Assumptions are flagged; replace with measured values when known.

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
