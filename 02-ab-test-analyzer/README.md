# 2. A/B Test Results Analyzer

Decide whether an ad campaign really increased sales, using a proper significance test written in SQL.

**Level:** Intermediate | **Time:** 1 week | **Skills:** test sanity checks, conversion rates, two-proportion z-test, segment breakdowns, making a recommendation

![Dashboard](screenshots/dashboard.png)

## The business question

A marketing team ran an experiment. Most users saw real ads (the "ad" group). A small control
group saw a public service announcement instead (the "psa" group). The CMO asks:

- Did the ads make more people buy?
- Is the difference real, or could it be luck?
- When do the ads work best, and is there a point where more ads stop helping?

Every product and marketing team runs tests like this. Analysts who can read them properly are in demand.

## The data

[Marketing A/B Testing](https://www.kaggle.com/datasets/faviovaz/marketing-ab-testing) on Kaggle.
588,101 users, one file: `marketing_AB.csv`.

Columns: `user id`, `test group` (ad or psa), `converted` (bought or not), `total ads` (how many
ads they saw), `most ads day` and `most ads hour` (when they saw the most ads).

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Check the test before the results.** `sanity_checks` makes sure no user is in both groups
   and shows the group split. Always do this first.
3. **Read the results.** Run `python db.py` and read `queries.sql`:
   - `results`: conversion rate per group
   - `significance_test`: lift and z-score, in plain SQL with every step commented
   - `by_day`, `by_hour`, `by_ads_seen`: where the effect is strongest
4. **Open the dashboard.** Run `streamlit run app.py`. It adds the p-value and a clear recommendation.
5. **Write a one-paragraph recommendation** for the CMO. Lead with the decision, then the numbers.

## The stats, in plain English

- **Conversion rate** = buyers / users in the group.
- **Lift** = how much higher the ad group's rate is, as a % of the control group's rate.
- **z-score** = how many "standard errors" apart the two rates are. Bigger means less likely to be luck.
- **p-value** = the chance of seeing a gap this big if the ads did nothing. Under 0.05 is the usual bar for "real".
- Rule of thumb: if the z-score is above 1.96 (or below -1.96), the result is significant at 95% confidence.

## What you should find

- The test is clean: 588,101 unique users and nobody in both groups. 96% are in the ad group on purpose.
- Ad group converts at **2.555%**, control at **1.785%**. That's a **43% lift**.
- **z = 7.37, p ≈ 0.0000000000002.** The result is real, not luck.
- The ads drove about **4,300 extra purchases**.
- Mondays and Tuesdays convert best for the ad group (3.3% and 3.0%).
- The ad group converts best in the afternoon (2.9% at 2pm vs 0.8% at 2am).
- The gap is biggest for users who saw 50 to 199 ads. **Above 200 ads, both groups convert the
  same (15.6% vs 15.7%)**, so those extra ads may be wasted money.

## Put it on your resume

- Analysed an A/B test of 588,101 users and showed a statistically significant 43% conversion lift from ads (z = 7.37), worth about 4,300 extra purchases
- Wrote a two-proportion z-test in SQL and found the ad effect disappears above 200 ad views, and recommended an exposure cap to cut wasted spend

## Interview questions to prepare

- What did you check before reading the results, and why?
- The groups are 96% and 4%. Is that a problem?
- What does a p-value of 0.05 actually mean?
- "People who saw 200+ ads convert at 15%". Does that mean showing more ads causes more sales?
- What would you recommend, and what would you test next?

## Make it yours

- Add a 95% confidence interval for the lift.
- Build a small calculator page: enter two groups' users and conversions, get the z-score and p-value.
- Work out the sample size you'd need to detect a 10% lift.
- Check whether the effect is the same on every day, using a z-test per day.
