# Automatic double seasonal ARIMA modelling

Identifies, estimates and selects a double (or multiple) seasonal ARIMA
model automatically, in the spirit of `forecast::auto.arima()`;
`auto.dsarima()` is the same function under the familiar name.

## Usage

``` r
auto_dsarima(y, period = NULL, d = NULL, D = NULL, max.p = 2L, max.q = 2L,
  max.P = 1L, max.Q = 1L, criterion = c("SBC", "AIC", "AICc"),
  transform = c("none", "log", "sqrt"), unit.root = 0.9, trace = FALSE, ...)

auto.dsarima(y, ...)
```

## Arguments

- y:

  a numeric vector or time series.

- period:

  seasonal periods; see
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md).

- d, D:

  differences; chosen automatically when `NULL`.

- max.p, max.q, max.P, max.Q:

  largest orders searched.

- criterion:

  criterion used to sort the table: `"SBC"` (BIC), `"AIC"` or `"AICc"`.

- transform:

  `"none"`, `"log"` or `"sqrt"`.

- unit.root:

  threshold for the near-unit-root refinement (step 3); use `Inf` to
  switch it off.

- trace:

  print the chosen differences and the best models?

- ...:

  further arguments to
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md).

## Value

The selected `"dsarima"` fit, with the table of all fitted models of the
last search as component `selection` and the chosen differences as
component `differences`.

## Details

The procedure has three steps.

1.  Seasonal differences are chosen from the strength of each cycle
    ([`seasonal_strength`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md),
    threshold 0.64), longest period first: because \\1 - B^{s_2}\\
    contains \\1 - B^{s_1}\\ when \\s_1\\ divides \\s_2\\, the shorter
    cycle is judged on the series already differenced at the longer
    period. The regular difference is chosen with the Phillips-Perron
    test on the seasonally differenced series.

2.  All combinations of \\p \le\\ `max.p`, \\q \le\\ `max.q`, \\P_k
    \le\\ `max.P` and \\Q_k \le\\ `max.Q` for every period are fitted by
    [`ds_grid`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md)
    with the same residuals, and the stationary and invertible model
    with the smallest criterion is kept.

3.  If the selected model has an autoregressive factor close to a unit
    root (sum of its coefficients at least `unit.root`) where no
    difference was taken, that difference is added and the search is
    repeated, as a Box-Jenkins analyst would do.

Because a fit takes milliseconds, the complete search over 144 models
for hourly data runs in a few seconds. The article "Automatic modelling"
on the package website reports how often the procedure recovers known
models in a simulation study.

## Examples

``` r
# \donttest{
fit <- auto.dsarima(elec_vic, transform = "log")
fit
#> ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] on the log scale
#> Series: elec_vic
#> Method: conditional least squares (pre-sample values set to zero)
#> 
#> Coefficients:
#>          ar1     ma1  sar24_1  sma24_1  sma168_1
#>       0.2674  0.3187   0.1497  -0.7468   -0.7197
#> s.e.  0.0421  0.0413   0.0351   0.0242    0.0179
#> 
#> sigma^2 = 0.00010848,  conditional log likelihood = 5736.83
#> AIC = -11461.66   AICc = -11461.62   BIC = -11428.61
#> 1823 residuals; 193 observations used for differencing and conditioning
head(fit$selection[, c("model", "k", "SBC", "n.insig", "LB.p")])
#>                                 model k       SBC n.insig         LB.p
#> 1 ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] 5 -11436.12       0 2.540457e-11
#> 2 ARIMA(2,1,0)(1,1,1)[24](0,1,1)[168] 5 -11433.14       0 2.556622e-12
#> 3 ARIMA(0,1,2)(1,1,1)[24](0,1,1)[168] 5 -11430.40       0 1.902922e-13
#> 4 ARIMA(2,1,1)(1,1,1)[24](0,1,1)[168] 6 -11429.56       2 9.492318e-11
#> 5 ARIMA(1,1,2)(1,1,1)[24](0,1,1)[168] 6 -11428.79       2 2.588374e-11
#> 6 ARIMA(1,1,1)(1,1,1)[24](1,1,1)[168] 6 -11428.64       1 1.835221e-11
# }
```
