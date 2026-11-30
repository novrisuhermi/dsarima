# The double seasonal ARIMA model

``` r

library(dsarima)
library(ggplot2)
```

## The model

A series observed s_1 times per day and s_2 = r s_1 times per week (r =
7, or 5 when only weekdays are recorded) has two nested seasonal
periods. The double seasonal ARIMA model of Taylor (2003) multiplies one
seasonal factor for each period:

\phi_p(B)\\\Phi\_{P_1}(B^{s_1})\\\Omega\_{P_2}(B^{s_2})\\(1-B)^{d}(1-B^{s_1})^{D_1}(1-B^{s_2})^{D_2}\\(Y_t -
x_t'\beta) =
\theta_q(B)\\\Theta\_{Q_1}(B^{s_1})\\\Psi\_{Q_2}(B^{s_2})\\a_t ,

with \phi_p(B) = 1 - \phi_1 B - \dots - \phi_p B^p, \Phi\_{P_1}(B^{s_1})
= 1 - \Phi_1 B^{s_1} - \dots and \Omega\_{P_2}(B^{s_2}) = 1 - \Omega_1
B^{s_2} - \dots on the autoregressive side, \theta_q(B) = 1 + \theta_1
B + \dots, \Theta\_{Q_1}(B^{s_1}) = 1 + \Theta_1 B^{s_1} + \dots and
\Psi\_{Q_2}(B^{s_2}) = 1 + \Psi_1 B^{s_2} + \dots on the moving average
side (the sign convention of R), and optional regressors x_t. dsarima
accepts any number of seasonal periods.

## Satellite lags

Multiplying the factors creates terms at sums of the seasonal lags. The
double seasonal airline model

(1-B)(1-B^{24})(1-B^{168})\\Y_t = (1+\theta B)(1+\Theta B^{24})(1+\Psi
B^{168})\\a_t

has moving average terms at lags 1, 24, 25, 168, 169, 192 and 193 with
coefficients \theta, \Theta, \theta\Theta, \Psi, \theta\Psi, \Theta\Psi
and \theta\Theta\Psi, and the autocorrelation function of the
differenced series is non-zero at these lags and at their differences:

``` r

ds_acf_theory(period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5), lag.max = 200)
```

![](theory_files/figure-html/satellites-1.png)

## Identification

- **Seasonal differences.** The weekly difference contains the daily
  one, 1 - B^{s_2} = (1 - B^{s_1})(1 + B^{s_1} + \dots + B^{(r-1)s_1}),
  so it already removes a fixed daily pattern; a daily difference on top
  of it is needed only if the daily profile drifts.
  [`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md)
  measures each cycle by F_s = \max\\0, 1 -
  \mathrm{Var}(R_t)/\mathrm{Var}(S\_{s,t} + R_t)\\ from a multiple
  seasonal decomposition and suggests a difference when F_s \> 0.64.
- **Orders.** The sample ACF and PACF of the differenced series are read
  at the key lags 1, s_1, s_2 and their satellites
  ([`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md),
  [`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md)),
  and the candidates are compared with
  [`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md).

## Conditional least squares

Let W_t be the differenced series minus its mean and regression part,
and write the expanded polynomials as 1 - \sum_j a_j B^{l_j} and 1 +
\sum_j m_j B^{l_j'}. The residuals solve the recursion

e_t = W_t - \sum_j a_j W\_{t-l_j} - \sum_j m_j e\_{t-l_j'} ,

and the estimates minimise \mathrm{SSE}(\beta) = \sum_t e_t^2. With
`conditioning = "zero"` (the default) the recursion starts at the first
differenced observation with pre-sample values set to zero; with
`conditioning = "css"` the first p + \sum_k P_k s_k differenced
observations serve only as starting values, as in
`arima(method = "CSS")`.

Differentiating the recursion gives the exact Jacobian in the same pass,

\frac{\partial e_t}{\partial \beta_i} = -\sum_j \frac{\partial
a_j}{\partial \beta_i} W\_{t-l_j} - \sum_j \frac{\partial m_j}{\partial
\beta_i} e\_{t-l_j'} - \sum_j m_j \frac{\partial e\_{t-l_j'}}{\partial
\beta_i} ,

which the Levenberg–Marquardt algorithm uses. Only the non-zero lags
enter the loops, so the cost grows with the number of observations times
the number of non-zero coefficients, not with s_2. Standard errors are
s^2 (J'J)^{-1} with s^2 = \mathrm{SSE}/(m - k), and t statistics have
m - k degrees of freedom, where m is the number of residuals and k the
number of coefficients.

Exact maximum likelihood through the Kalman filter needs a state vector
of dimension \max(p + P_1 s_1 + P_2 s_2,\\ q + Q_1 s_1 + Q_2 s_2 + 1),
about 194 for hourly data, which is why
[`stats::arima()`](https://rdrr.io/r/stats/arima.html) runs out of
memory for such models.

## Information criteria

With the conditional log-likelihood \ell =
-\tfrac{m}{2}\[\ln(2\pi\\\mathrm{SSE}/m) + 1\], the classic report and
[`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md)
use \mathrm{AIC} = -2\ell + 2k and \mathrm{SBC} = -2\ell + k\ln m;
[`AIC()`](https://rdrr.io/r/stats/AIC.html),
[`BIC()`](https://rdrr.io/r/stats/AIC.html) and
[`glance()`](https://generics.r-lib.org/reference/glance.html) also
report the versions that count the variance as a parameter. Models
should be compared with the same differencing and conditioning.

## Forecasting

Point forecasts follow from the difference equation with future shocks
set to zero. With \pi(B) =
\phi(B)\Phi(B^{s_1})\Omega(B^{s_2})(1-B)^d(1-B^{s_1})^{D_1}(1-B^{s_2})^{D_2}
and \psi(B) = \theta(B)\Theta(B^{s_1})\Psi(B^{s_2})/\pi(B), the standard
error of the h-step forecast is \hat\sigma_a\sqrt{\sum\_{j\<h}\psi_j^2}.

## References

- Box, G. E. P., Jenkins, G. M., Reinsel, G. C. and Ljung, G. M. (2015).
  *Time Series Analysis: Forecasting and Control*, 5th ed. Wiley.
- Taylor, J. W. (2003). Short-term electricity demand forecasting using
  double seasonal exponential smoothing. *Journal of the Operational
  Research Society*, 54(8), 799–805.
- Bandara, K., Hyndman, R. J. and Bergmeir, C. (2025). MSTL: a
  seasonal-trend decomposition algorithm for time series with multiple
  seasonal patterns. *International Journal of Operational Research*,
  52(1), 79–98.
