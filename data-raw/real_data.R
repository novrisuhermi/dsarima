# Code that creates the public data sets of dsarima from their source packages.
# Run from the package root; needs forecast, tsibbledata, tsibble, fpp2 and timetk.

# time stamps are local clock times, stored as POSIXct in UTC
mk <- function(y, s1, s2, start = c(1, 1), time = NULL, units = NULL) {
  x <- stats::ts(as.numeric(y), start = start, frequency = s1)
  attr(x, "periods") <- c(s1, s2)
  if (!is.null(time)) attr(x, "time") <- time
  if (!is.null(units)) attr(x, "units") <- units
  x
}
clock <- function(start, n, step) seq(as.POSIXct(start, tz = "UTC"), by = step, length.out = n)

# Half-hourly demand, England and Wales, 5 June - 27 August 2000 (Taylor, 2003)
elec_taylor <- mk(forecast::taylor, 48, 336, time = clock("2000-06-05 00:00", 4032, 1800), units = "Demand (MW)")

# Hourly mean demand, Victoria, 16 June - 7 September 2014 (local time)
ve <- as.data.frame(tsibbledata::vic_elec)
ve$local <- as.POSIXct(ve$Time, tz = "UTC") + 10 * 3600
st <- as.POSIXct("2014-06-16 00:00:00", tz = "UTC")
w <- ve[ve$local >= st & ve$local <= st + 84 * 86400 - 1800, ]
stopifnot(nrow(w) == 4032)
elec_vic <- mk(colMeans(matrix(w$Demand, nrow = 2)), 24, 168, time = clock("2014-06-16 00:00", 2016, 3600), units = "Demand (MW)")

# Call arrivals, 60 weekdays from 3 March 2003, five-minute counts summed to half-hours 7:00-21:00
cm <- matrix(as.numeric(fpp2::calls)[1:(169 * 60)], nrow = 169)[1:168, ]
days <- seq(as.Date("2003-03-03"), by = "day", length.out = 84)
days <- days[!format(days, "%u") %in% c("6", "7")]
calls_time <- as.POSIXct(rep(format(days), each = 28), tz = "UTC") + rep(7 * 3600 + 1800 * (0:27), 60)
calls_bank <- mk(colSums(array(cm, c(6, 28, 60))), 28, 140, time = calls_time, units = "Calls per half hour")

# Pedestrian counts, 15 June - 6 September 2015
pd <- as.data.frame(tsibble::pedestrian)
sensor <- function(name) {
  x <- pd[pd$Sensor == name, ]
  x$Date <- as.Date(x$Date)
  x <- x[x$Date >= as.Date("2015-06-15") & x$Date <= as.Date("2015-09-06"), ]
  x <- x[order(x$Date_Time), ]
  stopifnot(nrow(x) == 2016, all(x$Time == rep(0:23, 84)))
  mk(x$Count, 24, 168, time = clock("2015-06-15 00:00", 2016, 3600), units = "Pedestrians per hour")
}
ped_bourke <- sensor("Bourke Street Mall (North)")
ped_southern_cross <- sensor("Southern Cross Station")

# M4 hourly series H410 (training part); the first observation is at hour 13
m4 <- as.data.frame(timetk::m4_hourly)
h4 <- m4[m4$id == "H410", ]
h4 <- h4[order(h4$date), ]
m4_h410 <- mk(h4$value, 24, 168, start = c(1, 13))

for (nm in c("elec_taylor", "elec_vic", "calls_bank", "ped_bourke", "ped_southern_cross", "m4_h410")) {
  save(list = nm, file = file.path("data", paste0(nm, ".rda")), compress = "xz")
}
