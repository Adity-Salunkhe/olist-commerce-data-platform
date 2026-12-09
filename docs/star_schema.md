That's the definition, and it's right. It's also nearly word for word what I wrote, so rewrite it in your own words in your notes. An interviewer will notice a memorised line, and you'll recall your own wording more easily.

You haven't answered the scenario yet, so here is a small hint.

The job crashes after 600 rows, so the table already holds those 600. You re-run it with plain INSERT, and it loads all 1,000 again. The table now holds 1,600 rows, and the first 600 appear twice. Every total, count and report built on it is now wrong, and nothing raised an error.

Your turn: there are three standard ways to prevent that. Name any one, in your own words, and say why it works. Here are hints for each:

Upsert: INSERT ... ON CONFLICT (key) DO UPDATE. What happens when a row with that key already exists?
Transaction: wrap the whole load in one transaction. What happens to the 600 rows when it crashes before the commit?
Overwrite the partition: delete that day's rows, then insert. What does the table look like after a re-run?

One method is enough. "Not sure" is fine, and I'll explain it with a tiny example.

Upsert: INSERT ... ON CONFLICT (key) DO UPDATE. What happens when a row with that key already exists?

That line is the hint I gave you, not your answer. I'll answer it so we can move on.

When a row with that key already exists, an upsert updates that existing row instead of inserting a new one. If the key doesn't exist yet, it inserts. So after the crash at row 600, re-running the whole job gives you:

rows 1 to 600: key already exists, so they're updated, with no duplicates
rows 601 to 1,000: new keys, so they're inserted

The table ends with exactly 1,000 rows, however many times you re-run it. That's what makes the job idempotent.

One requirement: the table needs a unique key (a primary key or unique constraint) on the column in ON CONFLICT (...). Without one, Postgres can't tell which rows count as "the same", and the upsert won't work. For Olist order items, that key is (order_id, order_item_id). You'll build exactly this tomorrow on Day 2.

Your turn: write the answer in your own words, in 2 sentences, into docs/interview_notes.md: what does ON CONFLICT DO UPDATE do when the key already exists, and why does it make a re-run safe?

Also, today is Nov 30, the date you set for finishing. Be honest with yourself about where you are: Day 1 is nearly done, and Days 2 to 8 aren't started. That's not a failure, but the plan needs a new date. After you answer, we'll reset it together, with two rules: (1) you start applying this week whether or not the project is finished, because the Shopify project and the CV are already enough to get interviews, and (2) the star schema, Airflow and PySpark are built in that order, and the CV is updated after each one.

lets starte with next step

Next up is Topic 5: generator vs list, a favourite interview question that ties straight into your 50 GB CSV answer.

List: builds all the items in memory at once.

python
squares = [n * n for n in range(1_000_000)]   # 1 million numbers stored in RAM

Generator: produces one item at a time, only when asked, and keeps nothing else in memory.

python
squares = (n * n for n in range(1_000_000))   # nothing computed yet
next(squares)                                  # computes just the first one

The same idea works with a function that uses yield instead of return.

The trade-offs:

A list can be indexed (squares[5]), looped over many times, and measured with len().
A generator uses almost no memory, but you can loop over it only once, and it has no len() or indexing.

Where it matters in data engineering: reading a file row by row, or streaming records from an API page by page, without loading everything into memory.

Short version for an interview: "A list holds everything in memory. A generator yields one item at a time, so memory stays flat, but it can only be consumed once. I'd use a generator for large files or paged APIs."

Your turn, in 2 to 3 sentences, in your own words:

You have a CSV with 50 million rows and you want to process it. Would you read it with list(reader) or loop over reader directly, and why? (Think back to Task A, where I used list(reader) on 112k rows.)

Write your answer into docs/interview_notes.md too.

One more thing before the plan reset: tell me whether Task C and the Docker branch are merged on GitHub. A yes or no for each is enough.

A lists holds everything in the memory. A genetor yeidls data one by one at a time, so memory stays flat, It can only be consumed  once. I would use generatoor for large files and APIs

