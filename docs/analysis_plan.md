# Analysis plan

Date written: 2026-12-20. The plan was committed together with the first results, so the commit history cannot show that it came first.

**What had been seen when this plan was fixed.**
The dataset description had been read.
No WISDM sensor file had been opened.
No validity proportion, device difference or model estimate had been computed.

Anything changed after this point is listed in the section "Deviations from the plan" at the end.

---

## Sensor sessions (WISDM 2019, real data)

### Units

| Term | Definition |
|---|---|
| Subject | One of the 51 participants (source IDs 1600 to 1650). |
| Session | One subject performing one activity code. The protocol plans 51 x 18 = 918 sessions of 3 minutes. |
| Device | Smartphone (in pocket) or smartwatch (dominant wrist). |
| Stream | One sensor (accelerometer or gyroscope) on one device in one session. Up to 4 streams per session. |
| Device record | One device in one session. Its validity is judged on its accelerometer stream. |

Protocol values used for the thresholds: 180 s per session, nominal 20 Hz (50 ms between samples), so 3,600 samples and 36 five-second epochs per stream.

### Stream processing

1. Timestamps are treated as nanoseconds, as in the documented example. Rows are sorted by timestamp within a stream.
2. Rows that repeat an earlier row exactly (same timestamp and same x, y, z) are counted and removed.
3. Epochs are 5 s long and start at the first timestamp of the stream.
4. An epoch is **complete** if it holds 80 to 120 samples (80% to 120% of the nominal 100).

### Valid device record (all criteria must hold for the accelerometer stream)

| Code | Criterion | Threshold |
|---|---|---|
| C1 | Minimum duration | At least 30 complete epochs (150 s of usable data, 5/6 of the protocol). |
| C2 | Coverage | Complete epochs / epochs spanned from first to last sample >= 0.90. |
| C3 | Sampling rate | Median interval between consecutive samples within 50 ms +/- 10% (45 to 55 ms). |
| C4 | Signal plausibility | Median vector magnitude within 9.81 m/s^2 +/- 30% (6.87 to 12.75), and the magnitude is not constant (SD > 0). |

C4 stands in for a wear check. A supervised 3-minute task has no non-wear periods to detect, so the check asks only whether the stream looks like a working accelerometer under gravity.

A device record with no rows at all is **missing**.
Gyroscope streams get the same C1 to C3 checks. They are reported but are not required for the primary outcome.

### Outcome

Mean amplitude deviation (MAD) of the accelerometer vector magnitude r = sqrt(x^2 + y^2 + z^2).
In each 5-s epoch that holds at least 20 samples, MAD = mean(|r - mean(r)|).
The stream summary is the mean of the epoch MADs, in m/s^2.
The outcome is computed the same way for valid and invalid records, so the sensitivity analysis changes only which records are included.
Models use the natural log of MAD.

### Device difference

For sessions in which both device records are valid: d = log(MAD watch) - log(MAD phone).
Report the geometric mean ratio exp(mean d) and the 95% limits of agreement exp(mean d +/- 1.96 SD d), overall and by activity group.
Activity groups follow the dataset description: non-hand-oriented (walking, jogging, stairs, standing, kicking), hand-oriented general (dribbling, catch, typing, writing, clapping, brushing teeth, folding clothes), hand-oriented eating (pasta, soup, sandwich, chips, drinking).
Sitting is not assigned in the description. It is placed in the non-hand-oriented group.

### Mixed models (lme4, REML)

- M1: `log(MAD) ~ device + activity + (1 | subject) + (1 | subject:activity)`.
  The device coefficient is the mean log ratio watch / phone averaged over the 18 activities.
- M2: `log(MAD) ~ activity + activity_group:device + (1 | subject) + (1 | subject:activity)`.
  It gives one device effect per activity group.

The session random intercept is identified because a session has two device records.
95% intervals are Wald intervals from the model standard errors.

### Sensitivity to dropping records

| Set | Records included |
|---|---|
| S0 | Every device record that has an outcome. No validity filter. |
| S1 | Valid device records only. A session may keep one device. |
| S2 | Sessions in which both device records are valid (complete pairs). |
| S3 | As S2, and both gyroscope streams also pass C1 to C3. |

For each set: number of records, sessions and subjects; the M1 device coefficient with its interval; the M2 group effects; the three variance components.
The device estimate is called **sensitive** if the S2 estimate falls outside the S0 95% interval, or if a variance component changes by more than 25% from S0 to S2.

### Designed-missingness stress test (secondary)

Start from S2. Delete 20% of watch records on average under three mechanisms, 200 replicates each, fixed seed:

- MCAR: every watch record has the same deletion probability.
- MAR: deletion probability depends on the phone value of the same session (lower phone MAD, more deletion; logit slope -1.5 per SD of log MAD).
- MNAR: deletion probability depends on the watch value itself (same slope).

Refit M1 on (i) all remaining records and (ii) complete pairs only.
Report the mean change in the device coefficient relative to the S2 fit, with its Monte Carlo standard error.

---

## Tests

- Session validity on hand-made streams: a clean 180 s stream passes; streams that are too short, have dropped samples, have a long gap, run at the wrong rate, or are flat fail on the intended criterion; boundary cases at the thresholds.

---

## Deviations from the plan

The analysis differs from the plan as follows:

- The device labels of subjects 1637 to 1640 are corrected. The planned analysis with the original labels is kept in the tables.
- Three analyses were added after seeing the results: validity judged at each device's own sampling rate, the ratio by phone sampling rate, and the ratio per person.
