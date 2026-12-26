# Step 30. Every number quoted in the README.
# Input : output/tables/*.csv (tracked, so this step needs no download)
# Output: output/readme_numbers.csv

suppressPackageStartupMessages(library(data.table))
source(file.path("R", "paths.R"))
tab <- function(name) fread(file.path(DIR_TAB, paste0(name, ".csv")))
numbers <- list()
note <- function(name, value, low = NA, high = NA, source) numbers[[length(numbers) + 1L]] <<-
  data.table(name = name, value = signif(value, 5), low = signif(as.numeric(low), 5), high = signif(as.numeric(high), 5), source = source)

check <- tab("A8_device_swap_check")
note("smallest ratio among the other 47 people", check[swapped == FALSE, min(ratio_as_labeled)], source = "A8_device_swap_check")
note("largest ratio among the other 47 people", check[swapped == FALSE, max(ratio_as_labeled)], source = "A8_device_swap_check")
note("largest ratio among the four, as labeled", check[swapped == TRUE, max(ratio_as_labeled)], source = "A8_device_swap_check")
gm <- function(v) exp(mean(log(v), na.rm = TRUE))
for (k in c(FALSE, TRUE)) for (dev in c("phone", "watch"))
  note(sprintf("movement while typing, %s file, %s", dev, if (k) "the four" else "the other 47"), gm(check[swapped == k][[paste0("typing_mad_", dev)]]), source = "A8_device_swap_check, m/s2")
for (k in c(FALSE, TRUE)) {
  who <- if (k) "the four" else "the other 47"
  note(sprintf("hand activities recorded by both files, %s", who), check[swapped == k, sum(hand_pairs)], source = "A8_device_swap_check")
  note(sprintf("hand activities with less movement in the watch file, %s", who), check[swapped == k, sum(hand_pairs_watch_below_phone)], source = "A8_device_swap_check")
}
pairs <- tab("A9_rate_pairs_by_file")
note("other people whose watch file runs at 20 Hz", pairs[file == "watch" & accel_hz == 20 & gyro_hz == 20, other_47], source = "A9_rate_pairs_by_file")
note("people of the four whose watch file runs at 50 and 25 Hz", pairs[file == "watch" & accel_hz == 50 & gyro_hz == 25, ids_1637_to_1640], source = "A9_rate_pairs_by_file")
note("other people whose phone file runs at 50 and 25 Hz", pairs[file == "phone" & accel_hz == 50 & gyro_hz == 25, other_47], source = "A9_rate_pairs_by_file")
note("single watch recordings at 100 Hz", tab("A2_sampling_rate_by_device")[device == "watch" & accel_rate_hz == 100, n_records], source = "A2_sampling_rate_by_device")

for (name in c("A4_mixed_model_device_effect", "A3c_person_level_ratio")) {
  x <- tab(name)
  for (i in seq_len(nrow(x))) note(sprintf("watch / phone ratio, %s, %s, %s", if (name == "A3c_person_level_ratio") "mean over people" else "mixed model",
    x$set_label[i], x$labels[i]), x$ratio[i], x$ratio_lo[i], x$ratio_hi[i], name)
}
model <- tab("A4_mixed_model_device_effect")
note("people in the strict filter", model[labels == "corrected" & set == "S2", n_subjects], source = "A4_mixed_model_device_effect")
m <- function(l, s) model[labels == l & set == s, ratio]
note("share of the gap between the strict filter and all recordings that the correction closes, %",
     100 * (m("corrected", "S0") - m("as labeled", "S0")) / (m("as labeled", "S2") - m("as labeled", "S0")), source = "A4_mixed_model_device_effect")
rates <- tab("A7_device_effect_by_phone_rate")
for (i in seq_len(nrow(rates))) note(sprintf("watch / phone ratio, phones at %d Hz", rates$phone_rate_hz[i]), rates$ratio[i], rates$ratio_lo[i], rates$ratio_hi[i], "A7_device_effect_by_phone_rate")
a <- tab("A3d_ratio_by_activity_all_records")
for (k in c("walking", "jogging", "stairs", "typing", "clapping")) note(paste("watch / phone ratio,", k), a[activity == k, ratio], source = "A3d_ratio_by_activity_all_records")

numbers <- rbindlist(numbers)
write_csv(numbers, file.path("output", "readme_numbers.csv"))
print(numbers[, .(name, value, low, high)], nrows = 200)
