CREATE SEQUENCE IF NOT EXISTS seq_person_key START 1;
CREATE SEQUENCE IF NOT EXISTS seq_item_key START 1;
CREATE SEQUENCE IF NOT EXISTS seq_branch_key START 1;

CREATE TABLE IF NOT EXISTS dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL,
    year SMALLINT NOT NULL,
    month SMALLINT NOT NULL,
    month_name VARCHAR NOT NULL,
    day_of_week SMALLINT NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_branch (
    branch_key INT PRIMARY KEY DEFAULT nextval('seq_branch_key'),
    branch_name VARCHAR UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_people (
    person_key INT PRIMARY KEY DEFAULT nextval('seq_person_key'),
    person_id INT NOT NULL,
    name VARCHAR NOT NULL,
    branch VARCHAR NOT NULL,
    plan VARCHAR NOT NULL CHECK (plan IN ('standart', 'premium')),
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,
    is_current BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_items (
    item_key INT PRIMARY KEY DEFAULT nextval('seq_item_key'),
    item_id INT UNIQUE NOT NULL,
    title VARCHAR NOT NULL,
    category VARCHAR NOT NULL,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE IF NOT EXISTS fact_events (
    event_id INT PRIMARY KEY,
    date_key INT NOT NULL REFERENCES dim_date(date_key),
    person_key INT NOT NULL REFERENCES dim_people(person_key),
    item_key INT NOT NULL REFERENCES dim_items(item_key),
    branch_key INT NOT NULL REFERENCES dim_branch(branch_key),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    total_amount DECIMAL(10, 2) NOT NULL CHECK (total_amount >= 0)
);