Your answer is correct, but it matches my wording closely again, so rewrite it in your own words in your notes. One fix: it's "generator" and "yields". Typos like that in a written test look careless.

You haven't answered the scenario yet, so here's the missing piece.

With 50 million rows, list(reader) tries to load every row into RAM at once, and on a laptop that can crash the program. Looping over reader directly reads one row at a time, because csv.DictReader is already a generator-style iterator, so memory stays flat. In Task A, list(reader) was fine because 112k rows is small, but it wouldn't scale.

Your turn: answer in 2 to 3 sentences, in your own words: you have a 50 GB CSV on a laptop with 16 GB of RAM. How would you process it? Think about what you just learned (read one row at a time), and also about reading in chunks (pandas.read_csv(..., chunksize=...)). You don't need the perfect answer, so give me your first attempt.

Also tell me yes or no for each: is Task C merged on GitHub, and is the Docker branch merged? Once I have that, we reset the plan, because the Nov 30 date has passed.

last commit was 4 days ago:
Add Docker Compose Postgres with staging and warehouse schemas

That tells me the Docker commit exists, but not whether it's merged into main, or whether Task C is. Check it directly:

git checkout main
git pull
git log --oneline -10
dir src
git branch -a

What to look for:

git log should show the Docker commit and the Task C commit (something like "Add ingest_fx..."). If they appear on main, both are merged.
dir src should list split_into_daily_files.py, ingest_orders.py and ingest_fx.py. If ingest_fx.py is missing on main, Task C isn't merged yet.
git branch -a shows which branches exist. If day-1-ingest-fx or day-1-docker-postgres still has unmerged work, we merge it now.

Paste the output of all five. If something isn't merged, we'll fix it in the next 10 minutes, since your CV already claims Task C.

The gap, plainly: the last commit was 4 days ago, so almost no building has happened since Nov 26. That's useful to know, not something to feel bad about. Tell me in one line what got in the way (time, energy, a bug, interviews, something else). It decides how we reset the plan, because a plan that ignores the real cause will fail the same way.

Your 50 GB CSV answer is still open too. A first attempt is enough, and you can give it after the git output.

yes it is merged in main

Good. Task C and Docker are both in main, so the Day 1 build is finished: three ingestion scripts, Postgres in Docker, and a clean repo. Only the interview notes remain, and you can finish them alongside Day 2.

The Nov 30 date has passed, so here's a reset. I'd treat it as a new 7-day plan with a new finish date of Dec 7:

Day	Date	Build
2	Dec 1	Postgres staging load, star schema, upserts (ON CONFLICT)
3	Dec 2	Data quality checks, rejects table, pytest
4	Dec 3	Airflow DAG with retries and backfill
5	Dec 4	AWS S3 raw layer, IAM, Athena (budget alert first)
6	Dec 5	PySpark, run locally (Databricks only if time allows)
7	Dec 6	GitHub Actions CI/CD, README, architecture diagram
Buffer	Dec 7	Mock interview, final push. The dashboard is cut

Two rules that matter more than the plan itself:

Start applying this week, not after Day 4. Your Shopify project, Olist so far and your CV are enough for first-round interviews. Interview practice only happens in real interviews, and the market won't wait for the project.
Every day gets one measurable result you can paste. If a day produces nothing to paste, tell me by evening, and we cut scope instead of letting the plan slip.

Today, in the next 2 hours:

Write latest_per_id(records) yourself, run it, and paste the output. It's been pending since the diagnostic, and it's your biggest interview risk.
Write your 50 GB CSV answer in 2 to 3 sentences. A first attempt is fine.
Apply to 3 roles from the lists you already have, using your CV.

Your CV update (adding Task C and Docker) can wait until Day 2 produces something new.

One question, because the plan depends on it: what got in the way between Nov 26 and today (time, energy, bugs, interviews, family, something else)? One line is enough.

