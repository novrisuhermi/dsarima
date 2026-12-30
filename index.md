# dsarima

[![CRAN
status](https://www.r-pkg.org/badges/version/dsarima)](https://CRAN.R-project.org/package=dsarima)
[![CRAN
downloads](https://cranlogs.r-pkg.org/badges/grand-total/dsarima)](https://CRAN.R-project.org/package=dsarima)
[![R-CMD-check](https://github.com/novrisuhermi/dsarima/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/novrisuhermi/dsarima/actions/workflows/R-CMD-check.yaml)
[![pkgdown](https://github.com/novrisuhermi/dsarima/actions/workflows/pkgdown.yaml/badge.svg)](https://novrisuhermi.github.io/dsarima/)
[![License:
GPL-3](https://img.shields.io/badge/license-GPL--3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

**Documentation:** <https://novrisuhermi.github.io/dsarima/>

**dsarima** fits double (and multiple) seasonal ARIMA models, the
classical Box–Jenkins model for series with a daily cycle inside a
weekly one, such as hourly electricity demand, call arrivals or
pedestrian counts:

\begin{aligned}
&\phi_p(B)\\\Phi\_{P_1}(B^{s_1})\\\Omega\_{P_2}(B^{s_2})\\\nabla^{d}\\\nabla\_{s_1}^{D_1}\\\nabla\_{s_2}^{D_2}\\Y_t
\\ &\qquad =
\theta_q(B)\\\Theta\_{Q_1}(B^{s_1})\\\Psi\_{Q_2}(B^{s_2})\\a_t , \qquad
\nabla = 1 - B,\quad \nabla_s = 1 - B^{s} \end{aligned}

[`stats::arima()`](https://rdrr.io/r/stats/arima.html),
`forecast::Arima()` and `fable::ARIMA()` accept one seasonal period
only, and their exact likelihood needs a state vector of about p + P_1
s_1 + P_2 s_2 elements (194 for hourly data). **dsarima** estimates the
model by **conditional least squares** instead: the residual recursion
and its **exact Jacobian are computed in C++ (Rcpp) over the non-zero
lags only**, and the sum of squares is minimised by the
Levenberg–Marquardt algorithm. A double seasonal model for twelve weeks
of hourly data is fitted in a few milliseconds, so a complete
Box–Jenkins workflow — identification, estimation, diagnostic checking,
order selection and forecasting — runs interactively.

## Installation

dsarima is on [CRAN](https://CRAN.R-project.org/package=dsarima) since
29 December 2026.

``` r

# release version from CRAN
install.packages("dsarima")

# development version from GitHub
# install.packages("remotes")
remotes::install_github("novrisuhermi/dsarima", build_vignettes = TRUE)
```

## Quick start

``` r

library(dsarima)

# twelve weeks of hourly electricity demand in Victoria, periods 24 and 168
seasonal_strength(elec_vic, transform = "log")
```

      period  strength D
    1     24 0.9675969 1
    2    168 0.9111854 1

``` r

fit <- dsarima(elec_vic, order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)),
               period = c(24, 168), transform = "log")
fit
```

    ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] on the log scale
    Series: elec_vic
    Method: conditional least squares (pre-sample values set to zero)

    Coefficients:
             ma1  sma24_1  sma168_1
          0.5336  -0.6848   -0.7362
    s.e.  0.0198   0.0175    0.0173

    sigma^2 = 0.00011193,  conditional log likelihood = 5707.24
    AIC = -11406.47   AICc = -11406.45   BIC = -11384.44
    1823 residuals; 193 observations used for differencing and conditioning

Written out in full, with every factor and difference multiplied out,
the fitted model is one explicit equation. Its coefficients carry their
own signs, so it reads the same whichever sign convention the factors
use (R writes a moving average factor as 1 + \theta B, Box and Jenkins
as 1 - \theta B):

``` r

fit$equation
```

    Fitted ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] written out in full (log scale):

      Z[t] = Z[t-1] + Z[t-24] - Z[t-25] + Z[t-168] - Z[t-169] - Z[t-192] + Z[t-193]
             + a[t] + 0.5336 a[t-1] - 0.6848 a[t-24] - 0.3654 a[t-25]
             - 0.7362 a[t-168] - 0.3928 a[t-169] + 0.5041 a[t-192]
             + 0.2690 a[t-193]
      where Z[t] = log(Y[t]), Y[t] is elec_vic and a[t] is white noise with
      variance 0.0001119344.

The same fit as a classic Box–Jenkins estimation report, with t tests,
AIC and SBC, the correlations of the estimates, the autocorrelation
check of the residuals, the estimated factors (moving average
coefficients follow the Box–Jenkins sign convention 1 - \theta B) and
the explicit equation:

``` r

summary(fit, style = "classic")
```

                    Conditional Least Squares Estimation

                                 Standard             Approx
            Parameter  Estimate     Error  t Value  Pr > |t|  Lag
            MA1,1      -0.53362   0.01983   -26.91    <.0001    1
            MA2,1       0.68482   0.01751    39.10    <.0001   24
            MA3,1       0.73615   0.01731    42.53    <.0001  168

               Variance Estimate                 0.0001119344
               Std Error Estimate                   0.0105799
               AIC                                  -11408.47
               SBC                                  -11391.95
               Number of Residuals                       1823
               * AIC and SBC from the conditional likelihood.

                     Correlations of Parameter Estimates

                      Parameter   MA1,1   MA2,1   MA3,1
                      MA1,1       1.000  -0.021  -0.002
                      MA2,1      -0.021   1.000  -0.156
                      MA3,1      -0.002  -0.156   1.000

                     Autocorrelation Check of Residuals

      To    Chi-        Pr >
     Lag  Square  DF   ChiSq   ------------Autocorrelations-------------
       6   77.12   3  <.0001    0.069  0.127 -0.022 -0.048 -0.069 -0.117
      12  124.87   9  <.0001   -0.117 -0.088 -0.045 -0.051  0.008  0.002
      18  139.80  15  <.0001   -0.037 -0.020 -0.040 -0.043 -0.051  0.016
      24  165.53  21  <.0001    0.007 -0.002  0.055  0.008  0.054  0.089
      30  174.21  27  <.0001    0.026 -0.010 -0.038 -0.029 -0.039 -0.012
      36  185.09  33  <.0001   -0.054 -0.025  0.044  0.010  0.009  0.015
      42  197.49  39  <.0001    0.035  0.058 -0.018  0.031 -0.010  0.026
      48  227.32  45  <.0001   -0.024 -0.059  0.010 -0.044 -0.064 -0.075

                        Normality Tests of Residuals

                                                  Approx
                    Test              Statistic  p Value
                    Jarque-Bera        274.3100   <.0001
                    Shapiro-Wilk         0.9805   <.0001
                    Anderson-Darling     7.2703   <.0001

                    Skewness    -0.0035
                    Kurtosis     4.9003

                         Model for variable elec_vic

                    Period(s) of Differencing    1,24,168
                    Transformation               log(y)
                    No mean term in this model.

                    Moving Average Factors
                    Factor 1:  1 + 0.53362 B**(1)
                    Factor 2:  1 - 0.68482 B**(24)
                    Factor 3:  1 - 0.73615 B**(168)

                      Fitted Model Written Out in Full

    Z[t] = Z[t-1] + Z[t-24] - Z[t-25] + Z[t-168] - Z[t-169] - Z[t-192]
           + Z[t-193]
           + a[t] + 0.53362 a[t-1] - 0.68482 a[t-24] - 0.36543 a[t-25]
           - 0.73615 a[t-168] - 0.39282 a[t-169] + 0.50413 a[t-192]
           + 0.26901 a[t-193]
    where Z[t] = log(Y[t]), Y[t] is elec_vic and a[t] is white noise with
    variance 0.0001119344.

Diagnostic checking and order selection:

``` r

overfit(fit)        # one extra term in each of the six factors
```

                  added  estimate t.value   p.value    dSBC
                AR: ar1  0.279672  6.8126 1.298e-11 -30.054
                MA: ma2  0.132686  5.6808 1.558e-08 -24.214
       SAR(24): sar24_1  0.164661  4.7835 1.862e-06 -19.663
       SMA(24): sma24_2 -0.124112 -5.2557 1.648e-07 -22.056
     SAR(168): sar168_1 -0.006635 -0.1954 8.451e-01   7.470
     SMA(168): sma168_2  0.004714  0.1886 8.505e-01   7.471

``` r

g <- ds_grid(elec_vic, d = 1, D = c(1, 1), transform = "log")   # 144 models
head(g[, c("model", "k", "SBC", "n.insig", "LB.p")], 5)
```

                                   model k       SBC n.insig         LB.p
     ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] 5 -11436.12       0 2.540457e-11
     ARIMA(2,1,0)(1,1,1)[24](0,1,1)[168] 5 -11433.14       0 2.556622e-12
     ARIMA(0,1,2)(1,1,1)[24](0,1,1)[168] 5 -11430.40       0 1.902922e-13
     ARIMA(2,1,1)(1,1,1)[24](0,1,1)[168] 6 -11429.56       2 9.492318e-11
     ARIMA(1,1,2)(1,1,1)[24](0,1,1)[168] 6 -11428.79       2 2.588374e-11

Forecasts are transformed back to the original scale, with intervals
from the ψ-weights of the full model. All plots are ggplot2 objects with
a time axis in dates, and all tables are tibbles, so results can be
modified, combined and exported with the usual tidyverse tools:

``` r

library(ggplot2)
fit2 <- dsarima(elec_vic, order = c(1, 1, 1),
                seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
fc <- forecast(fit2, h = 48)
autoplot(fc, n.history = 336)
```

![Forecasts for the next two
days](reference/figures/README-forecast.png)

Forecasts for the next two days

``` r

autoplot(fit2)    # residual diagnostics
```

![Residual diagnostics](reference/figures/README-diagnostics.png)

Residual diagnostics

``` r

tidy(fit2)
```

    # A tibble: 5 x 5
      term     estimate std.error statistic   p.value
      <chr>       <dbl>     <dbl>     <dbl>     <dbl>
    1 ar1         0.267    0.0421      6.35 2.65e- 10
    2 ma1         0.319    0.0413      7.72 1.85e- 14
    3 sar24_1     0.150    0.0351      4.26 2.12e-  5
    4 sma24_1    -0.747    0.0242    -30.8  4.92e-168
    5 sma168_1   -0.720    0.0179    -40.3  5.94e-254

``` r

glance(fit2)[, c("model", "sigma2", "AIC", "BIC", "SBC", "nobs")]
```

    # A tibble: 1 x 6
      model                                 sigma2     AIC     BIC     SBC  nobs
      <chr>                                  <dbl>   <dbl>   <dbl>   <dbl> <int>
    1 ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] 0.000108 -11462. -11429. -11436.  1823

``` r

head(tidy(fc), 4)
```

    # A tibble: 4 x 8
      time                 step .mean    .se .lower_80 .upper_80 .lower_95 .upper_95
      <dttm>              <int> <dbl>  <dbl>     <dbl>     <dbl>     <dbl>     <dbl>
    1 2014-09-08 00:00:00     1 4112. 0.0104     4058.     4167.     4029.     4197.
    2 2014-09-08 01:00:00     2 3801. 0.0195     3707.     3897.     3658.     3949.
    3 2014-09-08 02:00:00     3 3532. 0.0267     3413.     3655.     3352.     3721.
    4 2014-09-08 03:00:00     4 3413. 0.0325     3274.     3558.     3202.     3637.

## Automatic modelling with `auto.dsarima()`

[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
(also
[`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md))
chooses the seasonal and regular differences, fits all 144 combinations
of p, q \le 2 and P_1, Q_1, P_2, Q_2 \le 1 with the same residuals,
keeps the stationary and invertible model with the smallest SBC, and
adds a difference when an autoregressive factor is close to a unit root:

``` r

fit <- auto.dsarima(elec_vic, transform = "log")
```

In a simulation study with six known double seasonal models (20 series
of twelve weeks of hourly data each), it recovered:

|  | True model | Exact model | Differences | RMSE ratio (auto / true) |
|----|----|----|----|----|
| M1 | `ARIMA(1,0,0)(1,0,0)[24](1,0,0)[168]` | 19/20 | 20/20 | 1.001 |
| M2 | `ARIMA(0,0,1)(0,0,1)[24](0,0,1)[168]` | 19/20 | 20/20 | 1.000 |
| M3 | `ARIMA(1,0,0)(0,0,1)[24](1,0,0)[168]` | 20/20 | 20/20 | 1.000 |
| M4 | `ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168]` | 20/20 | 20/20 | 1.000 |
| M5 | `ARIMA(1,0,0)(0,1,1)[24](0,1,1)[168]` | 20/20 | 20/20 | 1.000 |
| M6 | `ARIMA(1,0,1)(1,0,0)[24](0,1,1)[168]` | 19/20 | 20/20 | 1.000 |
| **All** |  | **117/120** | **120/120** | **1.000** |

The forecasts of the selected models were as accurate as those of the
true models, and one search took about 3 seconds per series on a single
core. Details are in the article [Automatic
modelling](https://novrisuhermi.github.io/dsarima/articles/auto-dsarima.html).

## Equation and tables for manuscripts

`summary(fit, style = "latex")` (or `ds_latex(fit, file = "table.tex")`)
writes the fitted model as a numbered equation with every factor and
difference multiplied out, followed by the estimates and the diagnostic
tests as booktabs tables, with the usual symbols (\phi_j, \theta_j,
\Phi^{(s)}\_j, \Theta^{(s)}\_j), aligned decimals and a note on the sign
convention. For the model chosen by
[`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
above, the equation is

``` latex
% ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] written out in full (dsarima); needs \usepackage{amsmath}
\begin{equation}
  \label{eq:dsarima}
  \begin{split}
    Z_t ={}& 1.2674\,Z_{t-1} - 0.2674\,Z_{t-2} + 1.1497\,Z_{t-24} - 1.4572\,Z_{t-25} \\
    &{}+ 0.3075\,Z_{t-26} - 0.1497\,Z_{t-48} + 0.1898\,Z_{t-49} - 0.0400\,Z_{t-50} \\
    &{}+ Z_{t-168} - 1.2674\,Z_{t-169} + 0.2674\,Z_{t-170} - 1.1497\,Z_{t-192} \\
    &{}+ 1.4572\,Z_{t-193} - 0.3075\,Z_{t-194} + 0.1497\,Z_{t-216} \\
    &{}- 0.1898\,Z_{t-217} + 0.0400\,Z_{t-218} \\
    &{}+ a_t + 0.3187\,a_{t-1} - 0.7468\,a_{t-24} - 0.2380\,a_{t-25} \\
    &{}- 0.7197\,a_{t-168} - 0.2294\,a_{t-169} + 0.5375\,a_{t-192} \\
    &{}+ 0.1713\,a_{t-193}
  \end{split}
\end{equation}
where $Z_t = \log Y_t$ and $a_t$ is white noise.
```

With `\usepackage{amsmath}` and `\usepackage{booktabs}` in the preamble
and the file read with `\input{table}`, pdflatex sets the equation and
the two tables of this fit as follows:

![The fitted equation and the two tables of ds_latex(fit) typeset by
pdflatex: the model written out in full, the conditional least squares
estimates with standard errors, t values and p-values, and the Ljung-Box
and normality tests of the
residuals](reference/figures/README-latex.svg)

## Complete diagnostic checking

[`ds_check()`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md)
gives the t tests of all coefficients, Ljung–Box tests at the short and
seasonal lags and three normality tests, each with its decision:

``` r

ds_check(fit2)
```

    Diagnostic check of ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] for elec_vic (alpha = 0.05)

    1. Significance of the coefficients (t tests, 1818 degrees of freedom)
         term estimate std.error t.value p.value    decision
          ar1   0.2674   0.04209   6.354  <1e-04 significant
          ma1   0.3187   0.04126   7.724  <1e-04 significant
      sar24_1   0.1497   0.03513   4.263  <1e-04 significant
      sma24_1  -0.7468   0.02424 -30.805  <1e-04 significant
     sma168_1  -0.7197   0.01787 -40.263  <1e-04 significant

    2. Ljung-Box tests of the residuals (H0: no autocorrelation up to the lag)
     lag statistic  df p.value       decision
      12     56.60   7  <1e-04 autocorrelated
      24     78.37  19  <1e-04 autocorrelated
      48    129.94  43  <1e-04 autocorrelated
     168    310.99 163  <1e-04 autocorrelated
     336    493.49 331  <1e-04 autocorrelated

    3. Normality of the residuals (H0: normal distribution)
                 test statistic p.value   decision                            note
          Jarque-Bera  311.6255  <1e-04 not normal skewness -0.055, kurtosis 5.022
         Shapiro-Wilk    0.9792  <1e-04 not normal
     Anderson-Darling    7.7787  <1e-04 not normal

    All ARMA coefficients significant: yes | residuals white noise at all lags: no | residuals normal (Jarque-Bera): no

## Features

| Step | Functions |
|----|----|
| Identification | [`ds_identify()`](https://novrisuhermi.github.io/dsarima/reference/ds_identify.md) (summary of the working series and white noise check), [`ds_acf()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf.md) (ACF/PACF with the seasonal lags marked), [`ds_acf_theory()`](https://novrisuhermi.github.io/dsarima/reference/ds_acf_theory.md) (theoretical ACF/PACF with the satellite lags), [`seasonal_strength()`](https://novrisuhermi.github.io/dsarima/reference/seasonal_strength.md) (MSTL strength of each cycle and suggested seasonal differences) |
| Estimation | [`dsarima()`](https://novrisuhermi.github.io/dsarima/reference/dsarima.md): any number of seasonal periods, subset lags (`ar.lags`, `ma.lags`), regression with seasonal ARIMA errors (`xreg`), log and square-root transformations, conditioning with pre-sample zeros (`"zero"`) or as `arima(method = "CSS")` (`"css"`) |
| Reports | [`print()`](https://rdrr.io/r/base/print.html), `summary(fit)` in R layout, `summary(fit, style = "classic")` as a classic Box–Jenkins report, the fitted model written out in full (`fit$equation`, [`ds_equation()`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md)), `summary(fit, style = "latex")` / [`ds_latex()`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md) as a numbered equation and booktabs tables for manuscripts |
| Graphics | [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) (ggplot2) for fits (diagnostics or fitted values), forecasts, correlograms and the seasonal decomposition; [`theme_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/theme_dsarima.md) |
| Tidy output | [`tidy()`](https://generics.r-lib.org/reference/tidy.html), [`glance()`](https://generics.r-lib.org/reference/glance.html) and [`augment()`](https://generics.r-lib.org/reference/augment.html) for fits and [`tidy()`](https://generics.r-lib.org/reference/tidy.html) for forecasts, all returning tibbles |
| Diagnostic checking | [`ds_check()`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md) (t tests, Ljung–Box tests and normality tests with decisions), [`lb_table()`](https://novrisuhermi.github.io/dsarima/reference/lb_table.md), [`normality_test()`](https://novrisuhermi.github.io/dsarima/reference/normality_test.md) (Jarque–Bera, Shapiro–Wilk, Anderson–Darling), [`overfit()`](https://novrisuhermi.github.io/dsarima/reference/overfit.md), [`autoplot()`](https://ggplot2.tidyverse.org/reference/autoplot.html) diagnostics |
| Automatic modelling | [`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md) / [`auto_dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md) (differences, exhaustive order search, unit-root refinement), [`ds_grid()`](https://novrisuhermi.github.io/dsarima/reference/ds_grid.md) (all combinations with comparable criteria) |
| Forecasting | [`predict()`](https://rdrr.io/r/stats/predict.html), [`forecast()`](https://generics.r-lib.org/reference/forecast.html) with prediction intervals |
| Simulation | [`dsarima_sim()`](https://novrisuhermi.github.io/dsarima/reference/dsarima_sim.md), [`simulate()`](https://rdrr.io/r/stats/simulate.html) |

## Why dsarima

|  | one fit, hourly data (n = 2016) | two or more seasonal ARIMA factors | coefficient tests | identification tools for both periods | exhaustive order search |
|----|----|----|----|----|----|
| [`stats::arima`](https://rdrr.io/r/stats/arima.html), `forecast::Arima`, `fable::ARIMA` | runs out of memory for periods above about 200 | no | standard errors | no | one seasonal period only |
| `smooth::msarima` | about 0.25 s | yes (state space, backcasting) | confidence intervals only | no | `auto.msarima()` |
| `sarima::sarima` | did not finish in 285 s | yes (exact likelihood) | z tests | no | no |
| `forecast::tbats`, `dshw`, `mstl` | fast | not ARIMA | – | no | – |
| **`dsarima`** | **about 0.01 s** | **yes (conditional least squares, exact Jacobian in C++)** | **t tests, classic report** | **yes** | **144 models in about 4 s** |

Timings on a single-core virtual machine for the double seasonal airline
model of `log(elec_vic)`; your machine will be faster.

## Data sets

| Data | Description | Periods |
|----|----|----|
| `elec_taylor` | Half-hourly electricity demand, England and Wales, 2000 (Taylor, 2003) | 48, 336 |
| `elec_vic` | Hourly electricity demand, Victoria, Australia, 2014 | 24, 168 |
| `calls_bank` | Half-hourly call arrivals at a bank call centre, weekdays, 2003 | 28, 140 |
| `ped_bourke`, `ped_southern_cross` | Hourly pedestrian counts, Melbourne, 2015 | 24, 168 |
| `m4_h410` | Hourly series H410 of the M4 competition | 24, 168 |
| `dssim` | Six simulated series from known double seasonal models | 24, 168 |

Every series carries its seasonal periods as attribute `periods`, so
`period` can be omitted, and the real series carry their time stamps
(attribute `time`) and units, which the plots use. The scripts that
create the data are in `data-raw/`.

## Validation

- For one seasonal period, `conditioning = "css"` reproduces
  `stats::arima(method = "CSS")` estimates and forecast standard errors.
- The analytic Jacobian is checked against numerical derivatives, and
  the simulated series in `dssim` are recovered.
- [`auto.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/auto_dsarima.md)
  identifies the exact model in 117 of 120 simulated series (see above).
- The test suite runs in `R CMD check` on Linux, macOS and Windows
  through GitHub Actions.

## Roadmap

- Unconditional least squares and exact maximum likelihood through
  sparse recursions.
- Outlier detection (additive, level shift, temporary change) for double
  seasonal models.
- Calendar variation regressors for moving holidays such as Idul Fitri
  and Idul Adha.

## References

- Box, G. E. P., Jenkins, G. M., Reinsel, G. C. and Ljung, G. M. (2015).
  *Time Series Analysis: Forecasting and Control*, 5th ed. Wiley.
- Taylor, J. W. (2003). Short-term electricity demand forecasting using
  double seasonal exponential smoothing. *Journal of the Operational
  Research Society*, 54(8), 799–805.
  <https://doi.org/10.1057/palgrave.jors.2601589>
- Bandara, K., Hyndman, R. J. and Bergmeir, C. (2025). MSTL: a
  seasonal-trend decomposition algorithm for time series with multiple
  seasonal patterns. *International Journal of Operational Research*,
  52(1), 79–98.

## Citation

``` r

citation("dsarima")
```

> Suhermi N, Suhartono, Ariant AR, Wijayanti AE, Mahmudin MI, Zalukhu
> HRP, Saputra DW (2026). *dsarima: Double Seasonal ARIMA Models by
> Conditional Least Squares*. R package version 0.1.0.
> [doi:10.32614/CRAN.package.dsarima](https://doi.org/10.32614/CRAN.package.dsarima)

## License

This package is free and open source software, licensed under GPL-3.
