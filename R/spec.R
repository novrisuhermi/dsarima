# Internal helpers: model specification and polynomial algebra -------------
#
# A model is described by a list of factors. Each factor is a list with
#   type   "ar" or "ma"
#   period the seasonal period of the factor (1 for the non-seasonal factor)
#   lags   the lags of its coefficients (multiples of period)
#   names  the R-style names of its coefficients
# AR factors are written 1 - sum c_i B^lag_i and MA factors 1 + sum c_i B^lag_i
# (the sign convention of R's arima()).

ds_periods <- function(y, period) {
  if (!is.null(period)) return(as.integer(period))
  per <- attr(y, "periods")
  if (!is.null(per)) return(as.integer(per))
  f <- stats::frequency(y)
  if (f > 1 && abs(f - round(f)) < 1e-8) return(as.integer(round(f)))
  integer(0)
}

ds_seasonal_list <- function(seasonal, period) {
  np <- length(period)
  if (is.null(seasonal) || length(seasonal) == 0L) return(rep(list(c(0L, 0L, 0L)), np))
  if (is.numeric(seasonal)) {
    if (length(seasonal) == 3L && np == 1L) seasonal <- list(seasonal)
    else if (length(seasonal) == 3L * np) seasonal <- split(seasonal, rep(seq_len(np), each = 3L))
    else stop("'seasonal' must be a list with one c(P, D, Q) per seasonal period", call. = FALSE)
  }
  if (length(seasonal) != np) stop("'seasonal' needs one c(P, D, Q) for each of the ", np, " seasonal period(s)", call. = FALSE)
  lapply(seasonal, function(s) {
    s <- as.integer(s)
    if (length(s) != 3L || any(is.na(s)) || any(s < 0L)) stop("each seasonal order must be c(P, D, Q) with non-negative integers", call. = FALSE)
    s
  })
}

ds_factors <- function(order, seasonal, period, ar.lags = NULL, ma.lags = NULL) {
  order <- as.integer(order)
  if (length(order) != 3L || any(is.na(order)) || any(order < 0L)) stop("'order' must be c(p, d, q) with non-negative integers", call. = FALSE)
  arl <- if (!is.null(ar.lags)) sort(unique(as.integer(ar.lags))) else seq_len(order[1])
  mal <- if (!is.null(ma.lags)) sort(unique(as.integer(ma.lags))) else seq_len(order[3])
  if (any(arl < 1L) || any(mal < 1L)) stop("lags must be positive integers", call. = FALSE)
  one <- function(type, s, lags, nm) {
    if (length(lags)) list(list(type = type, period = as.integer(s), lags = as.integer(lags), names = nm)) else list()
  }
  fac <- c(one("ar", 1L, arl, paste0("ar", arl)), one("ma", 1L, mal, paste0("ma", mal)))
  for (k in seq_along(period)) {
    s <- period[k]
    P <- seasonal[[k]][1]
    Q <- seasonal[[k]][3]
    fac <- c(fac, one("ar", s, s * seq_len(P), paste0("sar", s, "_", seq_len(P))),
             one("ma", s, s * seq_len(Q), paste0("sma", s, "_", seq_len(Q))))
  }
  fac
}

ds_index <- function(fac) {
  idx <- list(); pos <- 0L
  for (i in seq_along(fac)) {
    n <- length(fac[[i]]$lags)
    idx[[i]] <- pos + seq_len(n); pos <- pos + n
  }
  idx
}

poly_mul <- function(a, b) {
  r <- numeric(length(a) + length(b) - 1L)
  nb <- length(b)
  for (i in which(a != 0)) {
    j <- i:(i + nb - 1L)
    r[j] <- r[j] + a[i] * b
  }
  r
}

fac_poly <- function(f, coef) {
  v <- numeric(max(f$lags) + 1L)
  v[1L] <- 1
  v[f$lags + 1L] <- if (f$type == "ar") -coef else coef
  v
}

fac_support <- function(f) {
  v <- numeric(max(f$lags) + 1L)
  v[c(1L, f$lags + 1L)] <- 1
  v
}

# Structural (non-zero) lags of the expanded AR and MA polynomials.
ds_support <- function(fac) {
  out <- list()
  for (type in c("ar", "ma")) {
    fi <- which(vapply(fac, function(f) f$type, "") == type)
    s <- Reduce(poly_mul, lapply(fac[fi], fac_support), 1)
    out[[type]] <- as.integer(which(s[-1L] != 0))
  }
  out
}

