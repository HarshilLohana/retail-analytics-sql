-- Dunnhumby "The Complete Journey": table definitions and data load (PostgreSQL)
-- Download the CSVs from Dunnhumby and replace /path/to/data/ with your local folder.

CREATE TABLE campaign_desc(
	DESCRIPTION varchar(100),
	CAMPAIGN int,
	START_DAY int,
	END_DAY int
);
COPY campaign_desc FROM '/path/to/data/campaign_desc.csv' HEADER CSV DELIMITER ',';

CREATE TABLE campaign_table(
	DESCRIPTION varchar(100),
	household_key int,
	CAMPAIGN int
);
COPY campaign_table FROM '/path/to/data/campaign_table.csv' HEADER CSV DELIMITER ',';

CREATE TABLE coupon(
	COUPON_UPC VARCHAR(100),
	PRODUCT_ID INT,
	CAMPAIGN INT
);
COPY coupon FROM '/path/to/data/coupon.csv' HEADER CSV DELIMITER ',';

CREATE TABLE coupon_redempt(
	household_key int,
	day int,
	COUPON_UPC VARCHAR(100),
	CAMPAIGN INT
);
COPY coupon_redempt FROM '/path/to/data/coupon_redempt.csv' HEADER CSV DELIMITER ',';

CREATE TABLE hh_demographic(
	AGE_DESC varchar(10),
	MARTIAL_STATUS_CODE varchar(2),
	INCOME_DESC varchar(14),
	HOMEOWNER_DESC varchar(35),
	HH_COMP_DESC varchar(30),
	HOUSEHOLD_SIZE_DESC varchar(5),
	KID_CATEGORY_DESC varchar(30),
	household_key int
);
COPY hh_demographic FROM '/path/to/data/hh_demographic.csv' HEADER CSV DELIMITER ',';

CREATE TABLE product(
	PRODUCT_ID int,
	MANUFACTURER int,
	DEPARTMENT varchar(25),
	BRAND varchar(20),
	COMMODITY_DESC varchar(100),
	SUB_COMMODITY_DESC varchar(100),
	CURR_SIZE_OF_PRODUCT varchar(25)
);
COPY product FROM '/path/to/data/product.csv' HEADER CSV DELIMITER ',';

CREATE TABLE transaction_data(
	household_key int,
	BASKET_ID varchar(35),
	DAY int,
	PRODUCT_ID INT,
	QUANTITY int,
	SALES_VALUE float8,
	STORE_ID int,
	RETAIL_DISC varchar(30),
	TRANS_TIME int,
	WEEK_NO int,
	COUPON_DISC float8,
	COUPON_MATCH_DISC float8
);
COPY transaction_data FROM '/path/to/data/transaction_data.csv' HEADER CSV DELIMITER ',';

CREATE TABLE causal_data(
	PRODUCT_ID int,
	STORE_ID int,
	WEEK_NO int,
	display varchar(10),
	mailer varchar(10)
);
COPY causal_data FROM '/path/to/data/causal_data.csv' HEADER CSV DELIMITER ',';
