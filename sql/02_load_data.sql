-- Run with psql from the main project folder, or use Import/Export Data in pgAdmin
-- (format csv, header on, delimiter comma).

\copy loan     FROM 'data/loan.csv'     WITH (FORMAT csv, HEADER)
\copy trans    FROM 'data/trans.csv'    WITH (FORMAT csv, HEADER)
\copy disp     FROM 'data/disp.csv'     WITH (FORMAT csv, HEADER)
\copy card     FROM 'data/card.csv'     WITH (FORMAT csv, HEADER)
\copy account  FROM 'data/account.csv'  WITH (FORMAT csv, HEADER)
\copy district FROM 'data/district.csv' WITH (FORMAT csv, HEADER)

-- Speeds up joins on the 1 million transactions
CREATE INDEX IF NOT EXISTS idx_trans_account ON trans (account_id);
ANALYZE trans;
