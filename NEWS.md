# dsarima 0.1.0

* First release.
* `dsarima()`: double and multiple seasonal ARIMA(X) models by conditional
  least squares, with the residual recursion and its exact Jacobian in C++,
  Levenberg-Marquardt optimisation, zero or CSS conditioning, subset lags and
  regression with seasonal ARIMA errors.
* `summary(fit, style = "classic")`: a classic Box-Jenkins estimation report.
* Identification: `ds_identify()`, `ds_acf()`, `ds_acf_theory()`,
  `seasonal_strength()`.
* Selection and checking: `ds_grid()`, `auto_dsarima()`, `overfit()`,
  `lb_table()`, `plot()` diagnostics.
* Forecasting with psi-weight intervals (`predict()`, `forecast()`), and
  simulation (`dsarima_sim()`, `simulate()`).
* Data: `elec_taylor`, `elec_vic`, `calls_bank`, `ped_bourke`,
  `ped_southern_cross`, `m4_h410` and the simulated `dssim`.
