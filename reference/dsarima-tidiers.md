# Tidy summaries of double seasonal ARIMA fits and forecasts

Methods for the
[`tidy()`](https://generics.r-lib.org/reference/tidy.html),
[`glance()`](https://generics.r-lib.org/reference/glance.html) and
[`augment()`](https://generics.r-lib.org/reference/augment.html)
generics that return tibbles, so that results can be joined, filtered,
plotted with ggplot2 or exported like any other data frame.

## Usage

``` r
# S3 method for class 'dsarima'
tidy(x, conf.int = FALSE, conf.level = 0.95, ...)

# S3 method for class 'dsarima'
glance(x, ...)

# S3 method for class 'dsarima'
augment(x, ...)

# S3 method for class 'dsforecast'
tidy(x, ...)
```

## Arguments

- x:

  a `"dsarima"` fit or a `"dsforecast"` forecast.

- conf.int:

  add confidence intervals for the coefficients?

- conf.level:

  their confidence level.

- ...:

  unused.

## Value

A tibble.

## Details

[`tidy()`](https://generics.r-lib.org/reference/tidy.html) on a fit
gives one row per coefficient (R sign convention) with its standard
error, t statistic and p-value on \\m - k\\ degrees of freedom;
[`glance()`](https://generics.r-lib.org/reference/glance.html) gives one
row with the fit statistics, including the p-values of the Ljung-Box
test at the longest seasonal lag and of the Jarque-Bera normality test;
[`augment()`](https://generics.r-lib.org/reference/augment.html) gives
one row per observation with the time stamp, the observation, the
one-step fitted value (on the original scale) and the residual (on the
scale of the fit).
[`tidy()`](https://generics.r-lib.org/reference/tidy.html) on a forecast
gives one row per step with the time stamp, the point forecast, its
standard error and the interval limits.

## Examples

``` r
fit <- dsarima(elec_vic, order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
tidy(fit, conf.int = TRUE)
#> # A tibble: 3 × 7
#>   term     estimate std.error statistic   p.value conf.low conf.high
#>   <chr>       <dbl>     <dbl>     <dbl>     <dbl>    <dbl>     <dbl>
#> 1 ma1         0.534    0.0198      26.9 1.50e-134    0.495     0.573
#> 2 sma24_1    -0.685    0.0175     -39.1 2.91e-243   -0.719    -0.650
#> 3 sma168_1   -0.736    0.0173     -42.5 5.53e-275   -0.770    -0.702
glance(fit)
#> # A tibble: 1 × 16
#>   model    transform  sigma2 logLik     AIC    AICc     BIC     SBC  nobs n.cond
#>   <chr>    <chr>       <dbl>  <dbl>   <dbl>   <dbl>   <dbl>   <dbl> <int>  <int>
#> 1 ARIMA(0… log       1.12e-4  5707. -11406. -11406. -11384. -11392.  1823    193
#> # ℹ 6 more variables: lb.lag <dbl>, lb.p.value <dbl>, jb.p.value <dbl>,
#> #   iterations <int>, converged <lgl>, time <dbl>
augment(fit)
#> # A tibble: 2,016 × 5
#>    time                .observed .fitted .resid .std.resid
#>    <dttm>                  <dbl>   <dbl>  <dbl>      <dbl>
#>  1 2014-06-16 00:00:00     4168.      NA     NA         NA
#>  2 2014-06-16 01:00:00     3793.      NA     NA         NA
#>  3 2014-06-16 02:00:00     3524.      NA     NA         NA
#>  4 2014-06-16 03:00:00     3406.      NA     NA         NA
#>  5 2014-06-16 04:00:00     3455.      NA     NA         NA
#>  6 2014-06-16 05:00:00     3722.      NA     NA         NA
#>  7 2014-06-16 06:00:00     4547.      NA     NA         NA
#>  8 2014-06-16 07:00:00     5377.      NA     NA         NA
#>  9 2014-06-16 08:00:00     5796.      NA     NA         NA
#> 10 2014-06-16 09:00:00     5884.      NA     NA         NA
#> # ℹ 2,006 more rows
tidy(forecast(fit, h = 24))
#> # A tibble: 24 × 8
#>    time                 step .mean    .se .lower_80 .upper_80 .lower_95
#>    <dttm>              <int> <dbl>  <dbl>     <dbl>     <dbl>     <dbl>
#>  1 2014-09-08 00:00:00     1 4109. 0.0106     4054.     4165.     4025.
#>  2 2014-09-08 01:00:00     2 3793. 0.0194     3700.     3889.     3652.
#>  3 2014-09-08 02:00:00     3 3526. 0.0253     3414.     3642.     3356.
#>  4 2014-09-08 03:00:00     4 3405. 0.0300     3276.     3538.     3210.
#>  5 2014-09-08 04:00:00     5 3454. 0.0341     3306.     3608.     3231.
#>  6 2014-09-08 05:00:00     6 3745. 0.0378     3568.     3931.     3478.
#>  7 2014-09-08 06:00:00     7 4513. 0.0411     4281.     4757.     4164.
#>  8 2014-09-08 07:00:00     8 5145. 0.0442     4861.     5444.     4718.
#>  9 2014-09-08 08:00:00     9 5359. 0.0471     5045.     5692.     4887.
#> 10 2014-09-08 09:00:00    10 5240. 0.0498     4916.     5585.     4753.
#> # ℹ 14 more rows
#> # ℹ 1 more variable: .upper_95 <dbl>
```
