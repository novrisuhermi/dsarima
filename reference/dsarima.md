# Fit a double (or multiple) seasonal ARIMA model by conditional least squares

Fits the multiplicative seasonal ARIMA model
\$\$\phi(B)\\\Phi(B^{s_1})\\\Omega(B^{s_2})\\\nabla^{d}\nabla\_{s_1}^{D_1}\nabla\_{s_2}^{D_2}(y_t -
x_t'\beta) = \theta(B)\\\Theta(B^{s_1})\\\Psi(B^{s_2})\\a_t\$\$ with
\\\nabla = 1 - B\\ and \\\nabla_s = 1 - B^s\\, for example with \\s_1 =
24\\ and \\s_2 = 168\\ for hourly data with a daily and a weekly cycle
(Taylor, 2003). Any number of seasonal periods is allowed; each adds an
autoregressive factor, a moving average factor and a seasonal
difference. The parameters are estimated by conditional least squares
(CLS): the residuals are computed recursively from the differenced
series with pre-sample values set to zero, and their sum of squares is
minimised by the Levenberg-Marquardt algorithm using the exact Jacobian
of the recursion, which is evaluated in compiled code. Only the non-zero
lags of the expanded polynomials enter the recursion, so long seasonal
periods do not slow it down.

## Usage

``` r
dsarima(y, order = c(0L, 0L, 0L), seasonal = list(), period = NULL,
  xreg = NULL, include.mean = NULL, transform = c("none", "log", "sqrt"),
  ar.lags = NULL, ma.lags = NULL, conditioning = c("zero", "css"),
  n.cond = NULL, init = NULL, control = list())
```

## Arguments

- y:

  a numeric vector or time series without missing values.

- order:

  the non-seasonal part `c(p, d, q)`.

- seasonal:

  a list with one `c(P, D, Q)` for each seasonal period, for example
  `list(c(0, 1, 1), c(0, 1, 1))`. A single `c(P, D, Q)` is accepted when
  there is one seasonal period.

- period:

  the seasonal periods, for example `c(24, 168)`. If `NULL`, the
  attribute `"periods"` of `y` is used (all data sets in this package
  have one), or else `frequency(y)`.

- xreg:

  optional matrix (or vector) of regressors with one row per
  observation: the model is then a regression with seasonal ARIMA
  errors. The regressors are differenced like the series.

- include.mean:

  should a mean of the working (differenced) series be estimated?
  Defaults to `TRUE` without differencing and `FALSE` otherwise.

- transform:

  variance-stabilising transformation applied before fitting: `"none"`,
  `"log"` or `"sqrt"`. Forecasts are transformed back.

- ar.lags, ma.lags:

  optional vectors of non-seasonal lags for subset models, for example
  `ar.lags = c(1, 2, 24)`; they override `order[1]` and `order[3]`.

- conditioning:

  `"zero"` or `"css"`, see Details.

- n.cond:

  optional minimum number of differenced observations used only for
  conditioning, as in [`arima`](https://rdrr.io/r/stats/arima.html).

- init:

  optional starting values for all parameters, in the order of the
  coefficients (ARMA coefficients, then the mean, then the regressors).

- control:

  list with `maxit` (default 200) and `tol` (relative change of the sum
  of squares, default `1e-12`).

## Value

An object of class `"dsarima"`, a list with components

- coef:

  estimated coefficients (R sign convention, MA polynomials written
  \\1 + \theta_1 B + \dots\\).

- sigma2:

  residual variance estimate \\SSE/(m - k)\\.

- var.coef:

  estimated covariance matrix of the coefficients.

- loglik:

  conditional Gaussian log-likelihood.

- aic, aicc, bic:

  information criteria counting the variance as a parameter, as R does.

- criteria:

  list with `aic` \\= m\[\ln(2\pi SSE/m)+1\] + 2k\\ and `sbc` \\=
  m\[\ln(2\pi SSE/m)+1\] + k\ln m\\, which count the \\k\\ model
  coefficients only.

- residuals, fitted:

  residuals and one-step fitted values on the transformed scale, `NA`
  for the observations lost to differencing and conditioning.

- n.used:

  number of residuals \\m\\ in the sum of squares.

- converged, iterations, time:

  optimiser information.

- label:

  a short description such as `"ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168]"`.

- equation:

  the fitted model written out in full, with all factors and differences
  multiplied out, as \\Z_t = c + \sum_j \pi_j Z\_{t-j} + a_t + \sum_k
  \vartheta_k a\_{t-k}\\; see
  [`ds_equation`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md).

and further components used by the methods.

## Details

With `conditioning = "zero"` (the default) the residuals start at the
first differenced observation and the pre-sample values of the working
series and of the shocks are set to zero, so that every differenced
observation contributes a residual. With `conditioning = "css"` the
first \\p + \sum P_k s_k\\ differenced observations are used only as
conditioning values, which is the convention of
[`arima`](https://rdrr.io/r/stats/arima.html)`(method = "CSS")`. Both
conventions give the same estimates for pure moving average models.
Standard errors are computed from the Jacobian as \\s^2 (J'J)^{-1}\\
with \\s^2 = SSE/(m - k)\\.

## References

Box, G. E. P., Jenkins, G. M., Reinsel, G. C. and Ljung, G. M. (2015).
*Time Series Analysis: Forecasting and Control*, 5th ed. Wiley.

Taylor, J. W. (2003). Short-term electricity demand forecasting using
double seasonal exponential smoothing. *Journal of the Operational
Research Society*, 54(8), 799-805.
[doi:10.1057/palgrave.jors.2601589](https://doi.org/10.1057/palgrave.jors.2601589)

## See also

[`summary.dsarima`](https://novrisuhermi.github.io/dsarima/reference/summary.dsarima.md)
for the classic report,
[`auto_dsarima`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md),
[`forecast.dsarima`](https://novrisuhermi.github.io/dsarima/reference/forecast.dsarima.md).

## Examples

``` r
# Double seasonal airline model for hourly electricity demand
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
fit
#> ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168]
#> Series: log(elec_vic)
#> Method: conditional least squares (pre-sample values set to zero)
#> 
#> Coefficients:
#>          ma1  sma24_1  sma168_1
#>       0.5336  -0.6848   -0.7362
#> s.e.  0.0198   0.0175    0.0173
#> 
#> sigma^2 = 0.00011193,  conditional log likelihood = 5707.24
#> AIC = -11406.47   AICc = -11406.45   BIC = -11384.44
#> 1823 residuals; 193 observations used for differencing and conditioning
summary(fit, style = "classic")
#>                Conditional Least Squares Estimation
#> 
#>                             Standard             Approx
#>        Parameter  Estimate     Error  t Value  Pr > |t|  Lag
#>        MA1,1      -0.53362   0.01983   -26.91    <.0001    1
#>        MA2,1       0.68482   0.01751    39.10    <.0001   24
#>        MA3,1       0.73615   0.01731    42.53    <.0001  168
#> 
#>           Variance Estimate                 0.0001119344
#>           Std Error Estimate                   0.0105799
#>           AIC                                  -11408.47
#>           SBC                                  -11391.95
#>           Number of Residuals                       1823
#>           * AIC and SBC from the conditional likelihood.
#> 
#>                 Correlations of Parameter Estimates
#> 
#>                  Parameter   MA1,1   MA2,1   MA3,1
#>                  MA1,1       1.000  -0.021  -0.002
#>                  MA2,1      -0.021   1.000  -0.156
#>                  MA3,1      -0.002  -0.156   1.000
#> 
#>                 Autocorrelation Check of Residuals
#> 
#>  To    Chi-        Pr >
#> Lag  Square  DF   ChiSq   ------------Autocorrelations-------------
#>   6   77.12   3  <.0001    0.069  0.127 -0.022 -0.048 -0.069 -0.117
#>  12  124.87   9  <.0001   -0.117 -0.088 -0.045 -0.051  0.008  0.002
#>  18  139.80  15  <.0001   -0.037 -0.020 -0.040 -0.043 -0.051  0.016
#>  24  165.53  21  <.0001    0.007 -0.002  0.055  0.008  0.054  0.089
#>  30  174.21  27  <.0001    0.026 -0.010 -0.038 -0.029 -0.039 -0.012
#>  36  185.09  33  <.0001   -0.054 -0.025  0.044  0.010  0.009  0.015
#>  42  197.49  39  <.0001    0.035  0.058 -0.018  0.031 -0.010  0.026
#>  48  227.32  45  <.0001   -0.024 -0.059  0.010 -0.044 -0.064 -0.075
#> 
#>                    Normality Tests of Residuals
#> 
#>                                              Approx
#>                Test              Statistic  p Value
#>                Jarque-Bera        274.3100   <.0001
#>                Shapiro-Wilk         0.9805   <.0001
#>                Anderson-Darling     7.2703   <.0001
#> 
#>                Skewness    -0.0035
#>                Kurtosis     4.9003
#> 
#>                  Model for variable log(elec_vic)
#> 
#>                Period(s) of Differencing    1,24,168
#>                No mean term in this model.
#> 
#>                Moving Average Factors
#>                Factor 1:  1 + 0.53362 B**(1)
#>                Factor 2:  1 - 0.68482 B**(24)
#>                Factor 3:  1 - 0.73615 B**(168)
#> 
#>                  Fitted Model Written Out in Full
#> 
#> Y[t] = Y[t-1] + Y[t-24] - Y[t-25] + Y[t-168] - Y[t-169] - Y[t-192]
#>        + Y[t-193]
#>        + a[t] + 0.53362 a[t-1] - 0.68482 a[t-24] - 0.36543 a[t-25]
#>        - 0.73615 a[t-168] - 0.39282 a[t-169] + 0.50413 a[t-192]
#>        + 0.26901 a[t-193]
#> where Y[t] is log(elec_vic) and a[t] is white noise with variance
#> 0.0001119344.
#> 
```
