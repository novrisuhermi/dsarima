# dsarima: double and multiple seasonal ARIMA models

Box-Jenkins modelling of series with nested seasonal cycles, such as
hourly data with a daily and a weekly cycle. The main functions are
[`ds_identify`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md),
[`seasonal_strength`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md)
and
[`ds_acf`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md)
for identification,
[`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md)
for conditional least squares estimation in compiled code (with a
classic report through `summary(fit, style = "classic")`),
[`lb_table`](https://novrisuhermi.github.io/dsarima/reference/lb_table.md)
and
[`overfit`](https://novrisuhermi.github.io/dsarima/reference/overfit.md)
for diagnostic checking,
[`ds_grid`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md)
and
[`auto_dsarima`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
for order selection,
[`forecast.dsarima`](https://novrisuhermi.github.io/dsarima/reference/forecast.dsarima.md)
for forecasting and
[`dsarima_sim`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md)
for simulation.
