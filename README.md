# Four people with exchanged phone and watch files

In a public dataset used to train activity recognition models, the phone and watch recordings of four of the 51 people appear to be exchanged. The file labeled "phone" moves when they type, and the file labeled "watch" lies still. Correcting the labels raises the average watch-to-phone ratio of movement from 4.0 to 5.1.

The dataset is [WISDM 2019](https://archive.ics.uci.edu/dataset/507/): 51 people did 18 activities with a phone in the trouser pocket and a watch on the wrist. Methods: signal quality checks, mean amplitude deviation, linear mixed models, a sensitivity analysis. R.

## How the exchange shows

Movement is measured as the mean amplitude deviation of acceleration, and each person gets a ratio of watch to phone. For 47 people the ratio is between 2.9 and 9.4. For the other four it is below 0.4, and their IDs are consecutive: 1637 to 1640.

<p align="center"><img src="output/figures/people.png" width="740" alt="Watch to phone ratio for 51 people with files as labeled. 47 are between 2.9 and 9.4, four are below 0.4"></p>

Typing offers a test, since it moves the wrist and leaves the pocket still.

<p align="center"><img src="output/figures/typing.png" width="740" alt="Movement in the phone file against movement in the watch file while typing and walking. Four people sit in the mirrored position"></p>

The sampling rate is separate evidence, because it does not depend on how a person moves:

| | Other 47 people | IDs 1637 to 1640 |
|---|---:|---:|
| Movement while typing, file labeled phone (m/s²) | 0.03 | 0.34 |
| Movement while typing, file labeled watch (m/s²) | 0.36 | 0.03 |
| Median sampling rate, file labeled watch | 20 Hz for all | 50 Hz for all |

The "phone" files of the four run at 20 Hz, the rate of every other watch. After the labels are exchanged back, all 51 watches have a median rate of 20 Hz. The values for each person are in [one table](output/tables/A8_device_swap_check.csv).

The data description does not mention an exchange. [Burns and Whyne (2020)](https://arxiv.org/abs/2001.05517) exclude the same four people for absent or duplicated readings.

**If you use the raw files of this dataset:** exchange the phone and watch labels of subjects 1637, 1638, 1639 and 1640, or leave these four people out. In this repository [`R/11_wisdm_tables.R`](R/11_wisdm_tables.R) makes the correction.

## What the correction changes

The original labels are kept as a sensitivity analysis. These ratios come from a mixed model adjusted for activity:

| Recordings kept | Files as labeled | Corrected |
|---|---:|---:|
| All recordings, 51 people | 4.0 (3.7 to 4.4) | 5.1 (4.7 to 5.4) |
| Strict quality filter, 29 people | 6.5 (5.9 to 7.1) | 6.5 (5.9 to 7.1) |

The filter requires 20 Hz from both devices, so it drops the four people under either label. The correction closes about 40% of the gap between the rows. The rest goes with the phone: the ratio is 6.5 for phones at 20 Hz, 4.9 at 25 Hz and 4.5 at 50 Hz. The phone models differ too, so the sampling rate may not be the cause.

A single conversion factor would still be misleading, because the ratio depends on the activity:

<p align="center"><img src="output/figures/activities.png" width="740" alt="Watch to phone ratio by activity. Near one for walking, jogging and stairs, 11 for typing and 30 for clapping"></p>

## Limitations

The exchange of files is inferred from the recordings, and the data authors have not confirmed it. Only the raw files were checked, not the transformed features that come with the dataset. The phone models are not identified for each person, so the effect of the sampling rate cannot be separated from the effect of the phone.

## Deviations from the plan

The [plan](docs/analysis_plan.md) was committed together with the first results, so the commit history cannot show that it came first. The analysis differs from it as follows:

- The device labels of subjects 1637 to 1640 are corrected. The planned analysis with the original labels is kept in the tables.
- Three analyses were added after seeing the results: validity judged at each device's own sampling rate, the ratio by phone sampling rate, and the ratio per person.

## Reproduce

R 4.5 with data.table, lme4, ggplot2 and digest. Step 00 downloads about 310 MB and checks the file hashes. Step 30 rebuilds the figures on this page and [`output/readme_numbers.csv`](output/readme_numbers.csv) from tracked files alone.

```sh
for step in 00_fetch_data 10_wisdm_reduce 11_wisdm_tables 12_wisdm_analysis 20_checks 30_readme; do
  Rscript R/$step.R
done
```

[Evidence for the exchanged files](output/tables/A8_device_swap_check.csv) · [Mixed models](output/tables/A4_mixed_model_device_effect.csv) · [Data source](data/SOURCES.md)

This analysis was part of [athlete-exposure-injury](https://github.com/q-vietle/athlete-exposure-injury) until December 26, 2026. Its earlier commits are there.
