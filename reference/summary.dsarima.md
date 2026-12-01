# Summarise a fitted double seasonal ARIMA model

Coefficient tests, fit statistics and residual autocorrelation checks,
printed either in the usual R layout or as a classic Box-Jenkins report
(conditional least squares estimation table, variance estimate, AIC,
SBC, correlations of the estimates, autocorrelation check of the
residuals and the estimated factors).

## Usage

``` r
# S3 method for class 'dsarima'
summary(object, style = c("R", "classic", "latex"),
  lags = seq(6, 48, by = 6), ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- style:

  `"R"`, `"classic"` or `"latex"` (LaTeX tables for a manuscript, see
  [`ds_latex`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)).

- lags:

  lags of the Ljung-Box residual check.

- ...:

  further arguments to
  [`ds_latex`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)
  for `style = "latex"`.

## Value

An object of class `"summary.dsarima"`: a list with the coefficient
table `coefficients` (estimate, standard error, t value and p-value with
\\m - k\\ degrees of freedom), the parameter table of the classic report
`classic_table`, the residual check `lb`, the normality tests
`normality` (see
[`normality_test`](https://novrisuhermi.github.io/dsarima/reference/normality_test.md)),
the explicit equation `equation` (see
[`ds_equation`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md)),
the fit statistics and the fitted object.

## Details

Both layouts also show the fitted model written out in full, with all
factors and differences multiplied out (see
[`ds_equation`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md)).
Its coefficients carry their own signs, so it reads the same whatever
sign convention the factors use.

In the classic report, moving average coefficients follow the
Box-Jenkins sign convention \\1 - \theta_1 B - \dots\\, so they have the
opposite sign of `coef(object)`. Parameters are named `MU` for the mean,
`MAf,j` and `ARf,j` for the `j`-th coefficient of the `f`-th moving
average or autoregressive factor, and `NUMi` for regressors.

## Examples

``` r
fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
summary(fit)
#> Model: ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168]
#> Series: log(elec_vic)
#> Estimation: conditional least squares (pre-sample values set to zero), 11 Levenberg-Marquardt iterations, 0.005 s
#> 
#>          Estimate Std. Error t value Pr(>|t|)    
#> ma1       0.53362    0.01983   26.91   <2e-16 ***
#> sma24_1  -0.68482    0.01751  -39.10   <2e-16 ***
#> sma168_1 -0.73615    0.01731  -42.53   <2e-16 ***
#> ---
#> Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1
#> 
#> Fitted model written out in full:
#>   Y[t] = Y[t-1] + Y[t-24] - Y[t-25] + Y[t-168] - Y[t-169] - Y[t-192] + Y[t-193]
#>          + a[t] + 0.5336 a[t-1] - 0.6848 a[t-24] - 0.3654 a[t-25]
#>          - 0.7362 a[t-168] - 0.3928 a[t-169] + 0.5041 a[t-192]
#>          + 0.2690 a[t-193]
#>   where Y[t] is log(elec_vic) and a[t] is white noise with variance
#>   0.0001119344.
#> 
#> Residual variance: 0.00011193 (standard error 0.01058) on 1820 degrees of freedom
#> Conditional log likelihood: 5707.24   AIC: -11406.47   AICc: -11406.45   BIC: -11384.44
#> Counting the coefficients only:  AIC: -11408.47   SBC: -11391.95   (1823 residuals)
#> 
#> Ljung-Box test of the residuals:
#>  lag statistic df p.value
#>    6     77.12  3  <1e-04
#>   12    124.87  9  <1e-04
#>   18    139.80 15  <1e-04
#>   24    165.53 21  <1e-04
#>   30    174.21 27  <1e-04
#>   36    185.09 33  <1e-04
#>   42    197.49 39  <1e-04
#>   48    227.32 45  <1e-04
#> 
#> Normality tests of the residuals:
#>              test statistic p.value                            note
#>       Jarque-Bera  274.3100  <1e-04 skewness -0.003, kurtosis 4.900
#>      Shapiro-Wilk    0.9805  <1e-04                                
#>  Anderson-Darling    7.2703  <1e-04                                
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
summary(fit, style = "latex")
#> % ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] written out in full (dsarima); needs \usepackage{amsmath}
#> \begin{equation}
#>   \label{eq:dsarima}
#>   \begin{split}
#>     Y_t ={}& Y_{t-1} + Y_{t-24} - Y_{t-25} + Y_{t-168} - Y_{t-169} - Y_{t-192} + Y_{t-193} \\
#>     &{}+ a_t + 0.5336\,a_{t-1} - 0.6848\,a_{t-24} - 0.3654\,a_{t-25} \\
#>     &{}- 0.7362\,a_{t-168} - 0.3928\,a_{t-169} + 0.5041\,a_{t-192} \\
#>     &{}+ 0.2690\,a_{t-193}
#>   \end{split}
#> \end{equation}
#> where $a_t$ is white noise.
#> 
#> % ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168], conditional least squares (dsarima); needs \usepackage{booktabs}
#> \begin{table}[htbp]
#>   \centering
#>   \caption{ARIMA$(0,1,1)(0,1,1)_{24}(0,1,1)_{168}$ model for \texttt{log(elec\_vic)}: conditional least squares estimates.}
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
#>   \caption{ARIMA$(0,1,1)(0,1,1)_{24}(0,1,1)_{168}$ model for \texttt{log(elec\_vic)}: Ljung--Box tests of no autocorrelation up to each lag and normality tests of the residuals.}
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
