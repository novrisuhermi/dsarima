# Get started with dsarima

dsarima fits **double seasonal ARIMA models**, the Box–Jenkins model for
series with a daily cycle inside a weekly one, such as hourly
electricity demand, call arrivals or pedestrian counts. With s_1
observations per day, s_2 per week and the differencing operators \nabla
= 1 - B and \nabla_s = 1 - B^{s}, the model is

\begin{aligned}
&\phi_p(B)\\\Phi\_{P_1}(B^{s_1})\\\Omega\_{P_2}(B^{s_2})\\
\nabla^{d}\\\nabla\_{s_1}^{D_1}\\\nabla\_{s_2}^{D_2}\\Y_t \\ &\qquad =
\theta_q(B)\\\Theta\_{Q_1}(B^{s_1})\\\Psi\_{Q_2}(B^{s_2})\\a_t ,
\end{aligned}

with one autoregressive and one moving average factor for each period:

\begin{aligned} \phi_p(B) &= 1 - \phi_1 B - \cdots - \phi_p B^{p}, &
\theta_q(B) &= 1 + \theta_1 B + \cdots + \theta_q B^{q}, \\
\Phi\_{P_1}(B^{s_1}) &= 1 - \Phi_1 B^{s_1} - \cdots, &
\Theta\_{Q_1}(B^{s_1}) &= 1 + \Theta_1 B^{s_1} + \cdots, \\
\Omega\_{P_2}(B^{s_2}) &= 1 - \Omega_1 B^{s_2} - \cdots, &
\Psi\_{Q_2}(B^{s_2}) &= 1 + \Psi_1 B^{s_2} + \cdots . \end{aligned}

