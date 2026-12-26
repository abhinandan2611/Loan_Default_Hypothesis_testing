# Data

The CSV files are not stored in this repository because the transactions file is too large.

1. Download the `.asc` files from the `data` folder of https://github.com/ldaniel/R_Bank_Berka
2. They use `;` as the separator. Either convert them to comma-separated CSV files, or change the delimiter in `sql/02_load_data.sql`.
3. Save them in this folder with these names:

| File | Rows |
|---|---|
| `loan.csv` | 682 |
| `account.csv` | 4,500 |
| `disp.csv` | 5,369 |
| `card.csv` | 892 |
| `district.csv` | 77 |
| `trans.csv` | 1,056,320 |

Table descriptions: https://sorry.vse.cz/~berka/challenge/pkdd1999/berka.htm