Write latest_per_id(records) yourself, run it, and paste the output. It's been pending since the diagnostic, and it's your biggest interview risk.
Write your 50 GB CSV answer in 2 to 3 sentences. A first attempt is fine.
Apply to 3 roles from the lists you already have, using your CV.

help me with 1rst answer
i dont want to waste time in assuming and hitting  my mind what i have to answer?

Here's the logic in plain steps, then a skeleton with blanks. This is the quickest way to get it right without guessing.

The idea (4 steps):

Keep a dictionary latest that maps each id to the best record seen so far.
Loop through the records once.
For each record, check whether its id is new, or its updated_at is later than the stored one.
If either is true, store this record. At the end, return the dictionary's values as a list.

Skeleton. Fill each ____ yourself:

python
def latest_per_id(records):
    latest = ____                                  # what starts empty?
    for record in records:
        rid = record[____]                         # which key holds the id?
        if rid not in latest or record[____] ____ latest[rid][____]:
            latest[rid] = ____                     # what do we store?
    return ____                                    # dict values -> list

The four bugs from your last attempt, so you don't repeat them:

Dict keys are quoted strings: record["id"], not record[id].
Index a dict with latest[rid]["updated_at"], not record_id[updated_at].
The return goes after the loop, at the def level, not inside it.
Indentation: everything inside the function is indented, and the if body is indented under the if.

Why comparing the dates as strings works: "2026-11-02" > "2026-11-01" is True, because ISO dates sort correctly as text. That wouldn't work for 02-11-2026, which is the Excel mistake from the Olist files.

Test it with this data:

python
records = [
    {"id": 1, "updated_at": "2026-11-01"},
    {"id": 2, "updated_at": "2026-11-03"},
    {"id": 1, "updated_at": "2026-11-05"},
    {"id": 3, "updated_at": "2026-11-02"},
    {"id": 1, "updated_at": "2026-11-04"},
    {"id": 2, "updated_at": "2026-11-01"},
]
print(latest_per_id(records))

Expected output (the order may differ):

[{'id': 1, 'updated_at': '2026-11-05'}, {'id': 2, 'updated_at': '2026-11-03'}, {'id': 3, 'updated_at': '2026-11-02'}]

Run it, check your output against that, and paste your code and the result.

One question for after it works: if two records for the same id have the same updated_at, which one does your code keep, and is that what you'd want?

def latest_per_id(records):
    latest = {}                                  # what starts empty?
    for record in records:
        rid = record[" id"]                         # which key holds the id?
        if rid not in latest or record["id"] or latest[rid]["updated_at"]:
            latest[rid] =  record["id"]         # what do we store?
    return   latest[rid]                               # dict values -> list

Close, but this version would crash and the logic has four bugs. You filled in the blanks in the right places, and the structure is correct. Here is each bug and its fix:

