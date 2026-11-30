#' Simulate a double (or multiple) seasonal ARIMA process
#'
#' Generates a series from
#' \deqn{\phi(B)\,\Phi(B^{s_1})\,\Omega(B^{s_2})\,W_t = \theta(B)\,\Theta(B^{s_1})\,\Psi(B^{s_2})\,a_t}{phi(B) Phi(B^s1) Omega(B^s2) W_t = theta(B) Theta(B^s1) Psi(B^s2) a_t}
#' with \eqn{W_t = \nabla^{d}\nabla_{s_1}^{D_1}\nabla_{s_2}^{D_2} Y_t - \mu}{W_t = (1-B)^d (1-B^s1)^D1 (1-B^s2)^D2 Y_t - mu}
#' (written here for two periods) and Gaussian shocks \eqn{a_t}, discarding a
#' burn-in period so that the start-up values do not matter.
#'
#' @param n length of the simulated series.
#' @param period seasonal periods, for example \code{c(24, 168)}.
#' @param ar,ma non-seasonal AR and MA coefficients (R sign convention,
#'   \eqn{\phi(B) = 1 - \phi_1 B - \dots}{phi(B) = 1 - phi_1 B - ...} and
#'   \eqn{\theta(B) = 1 + \theta_1 B + \dots}{theta(B) = 1 + theta_1 B + ...}).
#' @param sar,sma lists with one vector of seasonal AR (MA) coefficients per
#'   period; use \code{NULL} elements for periods without such terms.
#' @param d number of regular differences.
#' @param D seasonal differences, one per period.
#' @param mean mean \eqn{\mu} of the stationary (differenced) series; for an
#'   undifferenced model this is the level of the series.
#' @param sd standard deviation of the shocks.
#' @param n.burn length of the burn-in period; by default ten times the longest
#'   period.
#' @param seed optional seed for the random number generator.
#' @return A time series of length \code{n} with frequency \code{period[1]}
#'   and attribute \code{"periods"}.
#' @examples
#' y <- dsarima_sim(2016, period = c(24, 168), ma = -0.4, sma = list(-0.6, -0.5),
#'                  d = 1, D = c(1, 1), seed = 1)
#' fit <- dsarima(y, order = c(0, 1, 1), seasonal = list(c(0, 1, 1), c(0, 1, 1)))
#' coef(fit)
#' @export
dsarima_sim <- function(n, period, ar = NULL, ma = NULL, sar = NULL, sma = NULL, d = 0L, D = NULL,
                        mean = 0, sd = 1, n.burn = NULL, seed = NULL) {
  period <- as.integer(period)
  if (is.null(D)) D <- rep(0L, length(period))
  D <- as.integer(rep_len(D, length(period)))
  mod <- ds_model_from_coef(period, ds_coef_list(period, ar, ma, sar, sma))
  ex <- ds_expand(mod$fac, mod$beta, mod$idx)
  if (!ds_stationary(mod$fac, mod$beta, mod$idx)) stop("the AR part is not stationary", call. = FALSE)
  if (is.null(n.burn)) n.burn <- 10L * max(c(period, 10L))
  if (!is.null(seed)) set.seed(seed)
  nd <- as.integer(d) + sum(D * period)
  e <- stats::rnorm(n + n.burn + nd, sd = sd)
  w <- arma_filter(e, ex$ar$lags, ex$ar$coef, ex$ma$lags, ex$ma$coef) + mean
  x <- w
  for (k in seq_along(period)) if (D[k] > 0L) x <- stats::diffinv(x, lag = period[k], differences = D[k])
  if (d > 0L) x <- stats::diffinv(x, differences = d)
  x <- utils::tail(as.numeric(x), n)
  out <- stats::ts(x, frequency = if (length(period)) period[1] else 1)
  attr(out, "periods") <- period
  out
}

#' Simulate from a fitted double seasonal ARIMA model
#'
#' @param object a \code{"dsarima"} fit.
#' @param nsim number of series.
#' @param seed optional seed.
#' @param ... unused.
#' @return A matrix with one simulated series of the original length per
#'   column, on the original scale (transformed back if the model was fitted
#'   to log or square-root data).
#' @examples
#' fit <- dsarima(log(elec_vic), order = c(0, 1, 1),
#'                seasonal = list(c(0, 1, 1), c(0, 1, 1)), period = c(24, 168))
#' sims <- simulate(fit, nsim = 2, seed = 1)
#' dim(sims)
#' @importFrom stats simulate
#' @export
simulate.dsarima <- function(object, nsim = 1, seed = NULL, ...) {
  sp <- object$spec
  if (length(setdiff(sp$xnames, "intercept"))) stop("simulation from models with regressors is not supported", call. = FALSE)
  if (!is.null(seed)) set.seed(seed)
  b <- object$coef
  cl <- list(ar = numeric(0), ma = numeric(0), sar = rep(list(numeric(0)), length(sp$period)), sma = rep(list(numeric(0)), length(sp$period)))
  for (i in seq_along(sp$fac)) {
    f <- sp$fac[[i]]
    v <- b[sp$idx[[i]]]
    if (f$period == 1L) {
      full <- numeric(max(f$lags)); full[f$lags] <- v
      if (f$type == "ar") cl$ar <- full else cl$ma <- full
    } else {
      k <- match(f$period, sp$period)
      if (f$type == "ar") cl$sar[[k]] <- v else cl$sma[[k]] <- v
    }
  }
  mu <- if (sp$include.mean) b[sp$k + 1L] else 0
  out <- vapply(seq_len(nsim), function(i) {
    z <- dsarima_sim(sp$n, sp$period, ar = cl$ar, ma = cl$ma, sar = cl$sar, sma = cl$sma, d = sp$d, D = sp$D,
                     mean = mu, sd = sqrt(object$sigma2))
    transform_inv(as.numeric(z), sp$transform)
  }, numeric(sp$n))
  matrix(out, nrow = sp$n)
}
