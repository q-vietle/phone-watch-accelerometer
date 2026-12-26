# Data source

[WISDM smartphone and smartwatch data, UCI 507](https://archive.ics.uci.edu/dataset/507/) supply the accelerometer and gyroscope streams. The phone and watch files of subjects 1637 to 1640 appear to be exchanged. `R/11_wisdm_tables.R` corrects the labels, and `output/tables/A8_device_swap_check.csv` holds the evidence.

See R/paths.R for the exact download URL and the expected SHA-256 fingerprints, and output/logs/raw_file_checksums.csv for the verified local copies.
