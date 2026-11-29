# Top 10 Data Analyst Projects

10 beginner-friendly projects you can build, put on your resume, and talk through in an interview.
Each one uses a real public dataset and answers a real business question.

Every project comes complete: the SQL, a dashboard, the findings, resume bullets and interview
questions. Run it, understand it, then make it your own.

## The 10 projects

Ranked from "nice to have" (10) to "gets you hired" (1). They also get harder as you go up,
so start at 10 and work your way to 1.

| Rank | Project | Business question | Level | Time |
|---|---|---|---|---|
| 10 | [Airbnb Pricing](./10-airbnb-pricing-analysis) | What drives price in NYC, and who are the big hosts? | Beginner | 1 weekend |
| 9 | [Data Cleaning: Cafe Sales](./09-data-cleaning-cafe-sales) | Can you turn a messy file into data people can trust? | Beginner | 1 weekend |
| 8 | [HR Attrition Dashboard](./08-hr-attrition-dashboard) | Why are employees leaving? | Beginner | 1 weekend |
| 7 | [Website Funnel](./07-website-funnel-analysis) | Where do shoppers drop off before buying? | Beginner | 1 weekend |
| 6 | [Credit Card Fraud in SQL](./06-credit-card-fraud-sql) | Can simple SQL rules catch fraud? | Beginner+ | 1 week |
| 5 | [Supply Chain Late Deliveries](./05-supply-chain-late-deliveries) | Why are most orders late? | Beginner+ | 1 week |
| 4 | [Customer Segmentation (RFM)](./04-customer-segmentation-rfm) | Who are our best customers, and who is slipping away? | Beginner+ | 1 week |
| 3 | [Cohort Retention](./03-cohort-retention) | Do customers come back after their first order? | Intermediate | 1 week |
| 2 | [A/B Test Analyzer](./02-ab-test-analyzer) | Did the ad campaign actually increase sales? | Intermediate | 1 week |
| 1 | [E-commerce Sales Dashboard](./01-ecommerce-sales-dashboard) | How is the business doing, and what hurts customer reviews? | Intermediate | 1-2 weeks |

## What you need

- Python 3.10 or newer
- A free [Kaggle](https://www.kaggle.com) account for the datasets
- No database to install. Every project uses [DuckDB](https://duckdb.org), which runs SQL
  straight on CSV files from Python.

## One-time setup

```bash
git clone https://github.com/techwithprateek/data-analyst-top-10.git
cd data-analyst-top-10

python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

To download datasets automatically, get a Kaggle API token:

1. Go to kaggle.com, then Settings, then API, then "Create New Token"
2. Move the downloaded `kaggle.json` to `~/.kaggle/kaggle.json`
   (Windows: `C:\Users\<you>\.kaggle\kaggle.json`)

No token? Each project's README has a link to download the files by hand instead.

## How every project works

Every folder has the same 5 files, so once you've done one, you know them all.

| File | What it's for |
|---|---|
| `README.md` | The business question, steps, findings, resume bullets, interview questions |
| `get_data.py` | Step 1. Downloads the dataset into `./data` |
| `queries.sql` | The analysis. Numbered, commented SQL queries. **This is the part to study.** |
| `db.py` | Loads the data and runs the queries. `python db.py` prints every result. |
| `app.py` | The dashboard. `streamlit run app.py` opens it in your browser. |

Inside any project folder:

```bash
python get_data.py       # 1. get the data
python db.py             # 2. run every query and read the results
streamlit run app.py     # 3. open the dashboard
```

## How to put these on your resume

Running someone else's code isn't a portfolio project. Here's how to make it yours:

1. **Copy one project into your own GitHub repo.** One repo per project looks better than one big repo.
2. **Read every query and rewrite it yourself.** Close the file, write the query from memory, compare.
3. **Do at least one "Make it yours" idea** from the project's README. That's what you'll talk about
   in interviews, because it's the part you came up with.
4. **Write your own README** with the business question, your findings in plain English, and a
   screenshot of your dashboard.
5. **Rebuild the dashboard in Power BI or Tableau** if the jobs you want ask for them. The SQL
   stays the same.
6. **Use the resume bullets** in each project as a starting point, with your own numbers.

Three projects done well beat ten projects copied. A good mix: one dashboard (1 or 8),
one SQL-heavy project (6 or 4), and one that shows business thinking (2 or 5).

## Datasets

All datasets are public and belong to their creators. Links and licences are on each Kaggle page.
The data is downloaded to `./data` in each project and is not stored in this repo.
