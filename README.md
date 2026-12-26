# What separates customers who repay their loans from those who don't?

A hypothesis testing project on real, anonymised data from a Czech bank (1993-1998), using **PostgreSQL** and **Python**.

## Main findings

- **Bigger loans default more often.** Customers who defaulted usually had larger loans than those who repaid.
- **Low balances may be an early warning sign.** Before the loan, defaulters had about 6,800 CZK less in their accounts on average.
- **Customers cut other spending after taking a loan**, typically by about 7,300 CZK over 90 days.
- **Card holders may be lower risk, but there is too little data to be sure.**
- **Location made no clear difference.** Balances were similar across branch regions, and loan amounts had almost no link to the district's average salary.

No single factor is strong enough to decide a loan on its own, because the groups overlap a lot.

## Results

| # | Question | Test | p-value | Effect size | Result |
|---|---|---|---|---|---|
| 1 | Do defaulters borrow different amounts? | Mann-Whitney U | < 0.001 | A defaulted loan is larger than a good one 64% of the time | Significant |
| 2 | Did defaulters have different balances before the loan? | Welch's t-test | < 0.001 | -6,840 CZK, 95% CI [-10,164, -3,515], d = -0.51 | Significant |
| 3 | Is having a credit card related to default? | Fisher's exact | 0.025 | 0% vs 11.8% default rate | Significant, but fragile |
| 4 | Do balances differ by branch region? | Kruskal-Wallis | 0.227 | ε² = 0.014 | Not significant |
| 5 | Does other spending change after a loan? | Wilcoxon signed-rank | < 0.001 | Median change -7,339 CZK, 95% CI [-10,402, -5,358] | Significant |
| 6 | Do people in higher-salary districts borrow more? | Spearman correlation | 0.051 | rho = -0.075 (negligible) | Not significant |

All tests use α = 0.05.

Running six tests raises the chance of a false positive. After a Holm correction, results 1, 2 and 5 stay significant, but result 3 does not (adjusted p = 0.076).

### Do the results hold for finished loans only?

Some loans were still running when the data ended, so their outcome could still change. I repeated the default tests using only finished loans (31 defaulted, 203 repaid).

| # | All loans | Finished loans only | Holds? |
|---|---|---|---|
| 1 | p < 0.001, 64% | p = 0.011, 64% | Yes |
| 2 | p < 0.001, d = -0.51 | p = 0.025, d = -0.46 | Yes |
| 3 | p = 0.025 | p = 0.37 (only 10 card holders) | Not confirmed |

## How I approached it

1. Wrote H₀ and H₁ for each question.
2. Checked the shape of the data, then chose the test.
3. Reported an effect size as well as a p-value.
4. Used only information from **before** the loan when comparing defaulters with good customers, so the result of a default isn't mistaken for a warning sign.

## Data

The [Berka dataset](https://sorry.vse.cz/~berka/challenge/pkdd1999/berka.htm) from the PKDD'99 Discovery Challenge: 682 loans (606 good, 76 defaulted) and about 1 million transactions. See [`data/README.md`](data/README.md) for how to get it.

Some values are in Czech:

| Code | Meaning |
|---|---|
| `PRIJEM` | Money coming in |
| `VYDAJ` | Money going out |
| `VYBER` | Cash withdrawal |
| `UVER` | Loan repayment |

## Project structure

```
├── hypothesis_testing.ipynb   Analysis, charts and conclusions
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   └── 03_views.sql           One view per hypothesis
├── data/                      How to get the data
└── requirements.txt
```

## How to run it

1. Get the data and save it in `data/`.
2. Create a PostgreSQL database called `Berka` and run the files in `sql/` in order.
3. Install the packages: `pip install -r requirements.txt`
4. Open `hypothesis_testing.ipynb` and run all cells. It asks for your database password.

## Limitations

- The data is from the 1990s and one Czech bank, so it may not apply to lending today.
- This is observational data. It shows what is *associated with* default, not what *causes* it.
- There are only 76 defaulted loans, and only 36 customers had a card before their loan.
- Salary is the average for the whole branch district, not the customer's own salary.
- For spending (question 5), there is no comparison group of customers without a loan.