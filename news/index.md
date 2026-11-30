# Changelog

## dsarima 0.1.0

- First release.
- [`dsarima()`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md):
  double and multiple seasonal ARIMA(X) models by conditional least
  squares, with the residual recursion and its exact Jacobian in C++,
  Levenberg-Marquardt optimisation, zero or CSS conditioning, subset
  lags and regression with seasonal ARIMA errors.
- `summary(fit, style = "classic")`: a classic Box-Jenkins estimation
  report.
- Identification:
  [`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md),
  [`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md),
  [`ds_acf_theory()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf_theory.md),
  [`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md).
- Selection and checking:
  [`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md),
  [`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md),
  [`overfit()`](https://novrisuhermi.github.io/dsarima/reference/overfit.md),
  [`lb_table()`](https://novrisuhermi.github.io/dsarima/reference/lb_table.md),
  [`plot()`](https://rdrr.io/r/graphics/plot.default.html) diagnostics.
- Forecasting with psi-weight intervals
  ([`predict()`](https://rdrr.io/r/stats/predict.html),
  [`forecast()`](https://generics.r-lib.org/reference/forecast.html)),
  and simulation
  ([`dsarima_sim()`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md),
  [`simulate()`](https://rdrr.io/r/stats/simulate.html)).
- Data: `elec_taylor`, `elec_vic`, `calls_bank`, `ped_bourke`,
  `ped_southern_cross`, `m4_h410` and the simulated `dssim`.
