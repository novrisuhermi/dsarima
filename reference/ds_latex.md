# LaTeX equation and tables of a fitted model

Writes the fitted model as a numbered equation with all factors and
differences multiplied out, the estimates as a LaTeX table with the
rules of the booktabs package and, optionally, the diagnostic tests of
the residuals as a second table, ready to be pasted into a manuscript.
`summary(fit, style = "latex")` and `toLatex(fit)` give the same output.

## Usage

``` r
ds_latex(object, diagnostics = TRUE, lags = NULL, digits = 4L,
  sign = c("box-jenkins", "R"), caption = NULL, label = "tab:dsarima",
  file = NULL, equation = TRUE)

# S3 method for class 'dsarima'
toLatex(object, ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- diagnostics:

  add a second table with the Ljung-Box tests and the normality tests of
  the residuals?

- lags:

  lags of the Ljung-Box tests; by default those of
  [`ds_check`](https://novrisuhermi.github.io/dsarima/reference/ds_check.md).

- digits:

  number of decimals of the estimates and standard errors.

- sign:

  `"box-jenkins"` or `"R"`, the sign convention of the moving average
  coefficients.

- caption:

  caption of the table of estimates, used as LaTeX code (so special
  characters such as `&` or `_` must be escaped); by default it names
  the model and the series.

- label:

  label of the table of estimates; the table of diagnostics gets the
  same label with the suffix `"-diag"`.

- file:

  optional file name; the LaTeX code is then also written to it.

- equation:

  start with the fitted model written out in full as a numbered
  equation?

- ...:

  further arguments of `ds_latex()` (for
  [`toLatex()`](https://rdrr.io/r/utils/toLatex.html)).

## Value

A character vector of class `"Latex"` with the LaTeX code (it is printed
line by line); invisibly when `file` is given.

## Details

The equation (see
[`ds_equation`](https://novrisuhermi.github.io/dsarima/reference/ds_equation.md))
is set in an `equation` environment with `split`, so it needs
`\usepackage{amsmath}`; its label is that of the table with the prefix
`eq:` instead of `tab:` (`eq:dsarima` by default), and a line after it
defines the symbols. Its coefficients carry their own signs, so it does
not depend on `sign`. The lines are broken for a single-column page; for
a narrower column, use
`format(fit$equation, style = "latex", width = 18)`.

Parameters are written with the usual symbols: \\\mu\\ for the mean,
\\\phi_j\\ and \\\theta_j\\ for the non-seasonal coefficients,
\\\Phi^{(s)}\_j\\ and \\\Theta^{(s)}\_j\\ for the seasonal coefficients
of period \\s\\, and \\\beta_j\\ with the variable name for the
regressors. With `sign = "box-jenkins"` (the default) the moving average
factors are written \\1 - \theta_1 B - \dots\\, as in most textbooks, so
the moving average estimates have the opposite sign of `coef(object)`; a
note under the table states the convention. Numbers are set in math mode
with a common number of decimals per column, so that they line up, and
the LaTeX source itself is aligned for easy editing. The tables need
`\usepackage{booktabs}` in the preamble.

## Examples

``` r
fit <- dsarima(elec_vic, order = c(1, 1, 1),
               seasonal = list(c(1, 1, 1), c(0, 1, 1)), transform = "log")