The parameters are estimated by conditional least squares, with the
residual recursion and its exact Jacobian computed in C++, so a model
for twelve weeks of hourly data is fitted in milliseconds. This vignette
walks through a complete Box–Jenkins analysis; the articles on the
[package website](https://novrisuhermi.github.io/dsarima/) explain the
method and show how well
[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
finds the right model.

## Installation

``` r

install.packages("dsarima")          # release version from CRAN
# install.packages("pak")
pak::pak("novrisuhermi/dsarima")    # development version from GitHub
```

## The data

`elec_vic` holds twelve weeks of hourly electricity demand in Victoria,
Australia. Like every data set of the package it carries its seasonal
periods (24 and 168) and its time stamps, so plots have a time axis in
dates.

``` r

library(dsarima)
library(ggplot2)
seasonal_strength(elec_vic, transform = "log")
#>   period  strength D
#> 1     24 0.9675969 1
#> 2    168 0.9111854 1
autoplot(seasonal_strength(elec_vic, transform = "log"))
```

![](dsarima_files/figure-html/data-1.png)

Both cycles are strong (seasonal strength above 0.64), which suggests a
seasonal difference at both periods.

## Identification

[`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md)
summarises the working series, here the differenced logarithms, and
checks it for white noise; its plot marks the multiples of both periods.

``` r

idf <- ds_identify(log(elec_vic), d = 1, D = c(1, 1), lag.max = 400, plot = FALSE)
idf
#>                   Name of Variable = log(elec_vic)
#> 
#>      Period(s) of Differencing                        1,24,168
#>      Mean of Working Series                       -2.82577e-05
#>      Standard Deviation                             0.01762187
#>      Number of Observations                               1823
#>      Observation(s) eliminated by differencing             193
#> 
#>                Autocorrelation Check for White Noise
#> 
#>  To     Chi-        Pr >
#> Lag   Square  DF   ChiSq   ------------Autocorrelations-------------
#>   6   645.74   6  <.0001    0.505  0.173  0.021 -0.083 -0.141 -0.203
#>  12   723.98  12  <.0001   -0.151 -0.095 -0.078 -0.066 -0.008 -0.020
#>  18   783.29  18  <.0001   -0.072 -0.070 -0.051 -0.012  0.057  0.127
#>  24  1153.42  24  <.0001    0.130  0.145  0.084 -0.002 -0.133 -0.371
#>  30  1299.95  30  <.0001   -0.202 -0.137 -0.126 -0.052 -0.008  0.034
#>  36  1325.46  36  <.0001    0.028  0.031  0.062  0.066  0.045  0.041
#>  42  1385.44  42  <.0001    0.096  0.120  0.077  0.045  0.022 -0.011
#>  48  1481.70  48  <.0001   -0.067 -0.117 -0.078 -0.074 -0.115 -0.091
autoplot(idf)
```

![](dsarima_files/figure-html/identify-1.png)

The spikes at lags 1, 24 and 168 with their neighbours are the signature
of the double seasonal airline model, whose theoretical autocorrelations
have the same “satellite” lags:

``` r

r <- ds_acf_theory(period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5),
                   lag.max = 200, plot = FALSE)
round(r[c(1, 23, 24, 25, 143, 144, 145, 168, 192, 193)], 3)
#>  [1] -0.345  0.152 -0.441  0.152 -0.061  0.176 -0.061 -0.400  0.176 -0.061
```

## Estimation

``` r

fit <- dsarima(elec_vic, order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
fit
#> ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] on the log scale
#> Series: elec_vic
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
```

Written out in full, with the moving average factors and the three
differences multiplied out, the fitted model is one explicit equation.
Its coefficients carry their own signs, so it reads the same whichever
sign convention the factors are written in:

``` r

fit$equation
#> Fitted ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] written out in full (log scale):
#> 
#>   Z[t] = Z[t-1] + Z[t-24] - Z[t-25] + Z[t-168] - Z[t-169] - Z[t-192] + Z[t-193]
#>          + a[t] + 0.5336 a[t-1] - 0.6848 a[t-24] - 0.3654 a[t-25]
#>          - 0.7362 a[t-168] - 0.3928 a[t-169] + 0.5041 a[t-192]
#>          + 0.2690 a[t-193]
#>   where Z[t] = log(Y[t]), Y[t] is elec_vic and a[t] is white noise with
#>   variance 0.0001119344.
```

The classic Box–Jenkins report adds the t tests, the correlations of the
estimates, the Ljung–Box check of the residuals, the normality tests,
the estimated factors (moving average coefficients follow the
Box–Jenkins sign convention 1 - \theta_1 B) and the same explicit
equation:

``` r

summary(fit, style = "classic")
#>                 Conditional Least Squares Estimation
#> 
#>                              Standard             Approx
#>         Parameter  Estimate     Error  t Value  Pr > |t|  Lag
#>         MA1,1      -0.53362   0.01983   -26.91    <.0001    1
#>         MA2,1       0.68482   0.01751    39.10    <.0001   24
#>         MA3,1       0.73615   0.01731    42.53    <.0001  168
#> 
#>            Variance Estimate                 0.0001119344
#>            Std Error Estimate                   0.0105799
#>            AIC                                  -11408.47
#>            SBC                                  -11391.95
#>            Number of Residuals                       1823
#>            * AIC and SBC from the conditional likelihood.
#> 
#>                  Correlations of Parameter Estimates
#> 
#>                   Parameter   MA1,1   MA2,1   MA3,1
#>                   MA1,1       1.000  -0.021  -0.002
#>                   MA2,1      -0.021   1.000  -0.156
#>                   MA3,1      -0.002  -0.156   1.000
#> 
#>                  Autocorrelation Check of Residuals
#> 
#>   To    Chi-        Pr >
#>  Lag  Square  DF   ChiSq   ------------Autocorrelations-------------
#>    6   77.12   3  <.0001    0.069  0.127 -0.022 -0.048 -0.069 -0.117
#>   12  124.87   9  <.0001   -0.117 -0.088 -0.045 -0.051  0.008  0.002
#>   18  139.80  15  <.0001   -0.037 -0.020 -0.040 -0.043 -0.051  0.016
#>   24  165.53  21  <.0001    0.007 -0.002  0.055  0.008  0.054  0.089
#>   30  174.21  27  <.0001    0.026 -0.010 -0.038 -0.029 -0.039 -0.012
#>   36  185.09  33  <.0001   -0.054 -0.025  0.044  0.010  0.009  0.015
#>   42  197.49  39  <.0001    0.035  0.058 -0.018  0.031 -0.010  0.026
#>   48  227.32  45  <.0001   -0.024 -0.059  0.010 -0.044 -0.064 -0.075
#> 
#>                     Normality Tests of Residuals
#> 
#>                                               Approx
#>                 Test              Statistic  p Value
#>                 Jarque-Bera        274.3100   <.0001
#>                 Shapiro-Wilk         0.9805   <.0001
#>                 Anderson-Darling     7.2703   <.0001
#> 
#>                 Skewness    -0.0035
#>                 Kurtosis     4.9003
#> 
#>                      Model for variable elec_vic
#> 
#>                 Period(s) of Differencing    1,24,168
#>                 Transformation               log(y)
#>                 No mean term in this model.
#> 
#>                 Moving Average Factors
#>                 Factor 1:  1 + 0.53362 B**(1)
#>                 Factor 2:  1 - 0.68482 B**(24)
#>                 Factor 3:  1 - 0.73615 B**(168)
#> 
#>                   Fitted Model Written Out in Full
#> 
#> Z[t] = Z[t-1] + Z[t-24] - Z[t-25] + Z[t-168] - Z[t-169] - Z[t-192]
#>        + Z[t-193]
#>        + a[t] + 0.53362 a[t-1] - 0.68482 a[t-24] - 0.36543 a[t-25]
#>        - 0.73615 a[t-168] - 0.39282 a[t-169] + 0.50413 a[t-192]
#>        + 0.26901 a[t-193]
#> where Z[t] = log(Y[t]), Y[t] is elec_vic and a[t] is white noise with
#> variance 0.0001119344.
```

For a manuscript, `summary(fit, style = "latex")` (or
[`ds_latex()`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md))
gives the explicit equation as a numbered LaTeX equation (it needs
`\usepackage{amsmath}`) and the same results as booktabs tables:

``` r

summary(fit, style = "latex")
#> % ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] written out in full (dsarima); needs \usepackage{amsmath}
#> \begin{equation}
#>   \label{eq:dsarima}
#>   \begin{split}
#>     Z_t ={}& Z_{t-1} + Z_{t-24} - Z_{t-25} + Z_{t-168} - Z_{t-169} - Z_{t-192} + Z_{t-193} \\
#>     &{}+ a_t + 0.5336\,a_{t-1} - 0.6848\,a_{t-24} - 0.3654\,a_{t-25} \\
#>     &{}- 0.7362\,a_{t-168} - 0.3928\,a_{t-169} + 0.5041\,a_{t-192} \\
#>     &{}+ 0.2690\,a_{t-193}
#>   \end{split}
#> \end{equation}
#> where $Z_t = \log Y_t$ and $a_t$ is white noise.
#> 
#> % ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168], conditional least squares (dsarima); needs \usepackage{booktabs}
#> \begin{table}[htbp]
#>   \centering
#>   \caption{ARIMA$(0,1,1)(0,1,1)_{24}(0,1,1)_{168}$ model for \texttt{elec\_vic} (log scale): conditional least squares estimates.}
#>   \label{tab:dsarima}
#>   \begin{tabular}{lrrrrr}
#>     \toprule
#>     Parameter            & Lag & Estimate  & Std.\ error & $t$ value & $p$-value \\
#>     \midrule
#>     $\theta_{1}$         & 1   & $-0.5336$ & $0.0198$    & $-26.91$  & $<0.0001$ \\
#>     $\Theta^{(24)}_{1}$  & 24  & $0.6848$  & $0.0175$    & $39.10$   & $<0.0001$ \\
#>     $\Theta^{(168)}_{1}$ & 168 & $0.7362$  & $0.0173$    & $42.53$   & $<0.0001$ \\
#>     \bottomrule
#>   \end{tabular}
#>   \par\smallskip
#>   {\footnotesize $\hat\sigma_a^2 = 0.0001119344$, AIC $= -11408.47$, SBC $= -11391.95$, $m = 1823$ residuals; moving average factors written as $1 - \theta_1 B - \cdots$.\par}
#> \end{table}
#> 
#> % Diagnostic tests of the residuals of ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] (dsarima)
#> \begin{table}[htbp]
#>   \centering
#>   \caption{ARIMA$(0,1,1)(0,1,1)_{24}(0,1,1)_{168}$ model for \texttt{elec\_vic}: Ljung--Box tests of no autocorrelation up to each lag and normality tests of the residuals.}
#>   \label{tab:dsarima-diag}
#>   \begin{tabular}{lrrr}
#>     \toprule
#>     Test                    & Statistic  & df    & $p$-value \\
#>     \midrule
#>     \multicolumn{4}{l}{\emph{Ljung--Box}} \\
#>     \quad lag 12            & $124.87$   & $9$   & $<0.0001$ \\
#>     \quad lag 24            & $165.53$   & $21$  & $<0.0001$ \\
#>     \quad lag 48            & $227.32$   & $45$  & $<0.0001$ \\
#>     \quad lag 168           & $444.50$   & $165$ & $<0.0001$ \\
#>     \quad lag 336           & $635.42$   & $333$ & $<0.0001$ \\
#>     \multicolumn{4}{l}{\emph{Normality}} \\
#>     \quad Jarque--Bera      & $274.3100$ & $2$   & $<0.0001$ \\
#>     \quad Shapiro--Wilk     & $0.9805$   &       & $<0.0001$ \\
#>     \quad Anderson--Darling & $7.2703$   &       & $<0.0001$ \\
#>     \bottomrule
#>   \end{tabular}
#>   \par\smallskip{\footnotesize Skewness $-0.003$, kurtosis $4.900$.\par}
#> \end{table}
```

## Diagnostic checking

[`ds_check()`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md)
collects the three groups of tests with a decision for each: t tests of
the coefficients, Ljung–Box tests at the short and the seasonal lags,
and the Jarque–Bera, Shapiro–Wilk and Anderson–Darling tests of
normality.

``` r

ds_check(fit)
#> Diagnostic check of ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] for elec_vic (alpha = 0.05)
#> 
#> 1. Significance of the coefficients (t tests, 1820 degrees of freedom)
#>      term estimate std.error t.value p.value    decision
#>       ma1   0.5336   0.01983   26.91  <1e-04 significant
#>   sma24_1  -0.6848   0.01751  -39.10  <1e-04 significant
#>  sma168_1  -0.7362   0.01731  -42.53  <1e-04 significant
#> 
#> 2. Ljung-Box tests of the residuals (H0: no autocorrelation up to the lag)
#>  lag statistic  df p.value       decision
#>   12     124.9   9  <1e-04 autocorrelated
#>   24     165.5  21  <1e-04 autocorrelated
#>   48     227.3  45  <1e-04 autocorrelated
#>  168     444.5 165  <1e-04 autocorrelated
#>  336     635.4 333  <1e-04 autocorrelated
#> 
#> 3. Normality of the residuals (H0: normal distribution)
#>              test statistic p.value   decision                            note
#>       Jarque-Bera  274.3100  <1e-04 not normal skewness -0.003, kurtosis 4.900
#>      Shapiro-Wilk    0.9805  <1e-04 not normal                                
#>  Anderson-Darling    7.2703  <1e-04 not normal                                
#> 
#> All ARMA coefficients significant: yes | residuals white noise at all lags: no | residuals normal (Jarque-Bera): no
```

The residuals are still autocorrelated.
[`overfit()`](https://novrisuhermi.github.io/dsarima/reference/overfit.md)
adds one term to each of the six factors in turn:

``` r

overfit(fit)[, c("added", "estimate", "t.value", "p.value", "dSBC")]
#>                added     estimate    t.value      p.value       dSBC
#> 1            AR: ar1  0.279671998  6.8126093 1.298409e-11 -30.053616
#> 2            MA: ma2  0.132685514  5.6808396 1.557501e-08 -24.213981
#> 3   SAR(24): sar24_1  0.164660568  4.7834966 1.861559e-06 -19.663113
#> 4   SMA(24): sma24_2 -0.124112069 -5.2557446 1.647748e-07 -22.056272
#> 5 SAR(168): sar168_1 -0.006634748 -0.1953878 8.451112e-01   7.470040
#> 6 SMA(168): sma168_2  0.004713636  0.1885564 8.504616e-01   7.471373
```

The extra non-seasonal and daily terms are significant and lower SBC,
the weekly ones are not, so the model can be extended.

## Automatic modelling

[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
(also available as
[`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md))
chooses the differences and searches all 3 \times 3 \times 2^4 = 144
combinations of the orders in a few seconds:

``` r

system.time(fit2 <- auto.dsarima(elec_vic, transform = "log"))
#>    user  system elapsed 
#>  21.498   0.007   6.079
fit2
#> ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] on the log scale
#> Series: elec_vic
#> Method: conditional least squares (pre-sample values set to zero)
#> 
#> Coefficients:
#>          ar1     ma1  sar24_1  sma24_1  sma168_1
#>       0.2674  0.3187   0.1497  -0.7468   -0.7197
#> s.e.  0.0421  0.0413   0.0351   0.0242    0.0179
#> 
#> sigma^2 = 0.00010848,  conditional log likelihood = 5736.83
#> AIC = -11461.66   AICc = -11461.62   BIC = -11428.61
#> 1823 residuals; 193 observations used for differencing and conditioning
head(fit2$selection[, c("model", "k", "SBC", "n.insig", "LB.p")])
#>                                 model k       SBC n.insig         LB.p
#> 1 ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] 5 -11436.12       0 2.540457e-11
#> 2 ARIMA(2,1,0)(1,1,1)[24](0,1,1)[168] 5 -11433.14       0 2.556622e-12
#> 3 ARIMA(0,1,2)(1,1,1)[24](0,1,1)[168] 5 -11430.40       0 1.902922e-13
#> 4 ARIMA(2,1,1)(1,1,1)[24](0,1,1)[168] 6 -11429.56       2 9.492318e-11
#> 5 ARIMA(1,1,2)(1,1,1)[24](0,1,1)[168] 6 -11428.79       2 2.588374e-11
#> 6 ARIMA(1,1,1)(1,1,1)[24](1,1,1)[168] 6 -11428.64       1 1.835221e-11
```

In a simulation study with six known models,
[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
recovered the exact model in 117 of 120 series; see the article
*Automatic modelling* on the website.

``` r

ds_check(fit2)$verdict
#> all_significant     white_noise          normal 
#>            TRUE           FALSE           FALSE
tidy(fit2)
#> # A tibble: 5 × 5
#>   term     estimate std.error statistic   p.value
#>   <chr>       <dbl>     <dbl>     <dbl>     <dbl>
#> 1 ar1         0.267    0.0421      6.35 2.65e- 10
#> 2 ma1         0.319    0.0413      7.72 1.85e- 14
#> 3 sar24_1     0.150    0.0351      4.26 2.12e-  5
#> 4 sma24_1    -0.747    0.0242    -30.8  4.92e-168
#> 5 sma168_1   -0.720    0.0179    -40.3  5.94e-254
autoplot(fit2)
```

![](dsarima_files/figure-html/check2-1.png)

## Forecasting

Forecasts follow from the difference equation, and their standard errors
from the \psi-weights of the full model, \mathrm{SE}\_h =
\hat\sigma_a\big(\sum\_{j\<h}\psi_j^2\big)^{1/2}; on the log scale the
forecasts and the interval limits are transformed back.

``` r

fc <- forecast(fit2, h = 48)
autoplot(fc, n.history = 336)
```

![](dsarima_files/figure-html/forecast-1.png)

``` r

tidy(fc)
#> # A tibble: 48 × 8
#>    time                 step .mean    .se .lower_80 .upper_80 .lower_95
#>    <dttm>              <int> <dbl>  <dbl>     <dbl>     <dbl>     <dbl>
#>  1 2014-09-08 00:00:00     1 4112. 0.0104     4058.     4167.     4029.
#>  2 2014-09-08 01:00:00     2 3801. 0.0195     3707.     3897.     3658.
#>  3 2014-09-08 02:00:00     3 3532. 0.0267     3413.     3655.     3352.
#>  4 2014-09-08 03:00:00     4 3413. 0.0325     3274.     3558.     3202.
#>  5 2014-09-08 04:00:00     5 3467. 0.0375     3305.     3638.     3222.
#>  6 2014-09-08 05:00:00     6 3759. 0.0419     3562.     3966.     3462.
#>  7 2014-09-08 06:00:00     7 4524. 0.0459     4266.     4798.     4135.
#>  8 2014-09-08 07:00:00     8 5147. 0.0496     4830.     5485.     4670.
#>  9 2014-09-08 08:00:00     9 5355. 0.0530     5003.     5732.     4826.
#> 10 2014-09-08 09:00:00    10 5233. 0.0562     4869.     5624.     4686.
#> # ℹ 38 more rows
#> # ℹ 1 more variable: .upper_95 <dbl>
```

All plots are ggplot2 objects and all tables are tibbles, so they can be
modified, combined and exported with the usual tools:

``` r

autoplot(fc, n.history = 168) +
  labs(title = "Electricity demand in Victoria, next two days") +
  theme_dsarima(base_size = 12)
```

![](dsarima_files/figure-html/ggplot-1.png)

## Further features

- Regression with seasonal ARIMA errors through `xreg`; the regressors
  are differenced like the series.
- Subset models through `ar.lags` and `ma.lags`.
- Any number of seasonal periods in `period`.
- Simulation with
  [`dsarima_sim()`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md)
  and [`simulate()`](https://rdrr.io/r/stats/simulate.html).
- `conditioning = "css"` follows the convention of
  `arima(method = "CSS")`; the default `"zero"` sets the pre-sample
  values to zero so that every differenced observation has a residual.
