1. ETL Vs ELT

=> ETL transforms before loading, so only clean data lands in the target. ELT loads raw data first and transforms it inside the warehouse. I used ELT: a raw Parquet layer I never modify, with transforms layered on top, so I can re-run them whenever business rules change.

- Why did you keep a raw layer in your Olist project instead of cleaning the data as it was ingested?
    =>I used ETL : I used RAW parquet layer I never modify, with transforms layer on top, So I can re run thwm where ever needed or whenever rules changes instead of re-extracting the data.


2. Put latest_per_id and your 50 GB answer into docs/interview_notes.md, so they're saved.

3. why a full refresh (replace everything) for these four, and a daily partition for orders?
=> Orders and order items are events. Each day brings new orders, and old orders don't change. So you load one day at a time (a daily partition), and re-running a day replaces only that day.

Customers, sellers, products and category names are reference data. They describe things, not events: who a customer is, what a product weighs. There's no "today's batch". The file is a full snapshot, so each load simply replaces the whole table with the latest copy. And these files are small, so replacing everything is cheap.

A simple way to remember it:

Events (orders, items): new rows keep arriving, so load by date.
Reference data (customers, products): a full list that gets replaced, so full refresh.

Why the full refresh stays safe: you delete and insert inside one transaction, so a crash never leaves the table empty or half-loaded.

In real systems, a full refresh isn't always the answer. If the customer table had 500 million rows, you'd load only the changed rows instead (an "incremental" load). Here, the files are small and static, so the simple way is right.   


4. question:why do the tests insert their own fake rows instead of relying on the real data?
Why tests insert their own fake rows

Known input, known answer. To test "a negative price is rejected", you need a row with a negative price. Your real data has none, so a test that relied on it would find nothing and prove nothing.
A test that can't fail is worthless. On your real data, the reject rules found 0 rows. A test built on that would pass whether the rule works or is completely broken. The fake bad row is what proves the check can catch something.
Repeatable. Real data changes whenever you load a new day. A fake row gives the same result every run.
Safe. The tests run inside a transaction that's rolled back, so they can't pollute or damage real data.

Interview version: "I test data quality rules with deliberately bad rows, because on clean production data the rules find nothing, and a test that can't fail proves nothing."
