-- Tables for the Berka (PKDD'99) Czech bank dataset.
-- Dates stay as text here (YYMMDD) and are converted in the views.

CREATE TABLE loan (
    loan_id    INT PRIMARY KEY,
    account_id INT,
    date       TEXT,
    amount     NUMERIC,
    duration   INT,
    payments   NUMERIC,
    status     CHAR(1)
);

CREATE TABLE trans (
    trans_id   INT PRIMARY KEY,
    account_id INT,
    date       TEXT,
    type       TEXT,
    operation  TEXT,
    amount     NUMERIC,
    balance    NUMERIC,
    k_symbol   TEXT,
    bank       TEXT,
    account    TEXT
);

CREATE TABLE disp (
    disp_id    INT PRIMARY KEY,
    client_id  INT,
    account_id INT,
    type       TEXT
);

CREATE TABLE card (
    card_id INT PRIMARY KEY,
    disp_id INT,
    type    TEXT,
    issued  TEXT
);

CREATE TABLE account (
    account_id  INT PRIMARY KEY,
    district_id INT,
    frequency   TEXT,
    date        TEXT
);

-- a4 to a16 are not used in this project. They stay as text
-- because two of the columns use '?' for missing values.
CREATE TABLE district (
    district_id   INT PRIMARY KEY,
    district_name TEXT,
    region        TEXT,
    a4 TEXT, a5 TEXT, a6 TEXT, a7 TEXT, a8 TEXT, a9 TEXT, a10 TEXT,
    avg_salary    NUMERIC,
    a12 TEXT, a13 TEXT, a14 TEXT, a15 TEXT, a16 TEXT
);
