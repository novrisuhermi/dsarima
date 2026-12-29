// dsarima: compiled core of the conditional least squares (CLS) estimator.
//
// The working (differenced, mean- and regression-adjusted) series u_t follows
//   (1 - sum_j a_j B^la_j) u_t = (1 + sum_j m_j B^lm_j) e_t,
// where the two polynomials are the expanded products of all non-seasonal and
// seasonal AR and MA factors. The residuals solve the recursion
//   e_t = u_t - sum_j a_j u_{t - la_j} - sum_j m_j e_{t - lm_j},
// with u_s = 0 for s < 0 and e_s = 0 for s < start (pre-sample values).
// start = 0 sets every pre-sample value to zero; start = largest AR lag is the
// convention of R's arima(method = "CSS").
//
// Because only the non-zero lags of the expanded polynomials enter the loops,
// the cost is O(n x number of non-zero lags) and does not grow with the
// seasonal periods themselves.

#include <Rcpp.h>
#include <R_ext/Rdynload.h>
using namespace Rcpp;

// Called from R_init_dsarima: the routines can then only be reached through
// their registered symbols, as 'Writing R Extensions' recommends.
// [[Rcpp::init]]
void dsarima_force_symbols(DllInfo* dll) {
  R_forceSymbols(dll, TRUE);
}

// [[Rcpp::export(rng = false)]]
List cls_core(const NumericVector& u, const IntegerVector& la, const NumericVector& a,
              const IntegerVector& lm, const NumericVector& m, const NumericMatrix& da,
              const NumericMatrix& dm, const NumericMatrix& du, int start, bool jacobian) {
  const int n = u.size(), na = la.size(), nm = lm.size();
  const int k = da.ncol(), r = du.ncol();
  if (start < 0) start = 0;
  NumericVector e(n);
  NumericMatrix J(jacobian ? n : 0, jacobian ? k + r : 0);
  for (int t = start; t < n; t++) {
    double s = u[t];
    for (int j = 0; j < na; j++) {
      const int tt = t - la[j];
      if (tt >= 0) s -= a[j] * u[tt];
    }
    for (int j = 0; j < nm; j++) {
      const int tt = t - lm[j];
      if (tt >= start) s -= m[j] * e[tt];
    }
    e[t] = s;
    if (jacobian) {
      // ARMA parameters: differentiate the recursion directly (exact for the
      // truncated recursion, including the pre-sample convention).
      for (int i = 0; i < k; i++) {
        double g = 0.0;
        for (int j = 0; j < na; j++) {
          const int tt = t - la[j];
          if (tt >= 0) g -= da(j, i) * u[tt];
        }
        for (int j = 0; j < nm; j++) {
          const int tt = t - lm[j];
          if (tt >= start) g -= dm(j, i) * e[tt] + m[j] * J(tt, i);
        }
        J(t, i) = g;
      }
      // Mean and regression parameters enter through u_t.
      for (int i = 0; i < r; i++) {
        double g = du(t, i);
        for (int j = 0; j < na; j++) {
          const int tt = t - la[j];
          if (tt >= 0) g -= a[j] * du(tt, i);
        }
        for (int j = 0; j < nm; j++) {
          const int tt = t - lm[j];
          if (tt >= start) g -= m[j] * J(tt, k + i);
        }
        J(t, k + i) = g;
      }
    }
    if ((t & 8191) == 0) Rcpp::checkUserInterrupt();
  }
  return List::create(_["resid"] = e, _["jacobian"] = J);
}

// ARMA filter: x_t = sum_j a_j x_{t - la_j} + e_t + sum_j m_j e_{t - lm_j},
// with zero pre-sample values. Used for simulation.
// [[Rcpp::export(rng = false)]]
NumericVector arma_filter(const NumericVector& e, const IntegerVector& la, const NumericVector& a,
                          const IntegerVector& lm, const NumericVector& m) {
  const int n = e.size(), na = la.size(), nm = lm.size();
  NumericVector x(n);
  for (int t = 0; t < n; t++) {
    double s = e[t];
    for (int j = 0; j < na; j++) {
      const int tt = t - la[j];
      if (tt >= 0) s += a[j] * x[tt];
    }
    for (int j = 0; j < nm; j++) {
      const int tt = t - lm[j];
      if (tt >= 0) s += m[j] * e[tt];
    }
    x[t] = s;
    if ((t & 8191) == 0) Rcpp::checkUserInterrupt();
  }
  return x;
}

// Forecast recursion for the working series: u has length n0 + h, the last h
// values are filled with sum_j a_j u_{t - la_j} + sum_j m_j e_{t - lm_j}, where
// e has length n0 (future shocks are zero).
// [[Rcpp::export(rng = false)]]
NumericVector arma_forecast(NumericVector u, const NumericVector& e, int n0, const IntegerVector& la,
                            const NumericVector& a, const IntegerVector& lm, const NumericVector& m) {
  const int n = u.size(), na = la.size(), nm = lm.size();
  for (int t = n0; t < n; t++) {
    double s = 0.0;
    for (int j = 0; j < na; j++) {
      const int tt = t - la[j];
      if (tt >= 0) s += a[j] * u[tt];
    }
    for (int j = 0; j < nm; j++) {
      const int tt = t - lm[j];
      if (tt >= 0 && tt < n0) s += m[j] * e[tt];
    }
    u[t] = s;
  }
  return u;
}
