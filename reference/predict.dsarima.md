# Predictions from a double seasonal ARIMA fit

Point forecasts and their standard errors on the transformed scale.
Future shocks are set to zero in the difference equation of the fitted
model, and the standard error of the \\h\\-step forecast is
\\\sigma\sqrt{\sum\_{j\<h}\psi_j^2}\\ with the \\\psi\\-weights of the
full model including the differences.

## Usage

``` r
# S3 method for class 'dsarima'
predict(object, n.ahead = 1L, newxreg = NULL, se.fit = TRUE,
  ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- n.ahead:

  forecast horizon.

- newxreg:

  future values of the regressors, one row per step.

- se.fit:

  return standard errors?

- ...:

  unused.

## Value

A list with time series `pred` and (if `se.fit`) `se`, on the
transformed scale.

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
p <- predict(fit, n.ahead = 24)
exp(p$pred)
#> Time Series:
#> Start = c(85, 1) 
#> End = c(85, 24) 
#> Frequency = 24 
#>  [1] 4109.195 3793.448 3525.981 3404.777 3454.014 3745.300 4513.163 5144.556
#>  [9] 5359.068 5240.023 5050.825 4934.759 4832.445 4787.879 4743.432 4730.552
#> [17] 4889.408 5174.354 5579.182 5484.716 5217.816 4852.471 4473.894 4618.660
```
