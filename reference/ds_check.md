# Complete diagnostic check of a fitted model

Collects the three groups of tests of the Box-Jenkins diagnostic step
with a decision at level `alpha`: t tests of the significance of every
coefficient, Ljung-Box tests of the residuals at several lags (including
the seasonal lags), and normality tests of the residuals.

## Usage

``` r
ds_check(object, alpha = 0.05, lags = NULL)
```

## Arguments

- object:

  a `"dsarima"` fit.

- alpha:

  significance level of the decisions.

- lags:

  lags of the Ljung-Box tests; by default 12, 24, 48, each seasonal
  period and twice each period (those below a fifth of the residuals).

## Value

An object of class `"ds_check"`: a list with the tables `coefficients`
(estimate, standard error, t value, p-value with \\m - k\\ degrees of
freedom and decision), `ljung_box` and `normality`, and the overall
`verdict`; it has a print method.

## See also

[`lb_table`](https://novrisuhermi.github.io/dsarima/reference/lb_table.md),
[`normality_test`](https://novrisuhermi.github.io/dsarima/reference/normality_test.md),
[`overfit`](https://novrisuhermi.github.io/dsarima/reference/overfit.md),
[`dsarima-autoplot`](https://novrisuhermi.github.io/dsarima/reference/dsarima-autoplot.md).

## Examples

``` r
fit <- dsarima(elec_vic, order = c(1, 1, 1),
               seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
ds_check(fit)
#> Diagnostic check of ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] for elec_vic (alpha = 0.05)
#> 
#> 1. Significance of the coefficients (t tests, 1818 degrees of freedom)
#>      term estimate std.error t.value p.value    decision
#>       ar1   0.2674   0.04209   6.354  <1e-04 significant
#>       ma1   0.3187   0.04126   7.724  <1e-04 significant
#>   sar24_1   0.1497   0.03513   4.263  <1e-04 significant
#>   sma24_1  -0.7468   0.02424 -30.805  <1e-04 significant
#>  sma168_1  -0.7197   0.01787 -40.263  <1e-04 significant
#> 
#> 2. Ljung-Box tests of the residuals (H0: no autocorrelation up to the lag)
#>  lag statistic  df p.value       decision
#>   12     56.60   7  <1e-04 autocorrelated
#>   24     78.37  19  <1e-04 autocorrelated
#>   48    129.94  43  <1e-04 autocorrelated
#>  168    310.99 163  <1e-04 autocorrelated
#>  336    493.49 331  <1e-04 autocorrelated
#> 
#> 3. Normality of the residuals (H0: normal distribution)
#>              test statistic p.value   decision                            note
#>       Jarque-Bera  311.6255  <1e-04 not normal skewness -0.055, kurtosis 5.022
#>      Shapiro-Wilk    0.9792  <1e-04 not normal                                
#>  Anderson-Darling    7.7787  <1e-04 not normal                                
#> 
#> All ARMA coefficients significant: yes | residuals white noise at all lags: no | residuals normal (Jarque-Bera): no
```
