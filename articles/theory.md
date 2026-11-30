# The double seasonal ARIMA model

``` r

library(dsarima)
library(ggplot2)
```

## The model

A series observed s_1 times per day and s_2 = r s_1 times per week (r =
7, or r = 5 when only weekdays are recorded) has two nested seasonal
periods. Write \nabla = 1 - B and \nabla_s = 1 - B^{s}. The double
seasonal ARIMA model of Taylor (2003), with optional regressors x_t, is

\begin{aligned}
&\phi_p(B)\\\Phi\_{P_1}(B^{s_1})\\\Omega\_{P_2}(B^{s_2})\\
\nabla^{d}\\\nabla\_{s_1}^{D_1}\\\nabla\_{s_2}^{D_2}\\\bigl(Y_t -
x_t^{\top}\beta\bigr) \\ &\qquad =
\theta_q(B)\\\Theta\_{Q_1}(B^{s_1})\\\Psi\_{Q_2}(B^{s_2})\\a_t , \qquad
a_t \sim \mathrm{WN}(0, \sigma_a^2), \end{aligned}

with the autoregressive factors

\begin{aligned} \phi_p(B) &= 1 - \phi_1 B - \cdots - \phi_p B^{p}, \\
\Phi\_{P_1}(B^{s_1}) &= 1 - \Phi_1 B^{s_1} - \cdots - \Phi\_{P_1} B^{P_1
s_1}, \\ \Omega\_{P_2}(B^{s_2}) &= 1 - \Omega_1 B^{s_2} - \cdots -
\Omega\_{P_2} B^{P_2 s_2}, \end{aligned}

and the moving average factors (with the sign convention of R)

\begin{aligned} \theta_q(B) &= 1 + \theta_1 B + \cdots + \theta_q B^{q},
\\ \Theta\_{Q_1}(B^{s_1}) &= 1 + \Theta_1 B^{s_1} + \cdots +
\Theta\_{Q_1} B^{Q_1 s_1}, \\ \Psi\_{Q_2}(B^{s_2}) &= 1 + \Psi_1
B^{s_2} + \cdots + \Psi\_{Q_2} B^{Q_2 s_2}. \end{aligned}

dsarima accepts any number of seasonal periods; each one adds an
autoregressive and a moving average factor and a seasonal difference.

## Satellite lags

Multiplying the factors creates terms at sums of the seasonal lags. For
the double seasonal airline model

\begin{aligned} \nabla\\\nabla\_{24}\\\nabla\_{168}\\Y_t &= (1 + \theta
B)(1 + \Theta B^{24})(1 + \Psi B^{168})\\a_t \\ &= \bigl(1 + \theta B +
\Theta B^{24} + \theta\Theta B^{25} \\ &\qquad + \Psi B^{168} +
\theta\Psi B^{169} + \Theta\Psi B^{192} + \theta\Theta\Psi
B^{193}\bigr)\\a_t , \end{aligned}

so three parameters produce moving average terms at seven lags, and the
autocorrelation function of the differenced series is non-zero at these
lags and at their differences:

``` r

ds_acf_theory(period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5), lag.max = 200)
```

![](theory_files/figure-html/satellites-1.png)

## Identification

The weekly difference contains the daily one,

\nabla\_{s_2} = 1 - B^{s_2} = \bigl(1 - B^{s_1}\bigr)\bigl(1 + B^{s_1} +
B^{2 s_1} + \cdots + B^{(r-1) s_1}\bigr),

