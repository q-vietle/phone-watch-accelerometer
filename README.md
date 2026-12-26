# Four people with exchanged phone and watch files

In a public dataset used to train activity recognition models, the phone and watch recordings of four of the 51 people appear to be exchanged. The file labeled "phone" moves when they type, and the file labeled "watch" lies still. Correcting the labels raises the average watch-to-phone ratio of movement from 4.0 to 5.1.

## Data

[WISDM 2019](https://archive.ics.uci.edu/dataset/507/) holds accelerometer and gyroscope recordings of 51 people. Each did 18 activities of about 3 minutes with a phone in the trouser pocket and a watch on the wrist. The raw files have 15.6 million rows. 1,822 of the 1,836 planned accelerometer recordings are present.

## Methods

- **Movement:** mean amplitude deviation of acceleration in 5-second windows, averaged over each recording.
- **Search for exchanged files:** the ratio of watch to phone for each person, activities that move the hand and not the pocket, and the sampling rates of both sensors.
- **Effect of the correction:** a linear mixed model of log movement, adjusted for activity, in which the watch effect may vary between people. It is fitted with the original and the corrected labels, with and without a strict quality filter.

Definitions and thresholds are in [methods](docs/methods.md).

## Results

### How the exchange shows

For 47 people the ratio of watch to phone is between 2.9 and 9.4. For the other four it is below 0.4, and their IDs are consecutive: 1637 to 1640.

<p align="center"><img src="output/figures/people.png" width="740" alt="Watch to phone ratio for 51 people with files as labeled. 47 are between 2.9 and 9.4, four are below 0.4"></p>

Typing offers a test, since it moves the wrist and leaves the pocket still.

<p align="center"><img src="output/figures/typing.png" width="740" alt="Movement in the phone file against movement in the watch file while typing and walking. Four people sit in the mirrored position"></p>

The other hand activities agree. The sampling rates are separate evidence, because they do not depend on how a person moves:

| | Other 47 people | IDs 1637 to 1640 |
|---|---:|---:|
| Movement while typing, file labeled phone (m/s²) | 0.03 | 0.34 |
| Movement while typing, file labeled watch (m/s²) | 0.36 | 0.03 |
| Hand activities with less movement in the watch file | 3 of 559 | 46 of 46 |
| Accelerometer and gyroscope rate, file labeled watch | 20 and 20 Hz for all | 50 and 25 Hz for all |

Rates are medians per person. Seven single watch recordings run at 100 Hz. The pair of 50 and 25 Hz also occurs in the phone files of eight other people and in no other watch file. After the labels are exchanged back, all 51 watches have a median rate of 20 Hz.

The data description does not mention an exchange. [Burns and Whyne (2020)](https://arxiv.org/abs/2001.05517) exclude the same four people for absent or duplicated readings.

**If you use the raw files of this dataset:** exchange the phone and watch labels of subjects 1637, 1638, 1639 and 1640, or leave these four people out. In this repository [`R/11_wisdm_tables.R`](R/11_wisdm_tables.R) makes the correction.

### What the correction changes

Ratio of watch to phone with 95% interval:

| Recordings kept | Files as labeled | Corrected |
|---|---:|---:|
| All recordings, 51 people | 4.0 (3.2 to 5.0) | 5.1 (4.7 to 5.4) |
| Strict quality filter, 29 people | 6.5 (5.9 to 7.1) | 6.5 (5.9 to 7.1) |

Four exchanged people lower the average and more than double the width of its interval. The strict filter requires 20 Hz from both devices, so it drops the four under either label. The correction closes about 40% of the gap between the rows. The rest goes with the phone: the ratio is 6.5 for phones at 20 Hz, 4.9 at 25 Hz and 4.5 at 50 Hz.

A single conversion factor would still be misleading, because the ratio depends on the activity:

<p align="center"><img src="output/figures/activities.png" width="740" alt="Watch to phone ratio by activity. Near one for walking, jogging and stairs, 11 for typing and 30 for clapping"></p>

### Limitations

The exchange of files is inferred from the recordings, and the data authors have not confirmed it. Only the raw files were checked, not the transformed features that come with the dataset. The phone models are not identified for each person, so the effect of the sampling rate cannot be separated from the effect of the phone.

## Reproduce

R 4.5 with data.table, lme4, ggplot2 and digest. Step 00 downloads about 310 MB and checks the file hashes. Steps 11 to 40 run from tracked files alone. The numbers in the results are collected in [`output/readme_numbers.csv`](output/readme_numbers.csv).

```sh
for step in 00_fetch_data 10_wisdm_reduce 11_wisdm_tables 12_wisdm_analysis 20_checks 30_numbers 40_figures; do
  Rscript R/$step.R
done
```

[Evidence for each person](output/tables/A8_device_swap_check.csv) · [Sampling rates](output/tables/A9_rate_pairs_by_file.csv) · [Mixed models](output/tables/A4_mixed_model_device_effect.csv) · [Data source](data/SOURCES.md)
