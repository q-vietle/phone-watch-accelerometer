# Methods

## Units

| Term | Definition |
|---|---|
| Person | One of the 51 participants, IDs 1600 to 1650. |
| Session | One person doing one activity for about 3 minutes. The design has 51 x 18 = 918 sessions. |
| Stream | One sensor (accelerometer or gyroscope) of one device in one session. |
| Record | One device in one session, judged on its accelerometer stream. |

## Stream processing

1. Timestamps are read as nanoseconds. Rows are sorted by timestamp within a stream.
2. Rows that repeat an earlier row exactly (same timestamp and same x, y, z) are counted and removed.
3. Epochs are 5 s long and start at the first timestamp of the stream.
4. The sampling rate of a stream is 1000 divided by the median interval between samples in milliseconds.

## Movement

The measure is the mean amplitude deviation (MAD) of the acceleration magnitude r = sqrt(x² + y² + z²). In each epoch with at least 20 samples, MAD = mean(|r - mean(r)|). A record gets the mean over its epochs, in m/s². Models use log(MAD), so a difference between watch and phone is a ratio.

## Quality filters

The strict filter keeps a session when both accelerometer records meet all four criteria:

| Code | Criterion | Threshold |
|---|---|---|
| C1 | Duration | At least 30 complete epochs (150 s). An epoch is complete with 80 to 120 samples, 100 being expected at 20 Hz. |
| C2 | Coverage | Complete epochs make up at least 90% of the epochs from first to last sample. |
| C3 | Sampling rate | Median interval of 45 to 55 ms, so about 20 Hz. |
| C4 | Signal | Median magnitude within 30% of gravity (9.81 m/s²), and not constant. |

The alternative filter drops C3 and judges complete epochs against the device's own sampling rate. The comparison by phone sampling rate uses this filter.

## Exchanged files

Four kinds of evidence are computed with the labels of the source files: the ratio of watch to phone per person, the movement while typing, the number of hand activities in which the watch file moves less than the phone file, and the pair of accelerometer and gyroscope rates of each file. The correction exchanges the phone and watch labels of subjects 1637 to 1640. `device_as_labeled` keeps the original label.

## Watch to phone ratio

- **Mixed model:** `log(MAD) ~ watch + activity + (1 + watch || person)`, fitted by REML with lme4. The watch effect may vary between people. Its 95% interval is a Wald interval.
- **Per person:** the mean log ratio of each person, then the mean over people with a t interval. It is a check on the model and gives nearly the same result for all recordings.
- **Per activity:** the geometric mean ratio over the people with both records.

## Checks

`R/20_checks.R` tests the quality criteria on streams made by hand, including streams that are too short, have gaps, run at the wrong rate or are flat. It also confirms, over all records and not only the filtered ones, that exactly four people have a watch file with a median rate other than 20 Hz, and that none do after the correction.
