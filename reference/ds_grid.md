# Grid of double seasonal ARIMA models

Fits every combination of the given non-seasonal and seasonal orders
with the same differencing and reports the information criteria AIC and
SBC. With the default `conditioning = "zero"` all models use the same
residuals, so the criteria are comparable; with `conditioning = "css"` a
common conditioning (the largest AR lag of the grid) is imposed for the
same reason. Thanks to the compiled recursion a grid of 144 models for
hourly data takes about a second.

## Usage

``` r
ds_grid(y, period = NULL, d = 0L, D = NULL, p = 0:2, q = 0:2, P = 0:1,
  Q = 0:1, criterion = c("SBC", "AIC", "AICc"), ...)
```

## Arguments

- y:

  a numeric vector or time series.

- period:

  seasonal periods; see
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md).

- d, D:

  regular and seasonal differences (`D` one per period).

- p, q:

  candidate non-seasonal orders.

- P, Q:

  candidate seasonal orders, used for every period.

- criterion:

  criterion used to sort the table: `"SBC"` (BIC), `"AIC"` or `"AICc"`.

- ...:

  further arguments to
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md),
  such as `transform` or `include.mean`.

## Value

A data frame with one row per model, sorted by the criterion, with the
orders, the number of parameters, the residual variance, AIC, SBC, AICc,
the number of non-significant ARMA coefficients at 5%, the Ljung-Box
p-value at the longest seasonal lag (at most a fifth of the residuals)
and flags for stationarity, invertibility and convergence.

## Examples

``` r
g <- ds_grid(log(elec_vic), d = 1, D = c(1, 1), p = 0:1, q = 0:1)
head(g)
#>   p q P1 Q1 P2 Q2                               model k       sigma2       AIC
#> 1 1 1  1  1  0  1 ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] 5 0.0001084776 -11463.66
#> 2 1 1  1  1  1  1 ARIMA(1,1,1)(1,1,1)[24](1,1,1)[168] 6 0.0001085355 -11461.69
#> 3 1 1  0  1  0  1 ARIMA(1,1,1)(0,1,1)[24](0,1,1)[168] 4 0.0001097119 -11444.04
#> 4 1 1  0  1  1  1 ARIMA(1,1,1)(0,1,1)[24](1,1,1)[168] 5 0.0001097719 -11442.04
#> 5 0 1  1  1  0  1 ARIMA(0,1,1)(1,1,1)[24](0,1,1)[168] 4 0.0001103390 -11433.65
#> 6 0 1  1  1  1  1 ARIMA(0,1,1)(1,1,1)[24](1,1,1)[168] 5 0.0001103865 -11431.86
#>         SBC      AICc n.insig         LB.p stationary invertible converged
#> 1 -11436.12 -11461.62       0 2.540457e-11       TRUE       TRUE      TRUE
#> 2 -11428.64 -11459.63       1 1.835221e-11       TRUE       TRUE      TRUE
#> 3 -11422.00 -11442.00       0 6.128431e-14       TRUE       TRUE      TRUE
#> 4 -11414.50 -11439.99       1 4.429790e-14       TRUE       TRUE      TRUE
#> 5 -11411.61 -11431.61       0 0.000000e+00       TRUE       TRUE      TRUE
#> 6 -11404.32 -11429.82       1 0.000000e+00       TRUE       TRUE      TRUE
```