# Expanded polynomials, their sparse coefficients and derivatives with respect
# to the k ARMA parameters. For type "ar" the sparse coefficients a_j satisfy
# phi(B) = 1 - sum a_j B^lag_j; for "ma", theta(B) = 1 + sum m_j B^lag_j.
ds_expand <- function(fac, beta, idx, supp = ds_support(fac)) {
  k <- length(beta)
  out <- list()
  for (type in c("ar", "ma")) {
    fi <- which(vapply(fac, function(f) f$type, "") == type)
    lags <- supp[[type]]
    polys <- lapply(fi, function(i) fac_poly(fac[[i]], beta[idx[[i]]]))
    full <- Reduce(poly_mul, polys, 1)
    sgn <- if (type == "ar") -1 else 1
    L <- if (length(lags)) max(lags) + 1L else 1L
    fullv <- numeric(L); fullv[seq_along(full)] <- full
    D <- matrix(0, length(lags), k)
    for (jj in seq_along(fi)) {
      i <- fi[jj]
      others <- Reduce(poly_mul, polys[-jj], 1)
      for (l in seq_along(fac[[i]]$lags)) {
        dp <- c(numeric(fac[[i]]$lags[l]), others) * sgn
        dv <- numeric(L); dv[seq_len(min(L, length(dp)))] <- dp[seq_len(min(L, length(dp)))]
        D[, idx[[i]][l]] <- sgn * dv[lags + 1L]
      }
    }
    out[[type]] <- list(lags = lags, coef = sgn * fullv[lags + 1L], d = D, poly = fullv)
  }
  out
}

# Differencing polynomial (1 - B)^d prod_k (1 - B^s_k)^D_k as a dense vector.
ds_diff_poly <- function(d, D, period) {
  p <- 1
  for (i in seq_len(d)) p <- poly_mul(p, c(1, -1))
  for (k in seq_along(period)) for (i in seq_len(D[k])) p <- poly_mul(p, c(1, numeric(period[k] - 1L), -1))
  p
}

ds_difference <- function(x, d, D, period) {
  x <- as.numeric(x)
  for (k in seq_along(period)) if (D[k] > 0L) x <- diff(x, lag = period[k], differences = D[k])
  if (d > 0L) x <- diff(x, differences = d)
  x
}

ds_label <- function(order, seasonal, period, ar.lags = NULL, ma.lags = NULL) {
  pp <- if (!is.null(ar.lags)) paste0("[", paste(ar.lags, collapse = ","), "]") else order[1]
  qq <- if (!is.null(ma.lags)) paste0("[", paste(ma.lags, collapse = ","), "]") else order[3]
  lab <- sprintf("ARIMA(%s,%d,%s)", pp, order[2], qq)
  for (k in seq_along(period)) lab <- paste0(lab, sprintf("(%d,%d,%d)[%d]", seasonal[[k]][1], seasonal[[k]][2], seasonal[[k]][3], period[k]))
  lab
}

# Roots of each factor in its own argument u = B^period.
ds_factor_roots <- function(fac, beta, idx) {
  lapply(seq_along(fac), function(i) {
    f <- fac[[i]]; cf <- beta[idx[[i]]]
    v <- numeric(max(f$lags) / f$period + 1L); v[1L] <- 1
    v[f$lags / f$period + 1L] <- if (f$type == "ar") -cf else cf
    r <- if (length(v) > 1L && any(v[-1L] != 0)) polyroot(v) else complex(0)
    list(type = f$type, period = f$period, roots = r, min_mod = if (length(r)) min(Mod(r)) else Inf)
  })
}

transform_fwd <- function(y, transform) {
  switch(transform,
         none = as.numeric(y),
         log = { if (any(y <= 0, na.rm = TRUE)) stop("transform = \"log\" needs positive data", call. = FALSE); log(as.numeric(y)) },
         sqrt = { if (any(y < 0, na.rm = TRUE)) stop("transform = \"sqrt\" needs non-negative data", call. = FALSE); sqrt(as.numeric(y)) })
}

transform_inv <- function(z, transform) {
  switch(transform, none = z, log = exp(z), sqrt = pmax(z, 0)^2)
}

# Stationarity of the AR part, checked factor by factor in u = B^period
# (the roots of the expanded polynomial are numerically unreliable).
ds_stationary <- function(fac, beta, idx) {
  rts <- ds_factor_roots(fac, beta, idx)
  all(vapply(rts, function(r) r$type != "ar" || r$min_mod > 1, TRUE))
}
