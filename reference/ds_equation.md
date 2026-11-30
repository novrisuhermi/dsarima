# The fitted model as an explicit equation

Multiplies out the autoregressive factors, the differences and the
moving average factors of a fitted model, so that the model is written
as one equation in the past values of the series and of the shocks:
\$\$Z_t = c + \sum_j \pi_j Z\_{t-j} + a_t + \sum_k \vartheta_k
a\_{t-k}.\$\$ Every coefficient carries its own sign, so the equation
reads the same whichever sign convention is used for the factors: R
writes a moving average factor as \\1 + \theta_1 B + \dots\\, Box and
Jenkins as \\1 - \theta_1 B - \dots\\, and both give the same equation.

## Usage

``` r
ds_equation(object)

# S3 method for class 'ds_equation'
format(x, digits = 4L, style = c("text", "latex"),
  width = NULL, label = NULL, ...)

# S3 method for class 'ds_equation'
print(x, digits = 4L, ...)
```

## Arguments

- object:

  a `"dsarima"` fit.

- x:

  a `"ds_equation"` object.

- digits:

  number of decimals of the coefficients; a coefficient that would round
  to zero is shown with two significant digits instead. Coefficients
  equal to one (from the differences) are not written.

- style:

  `"text"` or `"latex"`. The LaTeX layout is an `equation` with a
  `split` environment, which needs `\usepackage{amsmath}`, followed by a
  line that defines the symbols.

- width:

  maximum line width: characters for the text layout (by default
  `getOption("width")`), ems for the LaTeX layout (by default 27, which
  fits a single-column page; use about 18 for a two-column journal).

- label:

  optional label of the LaTeX equation.

- ...:

  unused.

## Value

`ds_equation()` returns an object of class `"ds_equation"`, a list with

- ar:

  data frame with the lags `lag` and the coefficients `coef` (\\\pi_j\\)
  of the past values of the series (of \\N_t\\ with regressors).

- ma:

  data frame with the lags and the coefficients (\\\vartheta_k\\) of the
  past shocks.

- constant:

  the constant \\c\\, zero without a mean.

- mean:

  the estimated mean \\\mu\\, or `NA`.

- xreg:

  the regression coefficients \\\beta\\, named after the regressors.

and the transformation, the series name, the model label and the
residual variance. [`format()`](https://rdrr.io/r/base/format.html)
returns the lines of the equation as text or as LaTeX source, and
[`print()`](https://rdrr.io/r/base/print.html) prints the text layout.

## Details

\\Z_t\\ is the series on the scale of the fit: \\Y_t\\ itself, \\\log
Y_t\\ with `transform = "log"` or \\\sqrt{Y_t}\\ with
`transform = "sqrt"`. The constant is \\c = \mu\\\phi^\*(1)\\, where
\\\mu\\ is the estimated mean of the working (differenced) series and
\\\phi^\*(1)\\ is the product of the autoregressive factors at \\B =
1\\; it is the "Constant Estimate" of the classic report. With
regressors the model is \\Z_t = x_t'\beta + N_t\\, and the explicit
equation is written for the regression error \\N_t\\.

The equation of every fit is stored as `fit$equation`. It is printed by
[`summary.dsarima()`](https://novrisuhermi.github.io/dsarima/reference/summary.dsarima.md)
in the R layout and in the classic report, and
[`ds_latex()`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md)
writes it as a numbered LaTeX equation.

## See also

[`summary.dsarima`](https://novrisuhermi.github.io/dsarima/reference/summary.dsarima.md),
[`ds_latex`](https://novrisuhermi.github.io/dsarima/reference/ds_latex.md).

## Examples

``` r
fit <- dsarima(elec_vic, order = c(0, 1, 1),
               seasonal = list(c(0, 1, 1), c(0, 1, 1)), transform = "log")
fit$equation
#> Fitted ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168] written out in full (log scale):
#> 
#>   Z[t] = Z[t-1] + Z[t-24] - Z[t-25] + Z[t-168] - Z[t-169] - Z[t-192] + Z[t-193]
#>          + a[t] + 0.5336 a[t-1] - 0.6848 a[t-24] - 0.3654 a[t-25]
#>          - 0.7362 a[t-168] - 0.3928 a[t-169] + 0.5041 a[t-192]
#>          + 0.2690 a[t-193]
#>   where Z[t] = log(Y[t]), Y[t] is elec_vic and a[t] is white noise with
#>   variance 0.0001119344.
fit$equation$ma
#>   lag       coef
#> 1   1  0.5336168
#> 2  24 -0.6848204
#> 3  25 -0.3654317
#> 4 168 -0.7361508
#> 5 169 -0.3928224
#> 6 192  0.5041311
#> 7 193  0.2690128
cat(format(fit$equation, style = "latex", label = "eq:airline"), sep = "\n")
#> \begin{equation}
#>   \label{eq:airline}
#>   \begin{split}
#>     Z_t ={}& Z_{t-1} + Z_{t-24} - Z_{t-25} + Z_{t-168} - Z_{t-169} - Z_{t-192} + Z_{t-193} \\
#>     &{}+ a_t + 0.5336\,a_{t-1} - 0.6848\,a_{t-24} - 0.3654\,a_{t-25} \\
#>     &{}- 0.7362\,a_{t-168} - 0.3928\,a_{t-169} + 0.5041\,a_{t-192} \\
#>     &{}+ 0.2690\,a_{t-193}
#>   \end{split}
#> \end{equation}
#> where $Z_t = \log Y_t$ and $a_t$ is white noise.
```