ds_latex(fit)
#> % ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] written out in full (dsarima); needs \usepackage{amsmath}
#> \begin{equation}
#>   \label{eq:dsarima}
#>   \begin{split}
#>     Z_t ={}& 1.2674\,Z_{t-1} - 0.2674\,Z_{t-2} + 1.1497\,Z_{t-24} - 1.4572\,Z_{t-25} \\
#>     &{}+ 0.3075\,Z_{t-26} - 0.1497\,Z_{t-48} + 0.1898\,Z_{t-49} - 0.0400\,Z_{t-50} \\
#>     &{}+ Z_{t-168} - 1.2674\,Z_{t-169} + 0.2674\,Z_{t-170} - 1.1497\,Z_{t-192} \\
#>     &{}+ 1.4572\,Z_{t-193} - 0.3075\,Z_{t-194} + 0.1497\,Z_{t-216} \\
#>     &{}- 0.1898\,Z_{t-217} + 0.0400\,Z_{t-218} \\
#>     &{}+ a_t + 0.3187\,a_{t-1} - 0.7468\,a_{t-24} - 0.2380\,a_{t-25} \\
#>     &{}- 0.7197\,a_{t-168} - 0.2294\,a_{t-169} + 0.5375\,a_{t-192} \\
#>     &{}+ 0.1713\,a_{t-193}
#>   \end{split}
#> \end{equation}
#> where $Z_t = \log Y_t$ and $a_t$ is white noise.
#> 
#> % ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168], conditional least squares (dsarima); needs \usepackage{booktabs}
#> \begin{table}[htbp]
#>   \centering
#>   \caption{ARIMA$(1,1,1)(1,1,1)_{24}(0,1,1)_{168}$ model for \texttt{elec\_vic} (log scale): conditional least squares estimates.}
#>   \label{tab:dsarima}
#>   \begin{tabular}{lrrrrr}
#>     \toprule
#>     Parameter            & Lag & Estimate  & Std.\ error & $t$ value & $p$-value \\
#>     \midrule
#>     $\phi_{1}$           & 1   & $0.2674$  & $0.0421$    & $6.35$    & $<0.0001$ \\
#>     $\theta_{1}$         & 1   & $-0.3187$ & $0.0413$    & $-7.72$   & $<0.0001$ \\
#>     $\Phi^{(24)}_{1}$    & 24  & $0.1497$  & $0.0351$    & $4.26$    & $<0.0001$ \\
#>     $\Theta^{(24)}_{1}$  & 24  & $0.7468$  & $0.0242$    & $30.81$   & $<0.0001$ \\
#>     $\Theta^{(168)}_{1}$ & 168 & $0.7197$  & $0.0179$    & $40.26$   & $<0.0001$ \\
#>     \bottomrule
#>   \end{tabular}
#>   \par\smallskip
#>   {\footnotesize $\hat\sigma_a^2 = 0.0001084776$, AIC $= -11463.66$, SBC $= -11436.12$, $m = 1823$ residuals; moving average factors written as $1 - \theta_1 B - \cdots$.\par}
#> \end{table}
#> 
#> % Diagnostic tests of the residuals of ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168] (dsarima)
#> \begin{table}[htbp]
#>   \centering
#>   \caption{ARIMA$(1,1,1)(1,1,1)_{24}(0,1,1)_{168}$ model for \texttt{elec\_vic}: Ljung--Box tests of no autocorrelation up to each lag and normality tests of the residuals.}
#>   \label{tab:dsarima-diag}
#>   \begin{tabular}{lrrr}
#>     \toprule
#>     Test                    & Statistic  & df    & $p$-value \\
#>     \midrule
#>     \multicolumn{4}{l}{\emph{Ljung--Box}} \\
#>     \quad lag 12            & $56.60$    & $7$   & $<0.0001$ \\
#>     \quad lag 24            & $78.37$    & $19$  & $<0.0001$ \\
#>     \quad lag 48            & $129.94$   & $43$  & $<0.0001$ \\
#>     \quad lag 168           & $310.99$   & $163$ & $<0.0001$ \\
#>     \quad lag 336           & $493.49$   & $331$ & $<0.0001$ \\
#>     \multicolumn{4}{l}{\emph{Normality}} \\
#>     \quad Jarque--Bera      & $311.6255$ & $2$   & $<0.0001$ \\
#>     \quad Shapiro--Wilk     & $0.9792$   &       & $<0.0001$ \\
#>     \quad Anderson--Darling & $7.7787$   &       & $<0.0001$ \\
#>     \bottomrule
#>   \end{tabular}
#>   \par\smallskip{\footnotesize Skewness $-0.055$, kurtosis $5.022$.\par}
#> \end{table}
ds_latex(fit, equation = FALSE, diagnostics = FALSE, sign = "R", digits = 3)
#> % ARIMA(1,1,1)(1,1,1)[24](0,1,1)[168], conditional least squares (dsarima); needs \usepackage{booktabs}
#> \begin{table}[htbp]
#>   \centering
#>   \caption{ARIMA$(1,1,1)(1,1,1)_{24}(0,1,1)_{168}$ model for \texttt{elec\_vic} (log scale): conditional least squares estimates.}
#>   \label{tab:dsarima}
#>   \begin{tabular}{lrrrrr}
#>     \toprule
#>     Parameter            & Lag & Estimate & Std.\ error & $t$ value & $p$-value \\
#>     \midrule
#>     $\phi_{1}$           & 1   & $0.267$  & $0.042$     & $6.35$    & $<0.0001$ \\
#>     $\theta_{1}$         & 1   & $0.319$  & $0.041$     & $7.72$    & $<0.0001$ \\
#>     $\Phi^{(24)}_{1}$    & 24  & $0.150$  & $0.035$     & $4.26$    & $<0.0001$ \\
#>     $\Theta^{(24)}_{1}$  & 24  & $-0.747$ & $0.024$     & $-30.81$  & $<0.0001$ \\
#>     $\Theta^{(168)}_{1}$ & 168 & $-0.720$ & $0.018$     & $-40.26$  & $<0.0001$ \\
#>     \bottomrule
#>   \end{tabular}
#>   \par\smallskip
#>   {\footnotesize $\hat\sigma_a^2 = 0.0001084776$, AIC $= -11463.66$, SBC $= -11436.12$, $m = 1823$ residuals; moving average factors written as $1 + \theta_1 B + \cdots$.\par}
#> \end{table}
tex <- tempfile(fileext = ".tex")
ds_latex(fit, file = tex)
```
