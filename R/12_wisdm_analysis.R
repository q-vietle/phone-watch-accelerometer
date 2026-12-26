# Step 12. Evidence for the exchanged files, the watch to phone ratio and its sensitivity to the quality filter.
# Input : data/derived/wisdm/{device_records,stream_summary}.csv
# Output: output/tables/A*.csv
# Definitions and thresholds: docs/methods.md.
# The main results use corrected device labels for subjects 1637 to 1640. Tables A3c and A4 repeat the analysis with
# the labels of the source files (labels = "as labeled").

suppressPackageStartupMessages({
  library(data.table)
  library(lme4)
})
source(file.path("R", "paths.R"))
source(file.path("R", "fn_sensor.R"))

rec  <- fread(file.path(DIR_WISDM, "device_records.csv"))
acts <- wisdm_activities()

# ---------------------------------------------------------------------------
# A1, A2. Records that pass each quality criterion, and the sampling rate, by device
# ---------------------------------------------------------------------------
a1 <- rec[, .(
  planned          = .N,
  missing          = sum(!accel_present),
  present          = sum(accel_present),
  pass_c1_duration = sum(c1_duration, na.rm = TRUE),
  pass_c2_coverage = sum(c2_coverage, na.rm = TRUE),
  pass_c3_rate     = sum(c3_rate, na.rm = TRUE),
  pass_c4_signal   = sum(c4_signal, na.rm = TRUE),
  valid            = sum(record_status == "valid"),
  valid_own_rate   = sum(accel_valid_own_rate)
), by = device]
write_csv(a1, file.path(DIR_TAB, "A1_validity_by_device.csv"))

a2 <- rec[accel_present == TRUE, .(
  n_records = .N, n_subjects = uniqueN(subject_id), n_valid = sum(record_status == "valid"),
  median_samples = as.numeric(median(accel_n)), n_fully_duplicated = sum(accel_n_dup_rows >= accel_n)
), by = .(device, accel_rate_hz)][order(device, accel_rate_hz)]
write_csv(a2, file.path(DIR_TAB, "A2_sampling_rate_by_device.csv"))

# ---------------------------------------------------------------------------
# Analysis data and inclusion sets
# ---------------------------------------------------------------------------
dat <- rec[accel_present == TRUE & !is.na(log_mad)]
dat[, subject := factor(subject_id)]
dat[, device := factor(device, levels = c("phone", "watch"))]
dat[, activity := factor(activity, levels = acts$activity)]

complete_pairs <- function(d) d[, if (.N == 2L) .SD, by = session_id]
make_sets <- function(d) list(
  S0 = d,
  S2 = complete_pairs(d[record_status == "valid"]),
  P1 = complete_pairs(d[accel_valid_own_rate == TRUE])
)
label_sets <- list(corrected = make_sets(dat),
                   `as labeled` = make_sets(copy(dat)[, device := factor(device_as_labeled, levels = c("phone", "watch"))]))
set_labels <- c(
  S0 = "all recordings",
  S2 = "strict filter, both devices at 20 Hz",
  P1 = "filter at each device's own rate"
)

# ---------------------------------------------------------------------------
# A3c, A3d. Ratio per person, then the mean over people with a t interval, and ratio per activity
# ---------------------------------------------------------------------------
paired_diff <- function(d) {
  w <- dcast(d, session_id + subject_id + activity + activity_group ~ device, value.var = "log_mad")
  w[, d := watch - phone]
  w[]
}
person_ratio <- function(d) {
  p <- paired_diff(complete_pairs(d))[, .(d = mean(d)), by = subject_id]
  h <- qt(0.975, nrow(p) - 1) * sd(p$d) / sqrt(nrow(p))
  p[, .(n_people = .N, ratio = exp(mean(d)), ratio_lo = exp(mean(d) - h), ratio_hi = exp(mean(d) + h),
        smallest = exp(min(d)), largest = exp(max(d)))]
}
a3c <- rbindlist(lapply(names(label_sets), function(l) rbindlist(lapply(names(set_labels), function(s)
  cbind(data.table(labels = l, set = s, set_label = set_labels[[s]]), person_ratio(label_sets[[l]][[s]]))))))
write_csv(a3c, file.path(DIR_TAB, "A3c_person_level_ratio.csv"))

