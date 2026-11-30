# Automatic double seasonal ARIMA modelling

Chooses the seasonal differences from the strength of each cycle
([`seasonal_strength`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md)),
the regular difference with the Phillips-Perron unit root test on the
seasonally differenced series, and the ARMA orders by an exhaustive
search with
[`ds_grid`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md);
the best model by the chosen criterion is refitted and returned.

## Usage

``` r
auto_dsarima(y, period = NULL, d = NULL, D = NULL, max.p = 2L, max.q = 2L,
  max.P = 1L, max.Q = 1L, criterion = c("SBC", "AIC", "AICc"),
  transform = c("none", "log", "sqrt"), trace = FALSE, ...)
```

## Arguments

- y:

  a numeric vector or time series.

- period:

  seasonal periods; see
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md).

- d, D:

  differences; estimated when `NULL`.

- max.p, max.q, max.P, max.Q:

  largest orders searched.

- criterion:

  criterion used to sort the table: `"SBC"` (BIC), `"AIC"` or `"AICc"`.

- transform:

  `"none"`, `"log"` or `"sqrt"`.

- trace:

  print the chosen differences and the best models?

- ...:

  further arguments to
  [`dsarima`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md).

## Value

The selected `"dsarima"` fit, with the grid as component `selection`.

## Examples

``` r
# \donttest{
fit <- auto_dsarima(elec_vic, transform = "log", max.p = 1, max.q = 1)
fit
#> ARIMA(1,0,1)(1,1,1)[24](0,1,1)[168] on the log scale
#> Series: elec_vic
#> Method: conditional least squares (pre-sample values set to zero)
#> 
#> Coefficients:
#>          ar1     ma1  sar24_1  sma24_1  sma168_1
#>       0.9306  0.5302   0.1710  -0.7425   -0.7212
#> s.e.  0.0088  0.0203   0.0361   0.0251    0.0180
#> 
#> sigma^2 = 0.00010895,  conditional log likelihood = 5736.01
#> AIC = -11460.02   AICc = -11459.97   BIC = -11426.96
#> 1824 residuals; 192 observations used for differencing and conditioning
head(fit$selection)
#>   p q P1 Q1 P2 Q2                               model k       sigma2       AIC
#> 1 1 1  1  1  0  1 ARIMA(1,0,1)(1,1,1)[24](0,1,1)[168] 5 0.0001089508 -11462.02
#> 2 1 1  1  1  1  1 ARIMA(1,0,1)(1,1,1)[24](1,1,1)[168] 6 0.0001089979 -11460.23
#> 3 1 1  0  1  0  1 ARIMA(1,0,1)(0,1,1)[24](0,1,1)[168] 4 0.0001105527 -11436.39
#> 4 1 1  0  1  1  1 ARIMA(1,0,1)(0,1,1)[24](1,1,1)[168] 5 0.0001106127 -11434.40
#> 5 1 1  1  1  1  0 ARIMA(1,0,1)(1,1,1)[24](1,1,0)[168] 5 0.0001247152 -11215.53
#> 6 1 1  1  0  0  1 ARIMA(1,0,1)(1,1,0)[24](0,1,1)[168] 4 0.0001257491 -11201.47
#>         SBC      AICc n.insig LB.p stationary invertible converged
#> 1 -11434.47 -11459.97       0    0       TRUE       TRUE      TRUE
#> 2 -11427.18 -11458.17       1    0       TRUE       TRUE      TRUE
#> 3 -11414.35 -11434.36       0    0       TRUE       TRUE      TRUE
#> 4 -11406.86 -11432.36       1    0       TRUE       TRUE      TRUE
#> 5 -11187.98 -11213.48       0    0       TRUE       TRUE      TRUE
#> 6 -11179.43 -11199.43       0    0       TRUE       TRUE      TRUE
# }
```
