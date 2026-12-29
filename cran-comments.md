## Update

This version addresses the comments on the first submission (0.1.0):

* references in the Description are written as authors (year) <doi:...>
  and authors (year, ISBN:...);
* the acronyms ARIMA, AIC and SBC are explained in the Description.

## Test environments

* GitHub Actions, R CMD check --as-cran:
  * Ubuntu 24.04: R-devel (4.7.0), R-release (4.6.2), R-oldrel (4.5.3)
  * Windows Server: R-release (4.6.2)
  * macOS arm64: R-release (4.6.2)
* GitHub Actions, CRAN incoming pre-flight on Ubuntu R-devel (--as-cran with
  the remote incoming checks, PDF manual, URL check)
* win-builder: R-devel
* local Ubuntu 24.04, R 4.3.3

## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new release.

* Possibly misspelled words in DESCRIPTION: Levenberg, Marquardt (the
  Levenberg-Marquardt algorithm), Ljung (the Ljung-Box test), Reinsel (an
  author of the cited book) and SBC (Schwarz Bayesian criterion). They are
  spelled correctly.