a3d <- paired_diff(complete_pairs(dat))[, .(ratio = exp(mean(d)), people = .N), by = .(activity, activity_group)]
write_csv(a3d[order(ratio)], file.path(DIR_TAB, "A3d_ratio_by_activity_all_records.csv"))

# ---------------------------------------------------------------------------
# A8. Evidence for the exchanged files, one row per person. Labels are those of the source files.
# ---------------------------------------------------------------------------
as_labeled <- paired_diff(complete_pairs(label_sets$`as labeled`$S0))
a8 <- dat[, .(typing_mad = mad[activity == "typing"][1L], walking_mad = mad[activity == "walking"][1L],
              accel_rate_hz = as.numeric(median(accel_rate_hz))), by = .(subject_id, device_as_labeled)]
gyro_rate <- rec[!is.na(gyro_median_interval_ms), .(gyro_rate_hz = round(1000 / median(gyro_median_interval_ms))), by = .(subject_id, device_as_labeled)]
a8 <- merge(a8, gyro_rate, by = c("subject_id", "device_as_labeled"), all.x = TRUE)
a8 <- dcast(a8, subject_id ~ device_as_labeled, value.var = c("typing_mad", "walking_mad", "accel_rate_hz", "gyro_rate_hz"))
a8 <- merge(a8, as_labeled[, .(ratio_as_labeled = exp(mean(d))), by = subject_id], by = "subject_id")
a8 <- merge(a8, as_labeled[activity_group != "non-hand", .(hand_pairs = .N, hand_pairs_watch_below_phone = sum(d < 0)), by = subject_id], by = "subject_id")
a8[, swapped := subject_id %in% SWAPPED_SUBJECTS]
write_csv(a8, file.path(DIR_TAB, "A8_device_swap_check.csv"))

# A9. Pairs of accelerometer and gyroscope rates, by file label.
rates <- rbind(a8[, .(file = "phone", accel_hz = accel_rate_hz_phone, gyro_hz = gyro_rate_hz_phone, swapped)],
               a8[, .(file = "watch", accel_hz = accel_rate_hz_watch, gyro_hz = gyro_rate_hz_watch, swapped)])
a9 <- rates[, .(other_47 = sum(!swapped), ids_1637_to_1640 = sum(swapped)), by = .(file, accel_hz, gyro_hz)]
write_csv(a9[order(file, accel_hz, gyro_hz)], file.path(DIR_TAB, "A9_rate_pairs_by_file.csv"))

# ---------------------------------------------------------------------------
# A4, A7. Mixed models. The watch effect may vary between people.
# ---------------------------------------------------------------------------
fit_ratio <- function(d) {
  d <- droplevels(copy(d))
  d[, watch := as.integer(device == "watch")]
  # A person or watch variance estimated at zero gives a "singular" message; the column `singular` reports it.
  m <- suppressMessages(lmer(log_mad ~ watch + activity + (1 + watch || subject), data = d, REML = TRUE))
  s <- coef(summary(m))["watch", ]
  data.table(n_records = nrow(d), n_sessions = uniqueN(d$session_id), n_subjects = uniqueN(d$subject_id),
             estimate = s[["Estimate"]], se = s[["Std. Error"]], ratio = exp(s[["Estimate"]]),
             ratio_lo = exp(s[["Estimate"]] - qnorm(0.975) * s[["Std. Error"]]),
             ratio_hi = exp(s[["Estimate"]] + qnorm(0.975) * s[["Std. Error"]]), singular = isSingular(m))
}
a4 <- rbindlist(lapply(names(label_sets), function(l) rbindlist(lapply(names(set_labels), function(s)
  cbind(data.table(labels = l, set = s, set_label = set_labels[[s]]), fit_ratio(label_sets[[l]][[s]]))))))
write_csv(a4, file.path(DIR_TAB, "A4_mixed_model_device_effect.csv"))

p1 <- label_sets$corrected$P1
p1 <- merge(p1, dat[device == "phone", .(session_id, phone_rate_hz = accel_rate_hz)], by = "session_id")
a7 <- rbindlist(lapply(sort(unique(p1$phone_rate_hz)), function(hz) {
  d <- p1[phone_rate_hz == hz]
  if (uniqueN(d$subject_id) < 5L) return(NULL)
  cbind(data.table(phone_rate_hz = hz), fit_ratio(d))
}))
write_csv(a7, file.path(DIR_TAB, "A7_device_effect_by_phone_rate.csv"))
say("[wisdm] analysis tables written")
