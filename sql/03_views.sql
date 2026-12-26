-- One view per hypothesis, built on loan_flagged.
-- Loan status: A = finished, repaid      B = finished, not repaid
--              C = running, paid on time D = running, customer in debt

-- Hypothesis 1: every loan with a default flag (682 rows)
CREATE VIEW loan_flagged AS
SELECT loan_id,
       account_id,
       TO_DATE(date, 'YYMMDD') AS loan_date,
       amount,
       duration,
       payments,
       status,
       CASE WHEN status IN ('B', 'D') THEN 1 ELSE 0 END AS is_default
FROM loan;

-- Every transaction next to its loan date. Used by hypotheses 2 and 5.
CREATE VIEW avg_balance_before AS
SELECT lf.loan_id,
       lf.is_default,
       lf.loan_date,
       t.*,
       TO_DATE(t.date, 'YYMMDD') AS trans_date
FROM trans t
INNER JOIN loan_flagged lf ON t.account_id = lf.account_id;

-- Hypothesis 2: average balance before the loan (682 rows)
CREATE VIEW loan_balance AS
SELECT account_id,
       loan_id,
       is_default,
       ROUND(AVG(balance), 2) AS avg_balance
FROM avg_balance_before
WHERE trans_date < loan_date
GROUP BY account_id, loan_id, is_default;

-- Hypothesis 3: did the customer have a card before the loan? (682 rows)
CREATE VIEW account_card AS
SELECT d.account_id,
       TO_DATE(LEFT(c.issued, 6), 'YYMMDD') AS issued_date
FROM card c
INNER JOIN disp d ON c.disp_id = d.disp_id;

-- LEFT JOIN keeps customers without a card
CREATE VIEW loan_card AS
SELECT lf.loan_id,
       lf.status,
       lf.is_default,
       CASE WHEN ac.issued_date < lf.loan_date THEN 1 ELSE 0 END AS had_card
FROM loan_flagged lf
LEFT JOIN account_card ac ON lf.account_id = ac.account_id;

-- Hypothesis 4: branch region for each loan (682 rows)
CREATE VIEW loan_region AS
SELECT lb.loan_id,
       lb.is_default,
       lb.avg_balance,
       d.region
FROM loan_balance lb
INNER JOIN account a  ON lb.account_id = a.account_id
INNER JOIN district d ON a.district_id = d.district_id;

-- Hypothesis 5: money going out 90 days before and after the loan (656 rows)
-- PRIJEM = money coming in, UVER = loan repayment.
-- Loans without a full 90 days of data afterwards are left out .
CREATE VIEW loan_spending AS
SELECT loan_id,
       is_default,
       SUM(CASE WHEN trans_date < loan_date
                 AND trans_date >= loan_date - 90
                THEN amount ELSE 0 END) AS spent_before,
       SUM(CASE WHEN trans_date > loan_date
                 AND trans_date <= loan_date + 90
                 AND k_symbol IS DISTINCT FROM 'UVER'
                THEN amount ELSE 0 END) AS spent_after,
       SUM(CASE WHEN trans_date > loan_date
                 AND trans_date <= loan_date + 90
                THEN amount ELSE 0 END) AS spent_after_with_loan
FROM avg_balance_before
WHERE type <> 'PRIJEM'
  AND loan_date + 90 <= DATE '1998-12-31'
GROUP BY loan_id, is_default;

-- Hypothesis 6: average salary of the branch district for each loan (682 rows)
CREATE VIEW loan_salary AS
SELECT lf.loan_id,
       lf.amount,
       d.district_name,
       d.avg_salary
FROM loan_flagged lf
INNER JOIN account a  ON lf.account_id = a.account_id
INNER JOIN district d ON a.district_id = d.district_id;