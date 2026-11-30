#' Fit a double (or multiple) seasonal ARIMA model by conditional least squares
#'
#' Fits the multiplicative seasonal ARIMA model
#' \deqn{\phi(B)\,\Phi(B^{s_1})\,\Omega(B^{s_2})\,\nabla^{d}\nabla_{s_1}^{D_1}\nabla_{s_2}^{D_2}(y_t - x_t'\beta) = \theta(B)\,\Theta(B^{s_1})\,\Psi(B^{s_2})\,a_t}{phi(B) Phi(B^s1) Omega(B^s2) (1-B)^d (1-B^s1)^D1 (1-B^s2)^D2 (y_t - x_t'beta) = theta(B) Theta(B^s1) Psi(B^s2) a_t}
#' with \eqn{\nabla = 1 - B}{nabla = 1 - B} and \eqn{\nabla_s = 1 - B^s}{nabla_s = 1 - B^s},
#' for example with \eqn{s_1 = 24} and \eqn{s_2 = 168} for hourly data with a
#' daily and a weekly cycle (Taylor, 2003). Any number of seasonal periods is
#' allowed; each adds an autoregressive factor, a moving average factor and a
#' seasonal difference. The parameters are estimated by conditional least
#' squares (CLS): the residuals are computed recursively from the differenced
#' series with pre-sample values set to zero, and their sum of squares is
#' minimised by the Levenberg-Marquardt algorithm using the exact Jacobian of
#' the recursion, which is evaluated in compiled code. Only the non-zero lags of
#' the expanded polynomials enter the recursion, so long seasonal periods do
#' not slow it down.
#'
#' With \code{conditioning = "zero"} (the default) the residuals start at the
#' first differenced observation and the pre-sample values of the working
#' series and of the shocks are set to zero, so that every differenced
#' observation contributes a residual. With \code{conditioning = "css"} the
#' first \eqn{p + \sum P_k s_k}{p + sum P_k s_k} differenced observations are
#' used only as conditioning values, which is the convention of
#' \code{\link[stats]{arima}(method = "CSS")}. Both conventions give the same
#' estimates for pure moving average models. Standard errors are computed from
#' the Jacobian as \eqn{s^2 (J'J)^{-1}} with \eqn{s^2 = SSE/(m - k)}.
#'
#' @param y a numeric vector or time series without missing values.
#' @param order the non-seasonal part \code{c(p, d, q)}.
#' @param seasonal a list with one \code{c(P, D, Q)} for each seasonal period,
#'   for example \code{list(c(0, 1, 1), c(0, 1, 1))}. A single
#'   \code{c(P, D, Q)} is accepted when there is one seasonal period.
#' @param period the seasonal periods, for example \code{c(24, 168)}. If
#'   \code{NULL}, the attribute \code{"periods"} of \code{y} is used (all data
#'   sets in this package have one), or else \code{frequency(y)}.
#' @param xreg optional matrix (or vector) of regressors with one row per
#'   observation: the model is then a regression with seasonal ARIMA errors.
#'   The regressors are differenced like the series.
#' @param include.mean should a mean of the working (differenced) series be
#'   estimated? Defaults to \code{TRUE} without differencing and \code{FALSE}
#'   otherwise.
#' @param transform variance-stabilising transformation applied before fitting:
#'   \code{"none"}, \code{"log"} or \code{"sqrt"}. Forecasts are transformed back.
#' @param ar.lags,ma.lags optional vectors of non-seasonal lags for subset
#'   models, for example \code{ar.lags = c(1, 2, 24)}; they override \code{order[1]} and
#'   \code{order[3]}.
#' @param conditioning \code{"zero"} or \code{"css"}, see Details.
#' @param n.cond optional minimum number of differenced observations used only
#'   for conditioning, as in \code{\link[stats]{arima}}.
#' @param init optional starting values for all parameters, in the order of the
#'   coefficients (ARMA coefficients, then the mean, then the regressors).
#' @param control list with \code{maxit} (default 200) and \code{tol} (relative
#'   change of the sum of squares, default \code{1e-12}).
#'
#' @return An object of class \code{"dsarima"}, a list with components
#'   \item{coef}{estimated coefficients (R sign convention, MA polynomials
#'     written \eqn{1 + \theta_1 B + \dots}{1 + theta_1 B + ...}).}
#'   \item{sigma2}{residual variance estimate \eqn{SSE/(m - k)}.}
#'   \item{var.coef}{estimated covariance matrix of the coefficients.}
#'   \item{loglik}{conditional Gaussian log-likelihood.}
#'   \item{aic, aicc, bic}{information criteria counting the variance as a
#'     parameter, as R does.}
#'   \item{criteria}{list with \code{aic} \eqn{= m[\ln(2\pi SSE/m)+1] + 2k}{= m[log(2 pi SSE/m) + 1] + 2k}
#'     and \code{sbc} \eqn{= m[\ln(2\pi SSE/m)+1] + k\ln m}{= m[log(2 pi SSE/m) + 1] + k log(m)},
#'     which count the \eqn{k} model coefficients only.}
#'   \item{residuals, fitted}{residuals and one-step fitted values on the
#'     transformed scale, \code{NA} for the observations lost to differencing
#'     and conditioning.}
#'   \item{n.used}{number of residuals \eqn{m} in the sum of squares.}
#'   \item{converged, iterations, time}{optimiser information.}
#'   \item{label}{a short description such as \code{"ARIMA(0,1,1)(0,1,1)[24](0,1,1)[168]"}.}
#'   \item{equation}{the fitted model written out in full, with all factors
#'     and differences multiplied out, as \eqn{Z_t = c + \sum_j \pi_j Z_{t-j} +
#'     a_t + \sum_k \vartheta_k a_{t-k}}{Z_t = c + sum pi_j Z[t-j] + a_t + sum vartheta_k a[t-k]};
#'     see \code{\link{ds_equation}}.}
#'   and further components used by the methods.
#'
#' @references
#' Box, G. E. P., Jenkins, G. M., Reinsel, G. C. and Ljung, G. M. (2015).
#' \emph{Time Series Analysis: Forecasting and Control}, 5th ed. Wiley.
#'
#' Taylor, J. W. (2003). Short-term electricity demand forecasting using
#' double seasonal exponential smoothing. \emph{Journal of the Operational
#' Research Society}, 54(8), 799-805. \doi{10.1057/palgrave.jors.2601589}
#'
#' @seealso \code{\link{summary.dsarima}} for the classic report,
#'   \code{\link{auto_dsarima}}, \code{\link{forecast.dsarima}}.
#' @examples
#' # Double seasonal airline model for hourly electricity demand
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' fit
#' summary(fit, style = "classic")
#' @export
dsarima <- function(y, order = c(0L, 0L, 0L), seasonal = list(), period = NULL, xreg = NULL,
                    include.mean = NULL, transform = c("none", "log", "sqrt"),
                    ar.lags = NULL, ma.lags = NULL, conditioning = c("zero", "css"),
                    n.cond = NULL, init = NULL, control = list()) {
  t0 <- proc.time()[["elapsed"]]
  cl <- match.call()
  series <- paste(deparse(substitute(y), width.cutoff = 500L), collapse = " ")
  transform <- match.arg(transform)
  conditioning <- match.arg(conditioning)
  if (!is.numeric(y)) stop("'y' must be a numeric vector or time series", call. = FALSE)
  if (anyNA(y)) stop("missing values in 'y' are not supported", call. = FALSE)
  period <- ds_periods(y, period)
  seasonal <- ds_seasonal_list(seasonal, period)
  order <- as.integer(order)
  fac <- ds_factors(order, seasonal, period, ar.lags, ma.lags)
  idx <- ds_index(fac)
  supp <- ds_support(fac)
  k <- if (length(idx)) max(unlist(idx)) else 0L
  d <- order[2]
  D <- vapply(seasonal, function(s) s[2], 1L)
  nd <- d + sum(D * period)
  z <- transform_fwd(y, transform)
  n <- length(z)
  w <- ds_difference(z, d, D, period)
  nw <- length(w)
  if (nw < 10L) stop("too few observations left after differencing", call. = FALSE)
  if (is.null(include.mean)) include.mean <- nd == 0L
  X <- NULL
  xnames <- character(0)
  if (!is.null(xreg)) {
    xreg <- as.matrix(xreg)
    if (nrow(xreg) != n) stop("'xreg' must have one row per observation", call. = FALSE)
    if (anyNA(xreg)) stop("missing values in 'xreg' are not supported", call. = FALSE)
    if (is.null(colnames(xreg))) colnames(xreg) <- paste0("xreg", seq_len(ncol(xreg)))
    X <- matrix(apply(xreg, 2L, ds_difference, d = d, D = D, period = period), nrow = nw)
    xnames <- colnames(xreg)
  }
  if (include.mean) {
    X <- cbind(rep(1, nw), X)
    xnames <- c("intercept", xnames)
  }
  r <- length(xnames)
  maxar <- if (length(supp$ar)) max(supp$ar) else 0L
  start <- if (conditioning == "zero") 0L else maxar
  if (!is.null(n.cond)) start <- max(start, as.integer(n.cond))
  if (start >= nw - 1L) stop("not enough observations for the conditioning", call. = FALSE)
  use <- (start + 1L):nw
  m <- length(use)
  K <- k + r
  if (m <= K + 2L) stop("too few residuals for the number of parameters", call. = FALSE)

  ctrl <- list(maxit = 200L, tol = 1e-12)
  ctrl[names(control)] <- control
  if (!is.null(init)) {
    if (length(init) != K) stop("'init' must have ", K, " values", call. = FALSE)
    theta <- as.numeric(init)
  } else {
    gam <- if (r) qr.coef(qr(X), w) else numeric(0)
    gam[is.na(gam)] <- 0
    theta <- c(rep(0, k), gam)
  }
  du <- if (r) -X else matrix(0, nw, 0L)
  evalf <- function(th, jac) {
    b <- th[seq_len(k)]
    ex <- ds_expand(fac, b, idx, supp)
    u <- if (r) w - drop(X %*% th[k + seq_len(r)]) else w
    out <- cls_core(u, ex$ar$lags, ex$ar$coef, ex$ma$lags, ex$ma$coef, ex$ar$d, ex$ma$d, du, start, jac)
    out$u <- u
    out$ex <- ex
    out
  }
  cur <- evalf(theta, TRUE)
  e <- cur$resid[use]
  J <- cur$jacobian[use, , drop = FALSE]
  sse <- sum(e^2)
  if (!is.finite(sse)) stop("the starting values give a non-finite sum of squares", call. = FALSE)
  it <- 0L
  conv <- TRUE
  lambda <- 1e-3
  if (K > 0L) {
    conv <- FALSE
    while (it < ctrl$maxit) {
      it <- it + 1L
      g <- crossprod(J, e)
      H <- crossprod(J)
      dH <- pmax(diag(H), 1e-12)
      accepted <- FALSE
      while (lambda < 1e14) {
        step <- tryCatch(-solve(H + diag(lambda * dH, K), g), error = function(err) NULL)
        if (!is.null(step) && all(is.finite(step))) {
          th1 <- theta + drop(step)
          sse1 <- sum(evalf(th1, FALSE)$resid[use]^2)
          if (is.finite(sse1) && sse1 <= sse) {
            accepted <- TRUE
            break
          }
        }
        lambda <- lambda * 10
      }
      if (!accepted) {
        conv <- max(abs(g)) <= 1e-6 * (1 + sse)
        break
      }
      rel <- (sse - sse1) / max(sse, .Machine$double.xmin)
      small <- max(abs(step)) < 1e-10 * (1 + max(abs(theta)))
      theta <- th1
      sse <- sse1
      lambda <- max(lambda / 10, 1e-15)
      cur <- evalf(theta, TRUE)
      e <- cur$resid[use]
      J <- cur$jacobian[use, , drop = FALSE]
      if (rel < ctrl$tol || small) {
        conv <- TRUE
        break
      }
    }
    if (!conv) warning("the optimiser did not converge within ", ctrl$maxit, " iterations", call. = FALSE)
  }
  cn <- c(unlist(lapply(fac, function(f) f$names)), xnames)
  names(theta) <- cn
  s2 <- sse / (m - K)
  V <- matrix(NA_real_, K, K)
  if (K > 0L) {
    JJ <- crossprod(J)
    V <- tryCatch(s2 * chol2inv(chol(JJ)), error = function(err) tryCatch(s2 * solve(JJ), error = function(err) V))
  }
  dimnames(V) <- list(cn, cn)
  ll <- -0.5 * m * (log(2 * pi * sse / m) + 1)
  res <- rep(NA_real_, n)
  res[nd + use] <- e
  fit <- z - res
  if (stats::is.ts(y)) {
    res <- stats::ts(res, start = stats::start(y), frequency = stats::frequency(y))
    fit <- stats::ts(fit, start = stats::start(y), frequency = stats::frequency(y))
  }
  roots <- ds_factor_roots(fac, theta[seq_len(k)], idx)
  for (rt in roots) {
    if (rt$min_mod <= 1 + 1e-8) {
      warning(sprintf("the %s factor at period %d has a root on or inside the unit circle (%s)",
                      toupper(rt$type), rt$period, if (rt$type == "ar") "not stationary" else "not invertible"), call. = FALSE)
    }
  }
  out <- structure(list(
    coef = theta, sigma2 = s2, var.coef = V, loglik = ll,
    aic = -2 * ll + 2 * (K + 1), bic = -2 * ll + log(m) * (K + 1),
    aicc = -2 * ll + 2 * (K + 1) + 2 * (K + 1) * (K + 2) / max(m - K - 2, 1),
    criteria = list(aic = -2 * ll + 2 * K, sbc = -2 * ll + log(m) * K),
    residuals = res, fitted = fit, sse = sse, n.used = m, n.cond = nd + start,
    converged = conv, iterations = it, time = proc.time()[["elapsed"]] - t0,
    label = ds_label(order, seasonal, period, ar.lags, ma.lags),
    series = series, call = cl, x = y, z = z, w = w, u = cur$u, e = cur$resid,
    expansion = cur$ex, roots = roots,
    spec = list(order = order, seasonal = seasonal, period = period, ar.lags = ar.lags, ma.lags = ma.lags,
                fac = fac, idx = idx, supp = supp, k = k, r = r, xnames = xnames, include.mean = include.mean,
                d = d, D = D, nd = nd, start = start, n = n, nw = nw, transform = transform,
                conditioning = conditioning, xreg = xreg, X = X)
  ), class = "dsarima")
  out$equation <- ds_equation(out)
  out
}

# Residuals (and Jacobian) of a fitted model at other parameter values.
cls_eval <- function(fit, theta, jacobian = TRUE) {
  sp <- fit$spec
  k <- sp$k
  r <- sp$r
  ex <- ds_expand(sp$fac, theta[seq_len(k)], sp$idx, sp$supp)
  u <- if (r) fit$w - drop(sp$X %*% theta[k + seq_len(r)]) else fit$w
  du <- if (r) -sp$X else matrix(0, length(fit$w), 0L)
  out <- cls_core(u, ex$ar$lags, ex$ar$coef, ex$ma$lags, ex$ma$coef, ex$ar$d, ex$ma$d, du, sp$start, jacobian)
  use <- (sp$start + 1L):sp$nw
  list(resid = out$resid[use], jacobian = if (jacobian) out$jacobian[use, , drop = FALSE] else NULL)
}
