suppressPackageStartupMessages(library(data.table))
source("R/paths.R")
source("R/fn_sensor.R")
sensor <- function(i=0:3599,ms=50,flat=FALSE) {
  apply_validity(summarise_stream(i*ms*1e6,sin(i)*(!flat),i*0,9.81+i*0))
}
stopifnot(sensor()$valid,sensor(0:2999)$valid,!sensor(0:2899)$c1_duration,
          !sensor(seq(0,3599,2))$c2_coverage,!sensor(c(0:1599,2200:3599))$c2_coverage,
          !sensor(ms=60)$c3_rate,!sensor(flat=TRUE)$c4_signal)
for(ms in c(45,55)) stopifnot(apply_validity(sensor()[,":="(median_interval_ms=ms,coverage=.90)])$valid)
# Exchanged device files: only subjects 1637 to 1640 are relabeled, and afterwards every watch records at 20 Hz.
r <- fread(file.path(DIR_WISDM,"device_records.csv"))
stopifnot(setequal(r[device!=device_as_labeled,unique(subject_id)],1637:1640),
          r[device=="watch" & accel_present==TRUE & accel_valid==TRUE,all(accel_rate_hz==20)],
          identical(swap_device(c(1636,1637),c("phone","phone")),c("phone","watch")))
m <- fread(file.path(DIR_TAB,"A4_mixed_model_device_effect.csv"))[model=="M1" & set=="S2"]
stopifnot(diff(m$ratio)<1e-6)          # the strict filter drops the four subjects under either label
cat("PASS: sensor validity, device label and strict filter checks\n")
