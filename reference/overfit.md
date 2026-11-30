# Overfitting check

Adds one extra coefficient to each factor of the model in turn (the next
non-seasonal AR or MA lag, or the next seasonal AR or MA lag of each
period), refits, and reports the extra coefficient with its t test and
the change in the information criteria. If the model is adequate the
extra coefficients are not significant and the criteria increase.

## Usage

``` r
overfit(object)
```

## Arguments

- object:

  a `"dsarima"` fit.

## Value

A data frame with one row per extended model: the added term, its
estimate, standard error, t value and p-value, and the changes in AIC
and SBC relative to `object`.

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
overfit(fit)
#>                                 model              added     estimate
#> 1 ARIMA(1,1,1)(0,1,1)[24](0,1,1)[168]            AR: ar1  0.279671998
#> 2 ARIMA(0,1,2)(0,1,1)[24](0,1,1)[168]            MA: ma2  0.132685514
#> 3 ARIMA(0,1,1)(1,1,1)[24](0,1,1)[168]   SAR(24): sar24_1  0.164660568
#> 4 ARIMA(0,1,1)(0,1,2)[24](0,1,1)[168]   SMA(24): sma24_2 -0.124112069
#> 5 ARIMA(0,1,1)(0,1,1)[24](1,1,1)[168] SAR(168): sar168_1 -0.006634748
#> 6 ARIMA(0,1,1)(0,1,1)[24](0,1,2)[168] SMA(168): sma168_2  0.004713636
#>    std.error    t.value      p.value       dAIC       dSBC
#> 1 0.04105211  6.8126093 1.298409e-11 -35.561855 -30.053616
#> 2 0.02335667  5.6808396 1.557501e-08 -29.722220 -24.213981
#> 3 0.03442264  4.7834966 1.861559e-06 -25.171351 -19.663113
#> 4 0.02361456 -5.2557446 1.647748e-07 -27.564511 -22.056272
#> 5 0.03395682 -0.1953878 8.451112e-01   1.961802   7.470040
#> 6 0.02499855  0.1885564 8.504616e-01   1.963134   7.471373
```
