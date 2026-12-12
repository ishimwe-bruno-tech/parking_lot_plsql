# Synthetic CSV

synthetic_parking_sessions.csv is SYNTHETIC demonstration data: 600 invented parking sessions (2026-10-01 to 2026-12-11, three SYNTHETIC lots, SYN- plates, CAR, MOTORCYCLE and TRUCK) with fees computed by the same rule as n_calc_fee and the demonstration tariffs from database/dml/90_synthetic_demo_data.sql. Every row has synthetic = Y.

It is NOT the City of Austin dataset and is deliberately kept out of data/raw/, which is reserved for the unchanged official download. Never present it as source data. It is not loaded into the database: the procedures stamp sessions with the current time, so historical rows cannot be loaded through pkg_parking. Its use is for charts, load-script practice and demonstrations, always labelled synthetic.
