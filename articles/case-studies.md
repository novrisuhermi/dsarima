# Case studies

``` r

library(dsarima)
library(ggplot2)
```

Each case keeps the last week as a holdout sample, chooses a model on
the rest with
[`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md),
and compares its forecasts with the seasonal naive forecast (the value
one week earlier).

``` r

holdout <- function(y, h) {
  n <- length(y)
  train <- stats::ts(y[seq_len(n - h)], frequency = frequency(y))
  attributes(train)[c("periods", "time", "units")] <-
    list(attr(y, "periods"), attr(y, "time")[seq_len(n - h)], attr(y, "units"))
  list(train = train, test = as.numeric(y)[n - h + seq_len(h)])
}
rmse <- function(e) sqrt(mean(e^2))
```

## Electricity demand in England and Wales

Half-hourly demand, periods 48 and 336 (Taylor, 2003).

``` r

s <- holdout(elec_taylor, 336)
fit <- auto_dsarima(s$train, max.p = 1, max.q = 1)
fit$label
#> [1] "ARIMA(0,1,0)(0,1,1)[48](0,1,1)[336]"
fc <- forecast(fit, h = 336)
c(dsarima = rmse(s$test - fc$mean),
  seasonal_naive = rmse(s$test - utils::tail(as.numeric(s$train), 336)))
#>        dsarima seasonal_naive 
#>       889.8909       488.8418
autoplot(fc, n.history = 672)
```

![](case-studies_files/figure-html/taylor-1.png)

## Call arrivals at a bank

Calls per half hour on weekdays, periods 28 and 140. The square root
stabilises the variance of the counts, and the time axis skips nights
and weekends.

``` r

seasonal_strength(calls_bank, transform = "sqrt")
#>   period  strength D
#> 1     28 0.9813503 1
#> 2    140 0.5310975 0
s <- holdout(calls_bank, 140)
fit <- auto_dsarima(s$train, transform = "sqrt", max.p = 1, max.q = 1)
fit$label
#> [1] "ARIMA(0,1,1)(1,1,1)[28](1,0,1)[140]"
fc <- forecast(fit, h = 140)
c(dsarima = rmse(s$test - fc$mean),
  seasonal_naive = rmse(s$test - utils::tail(as.numeric(s$train), 140)))
#>        dsarima seasonal_naive 
#>      197.37937       82.56353
autoplot(fc, n.history = 280)
```

![](case-studies_files/figure-html/calls-1.png)

## Pedestrians in Bourke Street Mall

Hourly counts, periods 24 and 168.

``` r

s <- holdout(ped_bourke, 168)
fit <- auto_dsarima(s$train, transform = "sqrt", max.p = 1, max.q = 1)
fit$label
#> [1] "ARIMA(1,0,1)(1,0,1)[24](0,1,1)[168]"
tidy(fit)
#> # A tibble: 5 × 5
#>   term     estimate std.error statistic   p.value
#>   <chr>       <dbl>     <dbl>     <dbl>     <dbl>
#> 1 ar1         0.827    0.0190     43.6  4.13e-278
#> 2 ma1        -0.250    0.0326     -7.66 3.03e- 14
#> 3 sar24_1     0.750    0.0881      8.52 3.49e- 17
#> 4 sma24_1    -0.650    0.101      -6.46 1.36e- 10
#> 5 sma168_1   -0.714    0.0196    -36.4  4.12e-214
fc <- forecast(fit, h = 168)
c(dsarima = rmse(s$test - fc$mean),
  seasonal_naive = rmse(s$test - utils::tail(as.numeric(s$train), 168)))
#>        dsarima seasonal_naive 
#>       121.5425       249.4783
autoplot(fc, n.history = 336)
```

![](case-studies_files/figure-html/ped-1.png)
