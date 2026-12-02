1. ETL Vs ELT

=> ETL transforms before loading, so only clean data lands in the target. ELT loads raw data first and transforms it inside the warehouse. I used ELT: a raw Parquet layer I never modify, with transforms layered on top, so I can re-run them whenever business rules change.

- Why did you keep a raw layer in your Olist project instead of cleaning the data as it was ingested?
    =>I used ETL : I used RAW parquet layer I never modify, with transforms layer on top, So I can re run thwm where ever needed or whenever rules changes instead of re-extracting the data.


2. Put latest_per_id and your 50 GB answer into docs/interview_notes.md, so they're saved.

    