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
# Exchanged device files: only subjects 1637 to 1640 are relabeled. Over all records, filtered or not, every watch then
# has a median rate of 20 Hz, and with the labels of the source files exactly these four do not.
r <- fread(file.path(DIR_WISDM,"device_records.csv"))
watch_rate <- function(label) r[r[[label]]=="watch" & accel_present==TRUE,.(hz=median(accel_rate_hz)),by=subject_id]
stopifnot(setequal(r[device!=device_as_labeled,unique(subject_id)],1637:1640),
          all(watch_rate("device")$hz==20),
          setequal(watch_rate("device_as_labeled")[hz!=20,subject_id],1637:1640),
          identical(swap_device(c(1636,1637),c("phone","phone")),c("phone","watch")))
m <- fread(file.path(DIR_TAB,"A4_mixed_model_device_effect.csv"))[set=="S2"]
stopifnot(nrow(m)==2L,abs(diff(m$ratio))<1e-6)          # the strict filter drops the four subjects under either label
cat("PASS: sensor validity, device label and strict filter checks\n")