so it already removes a fixed daily pattern; a daily difference on top
of it is needed only if the daily profile itself drifts.
[`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md)
measures each cycle from a multiple seasonal decomposition Y_t = T_t +
\sum_k S\_{k,t} + R_t by

F_k = \max\left\\0,\\ 1 -
\frac{\mathrm{Var}(R_t)}{\mathrm{Var}(S\_{k,t} + R_t)}\right\\,

and a seasonal difference is suggested when F_k \> 0.64. The orders are
read from the sample ACF and PACF of the differenced series at the key
lags 1, s_1, s_2 and their satellites
([`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md),
[`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md)),
and the candidates are compared with
[`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md);
[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
automates these steps.

## Conditional least squares

Let W_t be the differenced series minus its mean and regression part,
and write the expanded polynomials as

\phi(B)\\\Phi(B^{s_1})\\\Omega(B^{s_2}) = 1 - \sum\_{j} a_j B^{l_j},
\qquad \theta(B)\\\Theta(B^{s_1})\\\Psi(B^{s_2}) = 1 + \sum\_{j} m_j
B^{l'\_j} .

The residuals and the sum of squares are

\begin{aligned} e_t &= W_t - \sum_j a_j W\_{t - l_j} - \sum_j m_j
e\_{t - l'\_j}, \\ \mathrm{SSE}(\beta) &= \sum\_{t} e_t^{2} .
\end{aligned}

With `conditioning = "zero"` (the default) the recursion starts at the
first differenced observation with pre-sample values set to zero; with
`conditioning = "css"` the first p + \sum_k P_k s_k differenced
observations serve only as starting values, as in
`arima(method = "CSS")`.

Differentiating the recursion gives the exact Jacobian in the same pass:

\begin{aligned} \frac{\partial e_t}{\partial \beta_i} &= - \sum_j
\frac{\partial a_j}{\partial \beta_i}\\ W\_{t - l_j} - \sum_j
\frac{\partial m_j}{\partial \beta_i}\\ e\_{t - l'\_j} \\ &\quad -
\sum_j m_j\\ \frac{\partial e\_{t - l'\_j}}{\partial \beta_i} .
\end{aligned}

The Levenberg–Marquardt algorithm uses it, and only the non-zero lags
enter the loops, so the cost grows with the number of observations times
the number of non-zero coefficients, not with s_2. With m residuals and
k coefficients,

\widehat{\mathrm{Var}}(\hat\beta) = s^{2}\\(J^{\top} J)^{-1}, \qquad
s^{2} = \frac{\mathrm{SSE}}{m - k},

and every coefficient is tested with t = \hat\beta_i /
\mathrm{SE}(\hat\beta_i) on m - k degrees of freedom.

Exact maximum likelihood through the Kalman filter would need a state
vector of dimension

r = \max\bigl(p + P_1 s_1 + P_2 s_2,\\ q + Q_1 s_1 + Q_2 s_2 + 1\bigr),

about 194 for hourly data, which is why
[`stats::arima()`](https://rdrr.io/r/stats/arima.html) runs out of
memory for such models.

## Diagnostic checking

[`ds_check()`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md)
reports three groups of tests.

- **Significance of the coefficients:** the t tests above.

- **Ljung–Box tests** at several lags K, including the seasonal lags:

  Q(K) = m(m + 2) \sum\_{j=1}^{K} \frac{\hat\rho_j^{2}}{m - j} \\\sim\\
  \chi^{2}\_{K - n\_{\mathrm{ARMA}}} ,

  where n\_{\mathrm{ARMA}} is the number of AR and MA coefficients.

- **Normality tests:** Jarque–Bera,

  \mathrm{JB} = m\left(\frac{S^{2}}{6} + \frac{(K - 3)^{2}}{24}\right)
  \\\sim\\ \chi^{2}\_{2},

  with skewness S and kurtosis K of the residuals, and the Shapiro–Wilk
  and Anderson–Darling tests.

## Information criteria

With the conditional log-likelihood

\ell =
-\frac{m}{2}\left\\\ln\\\left(\frac{2\pi\\\mathrm{SSE}}{m}\right) +
1\right\\,

the classic report and
[`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md)
use

\mathrm{AIC} = -2\ell + 2k, \qquad \mathrm{SBC} = -2\ell + k \ln m ,

while [`AIC()`](https://rdrr.io/r/stats/AIC.html),
[`BIC()`](https://rdrr.io/r/stats/AIC.html) and
[`glance()`](https://generics.r-lib.org/reference/glance.html) also
report the versions that count the variance as a parameter. Models are
compared with the same differencing and conditioning.

## Forecasting

Point forecasts follow from the difference equation with future shocks
set to zero. With

\begin{aligned} \pi(B) &= \phi(B)\\\Phi(B^{s_1})\\\Omega(B^{s_2})\\
\nabla^{d}\\\nabla\_{s_1}^{D_1}\\\nabla\_{s_2}^{D_2}, \\ \psi(B) &=
\frac{\theta(B)\\\Theta(B^{s_1})\\\Psi(B^{s_2})}{\pi(B)} = \sum\_{j \ge
0} \psi_j B^{j}, \end{aligned}

the standard error of the h-step forecast is

\mathrm{SE}\_h = \hat\sigma_a \left(\sum\_{j=0}^{h-1}
\psi_j^{2}\right)^{1/2} .

## References

- Box, G. E. P., Jenkins, G. M., Reinsel, G. C. and Ljung, G. M. (2015).
  *Time Series Analysis: Forecasting and Control*, 5th ed. Wiley.
- Jarque, C. M. and Bera, A. K. (1987). A test for normality of
  observations and regression residuals. *International Statistical
  Review*, 55(2), 163–172.
- Taylor, J. W. (2003). Short-term electricity demand forecasting using
  double seasonal exponential smoothing. *Journal of the Operational
  Research Society*, 54(8), 799–805.
- Bandara, K., Hyndman, R. J. and Bergmeir, C. (2025). MSTL: a
  seasonal-trend decomposition algorithm for time series with multiple
  seasonal patterns. *International Journal of Operational Research*,
  52(1), 79–98.
