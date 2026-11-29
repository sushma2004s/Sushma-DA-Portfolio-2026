# 8. HR Attrition Driver Dashboard

Find out why employees leave, and which groups are most at risk.

**Level:** Beginner | **Time:** 1 weekend | **Skills:** rates and percentages, CASE bands, NTILE, driver analysis, KPI dashboards

![Dashboard](screenshots/dashboard.png)

## The business question

The HR director says "too many people are leaving" and wants to know where to act first.

- What is the attrition rate overall and by department?
- Which job roles lose the most people?
- Do overtime, pay, tenure or job satisfaction make a difference?

## The data

[IBM HR Analytics Employee Attrition](https://www.kaggle.com/datasets/pavansubhasht/ibm-hr-analytics-attrition-dataset) on Kaggle.
1,470 employees, one file: `WA_Fn-UseC_-HR-Employee-Attrition.csv`. It's a sample dataset made by IBM.

Useful columns: `Attrition` (did they leave), `Department`, `JobRole`, `OverTime`,
`MonthlyIncome`, `YearsAtCompany`, `JobSatisfaction`, `Age`.

## Steps

1. **Get the data.** Run `python get_data.py`, or download from the link above and unzip into `data/`.
2. **Look at it first.** 35 columns. Pick the 8 you think matter most before you run anything.
3. **Run the analysis.** Run `python db.py` and read `queries.sql`:
   - `overview`: the headline attrition rate
   - `by_department` and `by_job_role`: where it's happening
   - `by_overtime`, `by_tenure`, `by_income_band`, `by_job_satisfaction`: why it's happening
   - `high_risk_group`: combine the strongest signals
4. **Open the dashboard.** Run `streamlit run app.py`.
5. **Write 3 recommendations** for the HR director, each backed by a number.

## What you should find

- **16.1%** of employees left (237 of 1,470).
- Sales has the highest rate by department (20.6%), but **Sales Representatives** lose 39.8%,
  the highest of any role. Look at job roles, not just departments.
- **Overtime triples attrition**: 30.5% for people who work overtime vs 10.4% for those who don't.
- **34.9%** of people in their first year leave. After 10 years it's 8.1%.
- The lowest-paid quarter leaves at 29.3%. The other three quarters are 10-14%.
- Employees under 30, working overtime and earning under 3,000 a month leave at **68.5%**.

## Put it on your resume

- Built an HR attrition dashboard on 1,470 employee records and found overtime workers leave at 3x the rate of others (30.5% vs 10.4%)
- Identified a high-risk group (under 30, overtime, low pay) with 68.5% attrition and recommended targeted retention actions for Sales Representatives and first-year employees

## Interview questions to prepare

- Does overtime *cause* people to leave, or is it just linked? How would you find out?
- The high-risk group is only 54 people. How confident are you in 68.5%?
- Why is the job role view more useful than the department view?
- Which of your recommendations would you do first, and how would you measure if it worked?

## Make it yours

- Add filters for department and gender to the dashboard.
- Estimate the cost of attrition: assume replacing someone costs 6 months' salary.
- Train a simple logistic regression and compare what it ranks as important with your SQL findings.
- Rebuild it in Power BI or Tableau. This is a very common interview task.