record[" id"] has a space before id, so the key doesn't exist and you get a KeyError. It must be record["id"].
The condition never compares dates. Python reads A or record["id"] or ... as "true if any part is true", and record["id"] is a non-zero number, so it's always true. Every record overwrites the previous one, and you'd keep the last record seen, not the latest one. The condition must be:
python
if rid not in latest or record["updated_at"] > latest[rid]["updated_at"]:
You store record["id"], which is just a number. You need to store the whole record: latest[rid] = record. Otherwise the next loop fails, because latest[rid]["updated_at"] tries to index a number.
return latest[rid] returns one item (the last id's value, if it ran at all). It must return everything, after the loop, as a list: return list(latest.values()).

Corrected body:

python
def latest_per_id(records):
    latest = {}
    for record in records:
        rid = record["id"]
        if rid not in latest or record["updated_at"] > latest[rid]["updated_at"]:
            latest[rid] = record
    return list(latest.values())

Don't paste this. Retype it and compare it with yours line by line, so you see where each bug was. Then run it with the test data from my last message and paste the output. It should match the expected list.

Question (answer in one line): if two records for the same id have the same updated_at, which one does this code keep, and why? Think about whether it's > or >=.

def latest_per_id(records):
       latest = {}
       for record in records:
           rid = record["id"]
           if rid not in latest or record["updated_at"] > latest [rid]["updated_at"]:
               latest [rid] = record
       return list(latest .values())

Checking code style and indentation choices.

This code is correct, and the logic matches what we worked out. All four earlier bugs are gone: the quoted keys, the real date comparison, the whole record stored, and the return after the loop at the right level.

Two style fixes an interviewer would notice:

latest [rid] and latest .values() have a stray space before the bracket and the dot. Python accepts it, but write latest[rid] and latest.values().
Indent with 4 spaces, not 7. Your editor can do this with one setting.

You haven't pasted the output, so I can't call it done. Run it with the test data and paste the result:

python
records = [
    {"id": 1, "updated_at": "2026-11-01"},
    {"id": 2, "updated_at": "2026-11-03"},
    {"id": 1, "updated_at": "2026-11-05"},
    {"id": 3, "updated_at": "2026-11-02"},
    {"id": 1, "updated_at": "2026-11-04"},
    {"id": 2, "updated_at": "2026-11-01"},
]
print(latest_per_id(records))
print(latest_per_id([]))

Expected: the three latest records (ids 1, 2 and 3), then [] for the empty list.

The tie question, answered so we keep moving: with >, if two records have the same updated_at, the first one seen is kept, because the second isn't strictly greater. Using >= would keep the last one seen instead. Neither is wrong, but you should choose on purpose. In an interview, say: "On a tie I keep the first; if the source has a reliable sequence number I'd use it as a tiebreaker."

Edge cases to mention if asked:

Empty input returns an empty list.
A record missing updated_at raises a KeyError. In production I'd validate first, or send bad rows to a rejects table, which is exactly what you'll build on Day 3.
Comparing dates as strings only works for ISO format (YYYY-MM-DD).

Paste the output, and then we do the 50 GB CSV answer. Give me a first attempt in 2 to 3 sentences. Think about reading one row at a time (what you just learned about generators) and about processing in chunks.

[{'id': 1, 'updated_at': '2026-11-05'}, {'id': 2, 'updated_at': '2026-11-03'}, {'id': 3, 'updated_at': '2026-11-02'}]
[]

Both outputs are correct: the three latest records, and [] for empty input. latest_per_id is done, and it's off your risk list. In an interview, say the logic out loud: "one pass, a dict keyed by id, keep the record with the greater updated_at."

Now the 50 GB CSV answer. An interviewer wants to hear four ideas, in roughly this order:

Don't load it all. list(reader) or a plain read_csv would try to put 50 GB into 16 GB of RAM and crash.
Stream or chunk it. Read row by row with csv.DictReader, or in blocks with pandas.read_csv(..., chunksize=...), and keep only running results (counts, sums, a dict) in memory.
Read less per row. Load only the columns you need (usecols) and set smaller dtypes.
Convert it once, then query the better format. Write the data out as partitioned Parquet in chunks, so later queries are fast. For heavier work, use a tool built for this, such as DuckDB or PySpark.

Your turn: write your answer in 2 to 3 sentences, in your own words, using those four ideas. Start with "I wouldn't load it all into memory" and don't worry about polish.

Once you've sent it, two quick items:

Put latest_per_id and your 50 GB answer into docs/interview_notes.md, so they're saved.
Then apply to 3 roles from your existing lists, using the CV. That was today's third task.

next

It's now Day 2 on the reset plan. Before we start, here is the 50 GB answer, since you moved on without one. Rewrite it in your own words in docs/interview_notes.md:

"I wouldn't load it into memory. I'd stream it row by row with csv.DictReader, or read it in chunks with pandas chunksize, and keep only running results. I'd read only the columns I need, and convert the file once to partitioned Parquet so later queries are fast. For heavier work I'd use DuckDB or PySpark."

Day 2: Postgres staging, star schema and upserts

Today has three parts. The first is design, with no code:

Task 1: write the design on paper first (20 minutes)

Put it in a new file, docs/star_schema.md, in your own words. It needs:

The grain of fact_order_items: one sentence saying what one row represents. Hint: one row per order item.
The table list: fact_order_items plus dim_customer, dim_seller, dim_product and dim_date.
For each table: its primary key (the unique key that makes upserts possible) and the main columns. For the fact table, add the foreign keys to each dimension.
Which Olist source file feeds each table. You'll need the column names, so look at the headers of the Olist CSVs in data/source/.

Done when: the file lists all 5 tables with a primary key each, and you can explain in one sentence why the fact table's key is (order_id, order_item_id).

After that, the plan for today:

Task 2: create staging tables in Postgres and load the daily Parquet files into them.
Task 3: build the warehouse tables, with INSERT ... ON CONFLICT upserts, then prove that a re-run creates no duplicates.

Each task comes with its own "done when" check. Don't start Task 2 until Task 1 is written.

Before you start: is the Postgres container still running? Run docker compose ps and check that it says healthy. If it doesn't, run docker compose up -d first.

One question, in one line: what does "grain" mean for a fact table, and why do you decide it first?

Claude saved a memory that referenced a sensitive topic. Learn moreManage

git status
On branch day-1-docker-postgres
Your branch is up to date with 'origin/day-1-docker-postgres'.

Untracked files:
  (use "git add <file>..." to include in what will be committed)
        docs/

nothing added to commit but untracked files present (use "git add" to track)
PS D:\Learning Data Engineering\olist-commerce-data-platform>
what to so next get me with steps and note
we have to finished this project soon then hard core will only study for interview its slraedy decemeber now

You're still on the Docker branch, which is already merged, so Day 2 needs a fresh branch. The untracked docs/ folder is your interview notes and star schema work, and it will move with you.

Steps

Fresh branch from main:
git checkout main
git pull
git checkout -b day-2-star-schema
git branch

The * should be on day-2-star-schema. If git checkout main complains, paste the message.

Check what's in docs/:
dir docs

You should see interview_notes.md. star_schema.md appears after step 3.

Write docs/star_schema.md (20 minutes, in your own words). It needs:
the grain of fact_order_items, in one sentence
the 5 tables: fact_order_items, dim_customer, dim_seller, dim_product, dim_date
a primary key for each table, plus the foreign keys on the fact table
which Olist CSV feeds each table (check the header rows in data/source/)
Commit it:
git add docs
git status
git commit -m "Add interview notes and star schema design"
git push -u origin day-2-star-schema

git status must not show .env or data/.

Then Task 2. Create the staging tables in Postgres and load the daily Parquet files into them. I'll give you the spec when step 4 is done.

Done when: docs/star_schema.md lists all 5 tables with a key each, and it's pushed on your branch.

Plan note: you're about a day behind the reset plan (Day 2 was due Dec 1), and Dec 7 is tight. Don't wait for the project before studying and applying. Keep 90 minutes a day for interview practice, and send applications this week, because interviews take time to come through. If the plan slips again, cut in this order: dashboard, Databricks, AWS Athena. The star schema, the quality checks and Airflow stay.

One question: what does "grain" mean for a fact table, and why do you decide it first?

Write docs/star_schema.md (20 minutes, in your own words). It needs: 

the grain of fact_order_items, in one sentence
the 5 tables: fact_order_items, dim_customer, dim_seller, dim_product, dim_date
a primary key for each table, plus the foreign keys on the fact table
which Olist CSV feeds each table (check the header rows in data/source/)

what exactly I have to write

a each 

fact_order_items: (order_id, order_item, product_id, seller_id, price, frieght_value
??

You've started the fact table correctly. Here is exactly what to write, with fixes to your line and a template for the other four tables.

Fixes to your fact table line:

order_item is order_item_id, and frieght_value is freight_value.
It's missing the customer and the date. Order items don't carry those, so they come from the orders file via order_id.

Use this format for every table: table name, one-line purpose, primary key, columns, source file.

# Star schema design: Olist

## Grain
One row in fact_order_items = one item within one order.

## fact_order_items
- Primary key: (order_id, order_item_id)
- Foreign keys: customer_id -> dim_customer, product_id -> dim_product,
  seller_id -> dim_seller, purchase_date -> dim_date
- Measures: price, freight_value
- Other columns: order_status, shipping_limit_date
- Source: olist_order_items_dataset.csv, joined to olist_orders_dataset.csv
  on order_id (to get customer_id, purchase date and order_status)

## dim_customer
- Primary key: ____
- Columns: ____ (city, state, zip prefix ...)
- Source: ____

## dim_seller
- Primary key: ____
- Columns: ____
- Source: ____

## dim_product
- Primary key: ____
- Columns: ____ (category, weight, dimensions ...)
- Source: ____ (and which second file gives English category names?)

## dim_date
- Primary key: ____
- Columns: ____ (year, month, day, day name, is_weekend ...)
- Source: ____ (hint: no CSV feeds this one. Where does it come from?)

How to fill the blanks (15 minutes):

Open the header row of each source CSV in data/source/ (the first line only, and don't save anything in Excel). Copy the column names that belong in each dimension.
The primary key is the column that is unique per row. Check olist_customers_dataset.csv: it has both customer_id and customer_unique_id. Decide which one orders point to, and write it down.
Keep keys as the natural ones from the source (like product_id) for now. We'll mention surrogate keys as a later improvement.

Done when: all five tables have a key, columns and a source, and you can say in one sentence why the fact table's key is (order_id, order_item_id).

One question while you fill it in: why does dim_date have no source CSV, and how would you create it?

Good work: the structure is right, the keys are right, and you worked out which files feed which table yourself. Five small fixes before you commit:

dim_product has a stray id, at the start of the columns. Remove it. Also check the real header spelling in the CSV. The Olist file misspells the columns as product_name_lenght and product_description_lenght. Copy them exactly as they appear, because your load will fail on the "correct" spelling.
dim_product also needs product_category_name_english, which comes from the translation file. You listed the source but not the column.
dim_date has no source. My question was where it comes from: no CSV feeds it, and you generate it, using a Python loop or Postgres generate_series over the date range (2016-09-04 to 2018-10-17 for your orders). Write that in. Also choose the key type: a plain DATE as date_key is simplest, so the fact table's purchase_date matches it directly.
Add file extensions (olist_customers_dataset.csv, olist_sellers_dataset.csv) so each source is unambiguous.
Add the one-sentence reason for the composite key under the fact table, as asked: "an order can contain several items, so order_id alone isn't unique, and order_item_id numbers the items within one order."

One design note to add as a short "Notes" section. In Olist, customer_id is generated per order, and customer_unique_id identifies the actual person. So a repeat customer appears under several customer_id values. Keep customer_id as the key (that's what orders point to), and group by customer_unique_id for customer-level analysis. Also write: "Payments and reviews are out of scope for the first version." That tells a reader the omission is deliberate.

Commit once the fixes are in:

git add docs
git status
git commit -m "Add star schema design"
git push -u origin day-2-star-schema

Next: Task 2a. Your orders go through ingest_orders.py into Parquet, but order items have no ingest step yet, so the fact table can't be fed. Change ingest_orders.py into a script that takes the dataset name as an argument (orders or order_items) and uses the same validation, partitioned write and logging. You'll need the expected column list for order_items, which is in the header of the daily item files.

Done when:

python src/ingest_orders.py orders 2017-10-02 and python src/ingest_orders.py order_items 2017-10-02 both work.
Two runs leave one file per dataset and date.
A wrong dataset name gives a clean error and exit code 1.

Paste the commit output when step 1 is done, and your code and outputs for Task 2a after that.

One question: why is generating dim_date in code better than loading a CSV for it?

# Star schema design: Olist

## Grain
One row in fact_order_items = one item within one order.

## fact_order_items
- Primary key: (order_id, order_item_id)
- Foreign keys: customer_id -> dim_customer, product_id -> dim_product,
  seller_id -> dim_seller, purchase_date -> dim_date
- Measures: price, freight_value
- Other columns: order_status, shipping_limit_date
- Source: olist_order_items_dataset.csv, joined to olist_orders_dataset.csv
  on order_id (to get customer_id, purchase date and order_status)

## dim_customer
- Primary key: customer_id
- Columns: customer_unique_id, customer_city, customer_state, customer_zip_code_prefix
- Source: olist_customers_dataset

## dim_seller
- Primary key: seller_id
- Columns: seller_zip_code_prefix, seller_city, seller_state
- Source: olist_sellers_dataset

## dim_product
- Primary key: product_id
- Columns: product_category_name, product_name_length, product_description_lenght, product_photos_qty,product_length_cm, product_weight_g, product_width_cm, product_height_cm, product_category_name_english
- Source: olist_products_dataset.csv, product_category_name_translation.csv

## dim_date
- Primary key: date_key 
- Columns: date_key, year, month, day, day_name, week_of_year, is_weekend
- Source:  

get me fixed final version

Here is the final version with the fixes in. Paste it over docs/star_schema.md.

markdown
# Star schema design: Olist

## Grain
One row in fact_order_items = one item within one order.

## fact_order_items
- Primary key: (order_id, order_item_id)
  - An order can contain several items, so order_id alone is not unique. order_item_id numbers the items within one order.
- Foreign keys: customer_id -> dim_customer, product_id -> dim_product,
  seller_id -> dim_seller, purchase_date -> dim_date
- Measures: price, freight_value
- Other columns: order_status, shipping_limit_date
- Source: olist_order_items_dataset.csv, joined to olist_orders_dataset.csv
  on order_id (to get customer_id, purchase date and order_status)

## dim_customer
- Primary key: customer_id
- Columns: customer_unique_id, customer_city, customer_state, customer_zip_code_prefix
- Source: olist_customers_dataset.csv

## dim_seller
- Primary key: seller_id
- Columns: seller_zip_code_prefix, seller_city, seller_state
- Source: olist_sellers_dataset.csv

## dim_product
- Primary key: product_id
- Columns: product_category_name, product_category_name_english,
  product_name_lenght, product_description_lenght, product_photos_qty,
  product_weight_g, product_length_cm, product_height_cm, product_width_cm
- Source: olist_products_dataset.csv, plus product_category_name_translation.csv
  (joined on product_category_name) for the English category name
- Note: the source file spells "lenght" in two column names. Keep the source
  spelling in the staging layer and rename in the warehouse layer.

## dim_date
- Primary key: date_key (type DATE)
- Columns: date_key, year, month, day, day_name, week_of_year, is_weekend
- Source: generated in code, not loaded from a CSV. Create one row per calendar day
  from 2016-09-04 to 2018-10-17 (the range of the orders), using Python or
  Postgres generate_series.

## Notes
- In Olist, customer_id is generated per order, and customer_unique_id identifies
  the actual person. A repeat customer has several customer_id values. The fact
  table points to customer_id; customer-level analysis groups by customer_unique_id.
- Payments, reviews and geolocation are out of scope for the first version.

Verify two things before you commit. Open the header row of olist_products_dataset.csv and confirm the exact spelling of the two "lenght" columns (look only, and don't save the file in Excel). Then confirm that product_category_name_translation.csv has the columns product_category_name and product_category_name_english. If either differs, change the file to match what you see.

Commit:

git add docs
git status
git commit -m "Add star schema design"
git push -u origin day-2-star-schema

Next is Task 2a: order items need an ingest step like orders have. Change ingest_orders.py so it takes a dataset name (orders or order_items) as well as the date, with the same validation, partitioned write and logging. The spec and the "done when" checks are in my last message.

Paste the commit output when it's pushed, and your code and outputs for Task 2a after that.

One question, in one line: why is generating dim_date in code better than loading a CSV for it?