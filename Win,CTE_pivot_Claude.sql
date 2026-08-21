-- ============================================================
--  SQL PRACTICE DATASET  |  Months 1-2 Foundation Track
--  Compatible with: SQL Server (T-SQL)
--  Run this entire script once to set up all tables + data
-- ============================================================

-- ── Drop tables if they already exist (safe re-run) ─────────
IF OBJECT_ID('dbo.events',        'U') IS NOT NULL DROP TABLE dbo.events;
IF OBJECT_ID('dbo.orders',        'U') IS NOT NULL DROP TABLE dbo.orders;
IF OBJECT_ID('dbo.employees',     'U') IS NOT NULL DROP TABLE dbo.employees;
IF OBJECT_ID('dbo.customers',     'U') IS NOT NULL DROP TABLE dbo.customers;
IF OBJECT_ID('dbo.products',      'U') IS NOT NULL DROP TABLE dbo.products;
IF OBJECT_ID('dbo.daily_metrics', 'U') IS NOT NULL DROP TABLE dbo.daily_metrics;
IF OBJECT_ID('dbo.logins',        'U') IS NOT NULL DROP TABLE dbo.logins;
IF OBJECT_ID('dbo.notifications', 'U') IS NOT NULL DROP TABLE dbo.notifications;
GO


-- ============================================================
--  TABLE 1: employees
--  Covers: ROW_NUMBER, RANK, DENSE_RANK, NTILE,
--          recursive CTE (org hierarchy), self-joins
-- ============================================================
CREATE TABLE dbo.employees (
    employee_id   INT PRIMARY KEY,
    name          NVARCHAR(60)    NOT NULL,
    department    NVARCHAR(40)    NOT NULL,
    job_title     NVARCHAR(60)    NOT NULL,
    salary        DECIMAL(10,2)   NOT NULL,
    hire_date     DATE            NOT NULL,
    manager_id    INT             NULL   -- NULL = CEO (top of org)
);

INSERT INTO dbo.employees VALUES
-- CEO
(1,  'Sarah Chen',      'Executive',   'CEO',                  210000, '2015-03-01', NULL),
-- VPs (report to CEO)
(2,  'James Okafor',    'Engineering', 'VP Engineering',       165000, '2016-06-15', 1),
(3,  'Priya Sharma',    'Sales',       'VP Sales',             155000, '2016-09-01', 1),
(4,  'Marcus Lee',      'Marketing',   'VP Marketing',         148000, '2017-01-10', 1),
(5,  'Elena Russo',     'Finance',     'CFO',                  170000, '2016-03-20', 1),
-- Engineering team
(6,  'Tom Nguyen',      'Engineering', 'Senior Engineer',       115000, '2018-04-01', 2),
(7,  'Aisha Brown',     'Engineering', 'Senior Engineer',       115000, '2018-07-15', 2),
(8,  'Carlos Diaz',     'Engineering', 'Engineer',              95000, '2019-02-01', 6),
(9,  'Wei Zhang',       'Engineering', 'Engineer',              92000, '2019-05-20', 6),
(10, 'Fatima Ali',      'Engineering', 'Engineer',              95000, '2020-01-15', 7),
(11, 'Jake Wilson',     'Engineering', 'Junior Engineer',       72000, '2021-08-01', 8),
(12, 'Nina Patel',      'Engineering', 'Junior Engineer',       72000, '2022-01-10', 8),
-- Sales team
(13, 'Derek Stone',     'Sales',       'Sales Manager',        105000, '2017-11-01', 3),
(14, 'Yuki Tanaka',     'Sales',       'Sales Manager',        105000, '2018-02-14', 3),
(15, 'Rachel Kim',      'Sales',       'Account Executive',     82000, '2019-06-01', 13),
(16, 'Ben Foster',      'Sales',       'Account Executive',     78000, '2020-03-01', 13),
(17, 'Lena Hoffman',    'Sales',       'Account Executive',     85000, '2019-09-15', 14),
(18, 'Omar Hassan',     'Sales',       'Sales Rep',             65000, '2021-01-20', 15),
(19, 'Chloe Martin',    'Sales',       'Sales Rep',             63000, '2021-04-05', 15),
(20, 'Raj Patel',       'Sales',       'Sales Rep',             65000, '2022-06-01', 16),
-- Marketing team
(21, 'Grace Liu',       'Marketing',   'Marketing Manager',     98000, '2018-05-01', 4),
(22, 'Ethan Brooks',    'Marketing',   'Marketing Manager',     98000, '2018-08-20', 4),
(23, 'Sofia Torres',    'Marketing',   'Content Strategist',    74000, '2020-02-01', 21),
(24, 'Liam Johnson',    'Marketing',   'Content Strategist',    74000, '2020-11-01', 21),
(25, 'Maya Singh',      'Marketing',   'Designer',              70000, '2021-03-15', 22),
-- Finance team
(26, 'Anna Kowalski',   'Finance',     'Finance Manager',      112000, '2017-07-01', 5),
(27, 'Chris Park',      'Finance',     'Financial Analyst',     86000, '2019-10-01', 26),
(28, 'Diana Walsh',     'Finance',     'Financial Analyst',     84000, '2020-04-15', 26),
(29, 'Kevin Marsh',     'Finance',     'Accountant',            72000, '2021-09-01', 27);
GO


-- ============================================================
--  TABLE 2: customers
--  Covers: joins, aggregation, segmentation
-- ============================================================
CREATE TABLE dbo.customers (
    customer_id   INT PRIMARY KEY,
    name          NVARCHAR(80)  NOT NULL,
    email         NVARCHAR(120) NOT NULL,
    country       NVARCHAR(40)  NOT NULL,
    segment       NVARCHAR(20)  NOT NULL,   -- 'Enterprise','SMB','Consumer'
    signup_date   DATE          NOT NULL,
    status        NVARCHAR(10)  NOT NULL    -- 'active','churned','trial'
);

INSERT INTO dbo.customers VALUES
(1001,'Acme Corp',          'billing@acme.com',         'USA',    'Enterprise','2021-01-15','active'),
(1002,'Bright Solutions',   'finance@brightsol.com',    'USA',    'SMB',       '2021-03-22','active'),
(1003,'TechWave Ltd',       'ops@techwave.co.uk',       'UK',     'Enterprise','2021-02-10','active'),
(1004,'Nova Retail',        'nova@retail.ca',           'Canada', 'SMB',       '2021-05-30','churned'),
(1005,'Sunrise Foods',      'orders@sunrise.au',        'Australia','SMB',     '2021-07-08','active'),
(1006,'Global Finance',     'gf@globalfin.com',         'USA',    'Enterprise','2020-11-01','active'),
(1007,'QuickStart Inc',     'qs@quickstart.com',        'USA',    'Consumer',  '2022-01-10','active'),
(1008,'Peak Performance',   'peak@perf.de',             'Germany','SMB',       '2022-02-28','active'),
(1009,'Harbor Logistics',   'harbor@log.com',           'USA',    'Enterprise','2020-08-15','active'),
(1010,'Maple Consulting',   'maple@consult.ca',         'Canada', 'SMB',       '2022-05-17','trial'),
(1011,'Zenith Digital',     'zen@zenith.sg',            'Singapore','SMB',     '2022-07-01','active'),
(1012,'RedRock Media',      'media@redrock.com',        'USA',    'Consumer',  '2022-09-14','churned'),
(1013,'SilverLine Corp',    'info@silverline.com',      'USA',    'Enterprise','2021-10-20','active'),
(1014,'FreshMart',          'it@freshmart.br',          'Brazil', 'SMB',       '2023-01-05','active'),
(1015,'BlueSky Analytics',  'data@bluesky.com',         'USA',    'SMB',       '2023-03-12','trial');
GO


-- ============================================================
--  TABLE 3: products
-- ============================================================
CREATE TABLE dbo.products (
    product_id    INT PRIMARY KEY,
    name          NVARCHAR(80)   NOT NULL,
    category      NVARCHAR(40)   NOT NULL,
    unit_price    DECIMAL(10,2)  NOT NULL,
    cost          DECIMAL(10,2)  NOT NULL
);

INSERT INTO dbo.products VALUES
(1, 'Analytics Pro Annual',    'Subscription', 12000.00, 1200.00),
(2, 'Analytics Pro Monthly',   'Subscription',  1200.00,  180.00),
(3, 'Data Connector - Basic',  'Add-on',         500.00,   60.00),
(4, 'Data Connector - Premium','Add-on',        1500.00,  200.00),
(5, 'Onboarding Package',      'Services',      3000.00, 1500.00),
(6, 'Custom Training',         'Services',      5000.00, 2500.00),
(7, 'Enterprise License',      'Subscription', 48000.00, 5000.00),
(8, 'API Access - 1M calls',   'Add-on',        2400.00,  300.00),
(9, 'Storage - 10TB',          'Infrastructure',1200.00,  400.00),
(10,'Priority Support',        'Services',      6000.00, 2000.00);
GO


-- ============================================================
--  TABLE 4: orders
--  Covers: LAG/LEAD (MoM growth), NTILE (spend quartiles),
--          aggregation, GROUP BY, joins
-- ============================================================
CREATE TABLE dbo.orders (
    order_id    INT PRIMARY KEY,
    customer_id INT          NOT NULL REFERENCES dbo.customers(customer_id),
    product_id  INT          NOT NULL REFERENCES dbo.products(product_id),
    sales_rep   INT          NULL     REFERENCES dbo.employees(employee_id),
    amount      DECIMAL(10,2)NOT NULL,
    order_date  DATE         NOT NULL,
    status      NVARCHAR(20) NOT NULL  -- 'completed','refunded','pending'
);

INSERT INTO dbo.orders VALUES
-- 2022
(1001, 1006, 7,  15, 48000.00, '2022-01-05', 'completed'),
(1002, 1001, 1,  13, 12000.00, '2022-01-12', 'completed'),
(1003, 1003, 7,  17, 48000.00, '2022-01-20', 'completed'),
(1004, 1009, 7,  13, 48000.00, '2022-02-03', 'completed'),
(1005, 1002, 1,  15, 12000.00, '2022-02-10', 'completed'),
(1006, 1005, 2,  17, 14400.00, '2022-02-14', 'completed'),
(1007, 1008, 1,  14, 12000.00, '2022-03-01', 'completed'),
(1008, 1001, 4,  15,  1500.00, '2022-03-15', 'completed'),
(1009, 1006, 8,  16,  2400.00, '2022-03-22', 'completed'),
(1010, 1003, 4,  17,  1500.00, '2022-04-01', 'completed'),
(1011, 1013, 7,  13, 48000.00, '2022-04-10', 'completed'),
(1012, 1009, 10, 14,  6000.00, '2022-04-18', 'completed'),
(1013, 1002, 3,  15,    500.00, '2022-05-02', 'completed'),
(1014, 1007, 2,  18,  1200.00, '2022-05-15', 'completed'),
(1015, 1011, 1,  17, 12000.00, '2022-05-28', 'completed'),
(1016, 1001, 9,  NULL, 1200.00, '2022-06-05', 'completed'),
(1017, 1006, 10, 13,  6000.00, '2022-06-12', 'completed'),
(1018, 1004, 2,  16,  1200.00, '2022-06-20', 'refunded'),
(1019, 1005, 3,  17,    500.00, '2022-07-08', 'completed'),
(1020, 1012, 2,  18,  1200.00, '2022-07-15', 'completed'),
(1021, 1008, 4,  14,  1500.00, '2022-07-22', 'completed'),
(1022, 1013, 8,  13,  2400.00, '2022-08-01', 'completed'),
(1023, 1009, 5,  NULL,3000.00, '2022-08-14', 'completed'),
(1024, 1003, 9,  17,  1200.00, '2022-08-25', 'completed'),
(1025, 1006, 7,  13, 48000.00, '2022-09-02', 'completed'),
(1026, 1001, 6,  15,  5000.00, '2022-09-18', 'completed'),
(1027, 1011, 4,  17,  1500.00, '2022-10-05', 'completed'),
(1028, 1002, 8,  16,  2400.00, '2022-10-20', 'completed'),
(1029, 1014, 2,  18,  1200.00, '2022-11-01', 'completed'),
(1030, 1009, 7,  13, 48000.00, '2022-11-15', 'completed'),
(1031, 1005, 4,  17,  1500.00, '2022-11-28', 'completed'),
(1032, 1013, 10, 14,  6000.00, '2022-12-05', 'completed'),
(1033, 1001, 7,  13, 48000.00, '2022-12-10', 'completed'),
(1034, 1008, 9,  NULL,1200.00, '2022-12-20', 'completed'),
-- 2023
(1035, 1006, 7,  13, 48000.00, '2023-01-08', 'completed'),
(1036, 1003, 7,  17, 48000.00, '2023-01-15', 'completed'),
(1037, 1015, 2,  19,  1200.00, '2023-01-22', 'completed'),
(1038, 1009, 10, 14,  6000.00, '2023-02-05', 'completed'),
(1039, 1013, 8,  16,  2400.00, '2023-02-12', 'completed'),
(1040, 1001, 4,  15,  1500.00, '2023-02-20', 'completed'),
(1041, 1011, 7,  17, 48000.00, '2023-03-01', 'completed'),
(1042, 1002, 6,  15,  5000.00, '2023-03-14', 'completed'),
(1043, 1005, 1,  17, 12000.00, '2023-03-22', 'completed'),
(1044, 1014, 3,  18,    500.00, '2023-04-04', 'completed'),
(1045, 1008, 7,  14, 48000.00, '2023-04-17', 'completed'),
(1046, 1006, 9,  13,  1200.00, '2023-04-28', 'completed'),
(1047, 1009, 7,  NULL,48000.00,'2023-05-10', 'completed'),
(1048, 1013, 4,  16,  1500.00, '2023-05-22', 'completed'),
(1049, 1015, 3,  19,    500.00, '2023-06-01', 'completed'),
(1050, 1001, 8,  15,  2400.00, '2023-06-15', 'completed'),
(1051, 1003, 10, 17,  6000.00, '2023-06-28', 'completed'),
(1052, 1011, 4,  17,  1500.00, '2023-07-08', 'completed'),
(1053, 1006, 6,  13,  5000.00, '2023-07-20', 'completed'),
(1054, 1002, 7,  15, 48000.00, '2023-08-05', 'completed'),
(1055, 1014, 2,  18,  1200.00, '2023-08-18', 'completed'),
(1056, 1009, 4,  14,  1500.00, '2023-08-30', 'completed'),
(1057, 1013, 7,  13, 48000.00, '2023-09-12', 'completed'),
(1058, 1005, 8,  17,  2400.00, '2023-09-25', 'completed'),
(1059, 1001, 10, 15,  6000.00, '2023-10-08', 'completed'),
(1060, 1008, 1,  14, 12000.00, '2023-10-20', 'completed'),
(1061, 1015, 4,  19,  1500.00, '2023-11-02', 'completed'),
(1062, 1006, 7,  13, 48000.00, '2023-11-15', 'completed'),
(1063, 1003, 9,  17,  1200.00, '2023-11-28', 'completed'),
(1064, 1011, 6,  17,  5000.00, '2023-12-08', 'completed'),
(1065, 1009, 7,  14, 48000.00, '2023-12-20', 'completed');
GO


-- ============================================================
--  TABLE 5: daily_metrics
--  Covers: LAG/LEAD, rolling windows (ROWS BETWEEN),
--          cumulative sums, time-series analysis
-- ============================================================
CREATE TABLE dbo.daily_metrics (
    metric_date      DATE         PRIMARY KEY,
    daily_signups    INT          NOT NULL,
    daily_revenue    DECIMAL(12,2)NOT NULL,
    daily_sessions   INT          NOT NULL,
    daily_churns     INT          NOT NULL
);

-- Generate 90 days of data (Jan–Mar 2024)
INSERT INTO dbo.daily_metrics VALUES
('2024-01-01', 42,  8400.00,  1820, 2),
('2024-01-02', 38,  7600.00,  1650, 1),
('2024-01-03', 55,  11000.00, 2100, 3),
('2024-01-04', 61,  12200.00, 2350, 2),
('2024-01-05', 48,  9600.00,  1940, 1),
('2024-01-06', 29,  5800.00,  1200, 0),
('2024-01-07', 31,  6200.00,  1280, 1),
('2024-01-08', 67,  13400.00, 2560, 4),
('2024-01-09', 72,  14400.00, 2740, 3),
('2024-01-10', 58,  11600.00, 2210, 2),
('2024-01-11', 63,  12600.00, 2400, 3),
('2024-01-12', 55,  11000.00, 2090, 1),
('2024-01-13', 34,  6800.00,  1310, 0),
('2024-01-14', 36,  7200.00,  1390, 2),
('2024-01-15', 81,  16200.00, 3100, 5),
('2024-01-16', 76,  15200.00, 2890, 4),
('2024-01-17', 69,  13800.00, 2630, 3),
('2024-01-18', 74,  14800.00, 2820, 2),
('2024-01-19', 68,  13600.00, 2590, 3),
('2024-01-20', 41,  8200.00,  1580, 1),
('2024-01-21', 43,  8600.00,  1640, 0),
('2024-01-22', 88,  17600.00, 3350, 6),
('2024-01-23', 92,  18400.00, 3500, 5),
('2024-01-24', 79,  15800.00, 3010, 4),
('2024-01-25', 84,  16800.00, 3200, 3),
('2024-01-26', 77,  15400.00, 2930, 4),
('2024-01-27', 45,  9000.00,  1720, 1),
('2024-01-28', 47,  9400.00,  1790, 2),
('2024-01-29', 95,  19000.00, 3620, 7),
('2024-01-30', 98,  19600.00, 3730, 6),
('2024-01-31', 88,  17600.00, 3350, 4),
('2024-02-01', 91,  18200.00, 3460, 5),
('2024-02-02', 83,  16600.00, 3160, 3),
('2024-02-03', 50,  10000.00, 1900, 2),
('2024-02-04', 52,  10400.00, 1980, 1),
('2024-02-05', 102, 20400.00, 3880, 8),
('2024-02-06', 108, 21600.00, 4110, 7),
('2024-02-07', 96,  19200.00, 3660, 5),
('2024-02-08', 101, 20200.00, 3850, 6),
('2024-02-09', 89,  17800.00, 3390, 4),
('2024-02-10', 54,  10800.00, 2060, 2),
('2024-02-11', 56,  11200.00, 2130, 1),
('2024-02-12', 112, 22400.00, 4260, 9),
('2024-02-13', 118, 23600.00, 4490, 8),
('2024-02-14', 105, 21000.00, 4000, 6),
('2024-02-15', 110, 22000.00, 4190, 7),
('2024-02-16', 97,  19400.00, 3690, 5),
('2024-02-17', 58,  11600.00, 2210, 2),
('2024-02-18', 60,  12000.00, 2280, 1),
('2024-02-19', 120, 24000.00, 4560, 10),
('2024-02-20', 125, 25000.00, 4750, 9),
('2024-02-21', 111, 22200.00, 4230, 7),
('2024-02-22', 116, 23200.00, 4420, 8),
('2024-02-23', 103, 20600.00, 3920, 5),
('2024-02-24', 62,  12400.00, 2360, 2),
('2024-02-25', 64,  12800.00, 2430, 1),
('2024-02-26', 128, 25600.00, 4870, 10),
('2024-02-27', 133, 26600.00, 5060, 11),
('2024-02-28', 119, 23800.00, 4530, 8),
('2024-02-29', 124, 24800.00, 4720, 9),
('2024-03-01', 114, 22800.00, 4340, 7),
('2024-03-02', 68,  13600.00, 2590, 3),
('2024-03-03', 70,  14000.00, 2660, 2),
('2024-03-04', 138, 27600.00, 5250, 12),
('2024-03-05', 143, 28600.00, 5440, 11),
('2024-03-06', 128, 25600.00, 4870, 9),
('2024-03-07', 134, 26800.00, 5100, 10),
('2024-03-08', 120, 24000.00, 4560, 8),
('2024-03-09', 72,  14400.00, 2740, 3),
('2024-03-10', 74,  14800.00, 2820, 2),
('2024-03-11', 149, 29800.00, 5670, 13),
('2024-03-12', 155, 31000.00, 5890, 12),
('2024-03-13', 138, 27600.00, 5250, 10),
('2024-03-14', 144, 28800.00, 5480, 11),
('2024-03-15', 130, 26000.00, 4950, 9),
('2024-03-16', 78,  15600.00, 2970, 3),
('2024-03-17', 80,  16000.00, 3040, 2),
('2024-03-18', 160, 32000.00, 6080, 14),
('2024-03-19', 166, 33200.00, 6310, 13),
('2024-03-20', 149, 29800.00, 5670, 11),
('2024-03-21', 155, 31000.00, 5890, 12),
('2024-03-22', 140, 28000.00, 5320, 10),
('2024-03-23', 84,  16800.00, 3200, 4),
('2024-03-24', 86,  17200.00, 3270, 3),
('2024-03-25', 171, 34200.00, 6500, 15),
('2024-03-26', 177, 35400.00, 6730, 14),
('2024-03-27', 158, 31600.00, 6010, 12),
('2024-03-28', 164, 32800.00, 6240, 13),
('2024-03-29', 149, 29800.00, 5670, 11),
('2024-03-30', 89,  17800.00, 3390, 4),
('2024-03-31', 91,  18200.00, 3460, 3);
GO


-- ============================================================
--  TABLE 6: logins
--  Covers: gaps-and-islands (streak analysis), LAG,
--          consecutive day detection
-- ============================================================
CREATE TABLE dbo.logins (
    login_id    INT IDENTITY(1,1) PRIMARY KEY,
    user_id     INT  NOT NULL,
    login_date  DATE NOT NULL
);

INSERT INTO dbo.logins (user_id, login_date) VALUES
-- User 101: 7-day streak in Jan, gap, then 5-day streak
(101,'2024-01-01'),(101,'2024-01-02'),(101,'2024-01-03'),
(101,'2024-01-04'),(101,'2024-01-05'),(101,'2024-01-06'),(101,'2024-01-07'),
(101,'2024-01-15'),(101,'2024-01-16'),(101,'2024-01-17'),
(101,'2024-01-18'),(101,'2024-01-19'),
-- User 102: irregular logins (no long streaks)
(102,'2024-01-02'),(102,'2024-01-04'),(102,'2024-01-07'),
(102,'2024-01-10'),(102,'2024-01-14'),(102,'2024-01-20'),
(102,'2024-01-25'),(102,'2024-02-01'),(102,'2024-02-08'),
-- User 103: 10-day streak
(103,'2024-01-05'),(103,'2024-01-06'),(103,'2024-01-07'),
(103,'2024-01-08'),(103,'2024-01-09'),(103,'2024-01-10'),
(103,'2024-01-11'),(103,'2024-01-12'),(103,'2024-01-13'),(103,'2024-01-14'),
(103,'2024-02-01'),(103,'2024-02-02'),
-- User 104: daily login (power user)
(104,'2024-01-01'),(104,'2024-01-02'),(104,'2024-01-03'),
(104,'2024-01-04'),(104,'2024-01-05'),(104,'2024-01-06'),
(104,'2024-01-07'),(104,'2024-01-08'),(104,'2024-01-09'),
(104,'2024-01-10'),(104,'2024-01-11'),(104,'2024-01-12'),
(104,'2024-01-13'),(104,'2024-01-14'),(104,'2024-01-15'),
-- User 105: one login only
(105,'2024-01-20');
GO


-- ============================================================
--  TABLE 7: events
--  Covers: funnel analysis, LEAD (next event), CTEs,
--          time-between-events
-- ============================================================
CREATE TABLE dbo.events (
    event_id    INT IDENTITY(1,1) PRIMARY KEY,
    user_id     INT          NOT NULL,
    event_type  NVARCHAR(40) NOT NULL,  -- 'signup','onboarding','trial','purchase','churn'
    event_date  DATE         NOT NULL,
    channel     NVARCHAR(20) NOT NULL   -- 'email','push','in_app','organic'
);

INSERT INTO dbo.events (user_id, event_type, event_date, channel) VALUES
-- Full funnel users
(201,'signup',      '2024-01-03','organic'),
(201,'onboarding',  '2024-01-04','in_app'),
(201,'trial',       '2024-01-05','in_app'),
(201,'purchase',    '2024-01-20','email'),
(202,'signup',      '2024-01-05','email'),
(202,'onboarding',  '2024-01-06','in_app'),
(202,'trial',       '2024-01-08','in_app'),
(202,'purchase',    '2024-01-25','email'),
(203,'signup',      '2024-01-10','push'),
(203,'onboarding',  '2024-01-11','in_app'),
(203,'trial',       '2024-01-12','push'),
(203,'purchase',    '2024-02-01','email'),
-- Dropped at trial
(204,'signup',      '2024-01-12','organic'),
(204,'onboarding',  '2024-01-13','in_app'),
(204,'trial',       '2024-01-14','in_app'),
-- Dropped at onboarding
(205,'signup',      '2024-01-15','email'),
(205,'onboarding',  '2024-01-16','in_app'),
-- Signed up only
(206,'signup',      '2024-01-18','push'),
(207,'signup',      '2024-01-20','organic'),
-- Purchased then churned
(208,'signup',      '2024-01-08','organic'),
(208,'onboarding',  '2024-01-09','in_app'),
(208,'trial',       '2024-01-10','in_app'),
(208,'purchase',    '2024-01-28','email'),
(208,'churn',       '2024-03-01','email'),
(209,'signup',      '2024-01-14','email'),
(209,'onboarding',  '2024-01-15','in_app'),
(209,'trial',       '2024-01-16','push'),
(209,'purchase',    '2024-02-05','email'),
(209,'churn',       '2024-03-15','email'),
-- Feb signups
(210,'signup',      '2024-02-01','organic'),
(210,'onboarding',  '2024-02-02','in_app'),
(210,'trial',       '2024-02-04','in_app'),
(210,'purchase',    '2024-02-20','email'),
(211,'signup',      '2024-02-05','push'),
(211,'onboarding',  '2024-02-06','in_app'),
(212,'signup',      '2024-02-10','email'),
(212,'onboarding',  '2024-02-11','in_app'),
(212,'trial',       '2024-02-13','in_app'),
(212,'purchase',    '2024-03-01','email');
GO


-- ============================================================
--  TABLE 8: notifications
--  Covers: PIVOT with CASE WHEN, GROUP BY, channel analysis
-- ============================================================
CREATE TABLE dbo.notifications (
    notif_id    INT IDENTITY(1,1) PRIMARY KEY,
    user_id     INT          NOT NULL,
    channel     NVARCHAR(20) NOT NULL,   -- 'email','push','in_app','sms'
    sent_date   DATE         NOT NULL,
    opened      BIT          NOT NULL DEFAULT 0,
    clicked     BIT          NOT NULL DEFAULT 0
);

INSERT INTO dbo.notifications (user_id, channel, sent_date, opened, clicked) VALUES
(201,'email',   '2024-01-03',1,1),(201,'push',    '2024-01-04',1,0),
(201,'in_app',  '2024-01-05',1,1),(201,'email',   '2024-01-10',1,1),
(201,'sms',     '2024-01-15',1,0),(201,'push',    '2024-01-20',0,0),
(202,'email',   '2024-01-05',1,0),(202,'push',    '2024-01-06',0,0),
(202,'in_app',  '2024-01-08',1,1),(202,'email',   '2024-01-12',1,1),
(202,'sms',     '2024-01-18',0,0),(202,'push',    '2024-01-22',1,0),
(203,'email',   '2024-01-10',0,0),(203,'push',    '2024-01-11',1,1),
(203,'in_app',  '2024-01-12',1,1),(203,'email',   '2024-01-20',1,0),
(203,'sms',     '2024-01-25',1,0),(203,'push',    '2024-02-01',1,1),
(204,'email',   '2024-01-12',1,1),(204,'push',    '2024-01-13',0,0),
(204,'in_app',  '2024-01-14',1,0),(204,'sms',     '2024-01-20',0,0),
(205,'email',   '2024-01-15',1,0),(205,'push',    '2024-01-16',1,1),
(205,'in_app',  '2024-01-18',0,0),(205,'email',   '2024-01-22',0,0),
(206,'email',   '2024-01-18',0,0),(206,'push',    '2024-01-19',0,0),
(207,'email',   '2024-01-20',1,0),(207,'push',    '2024-01-21',1,1),
(208,'email',   '2024-01-08',1,1),(208,'in_app',  '2024-01-10',1,1),
(208,'push',    '2024-01-28',1,0),(208,'email',   '2024-02-15',0,0),
(209,'email',   '2024-01-14',1,1),(209,'push',    '2024-01-16',1,0),
(209,'in_app',  '2024-01-20',1,1),(209,'sms',     '2024-02-05',1,0),
(210,'email',   '2024-02-01',1,1),(210,'push',    '2024-02-02',1,1),
(210,'in_app',  '2024-02-04',1,1),(210,'email',   '2024-02-10',1,0),
(211,'email',   '2024-02-05',0,0),(211,'push',    '2024-02-06',1,0),
(212,'email',   '2024-02-10',1,1),(212,'push',    '2024-02-11',1,0),
(212,'in_app',  '2024-02-13',1,1),(212,'sms',     '2024-02-20',0,0);
GO


-- ============================================================
--  VERIFY  — quick sanity check row counts
-- ============================================================
SELECT 'employees'     AS [table], COUNT(*) AS rows FROM dbo.employees     UNION ALL
SELECT 'customers',                COUNT(*)          FROM dbo.customers     UNION ALL
SELECT 'products',                 COUNT(*)          FROM dbo.products      UNION ALL
SELECT 'orders',                   COUNT(*)          FROM dbo.orders        UNION ALL
SELECT 'daily_metrics',            COUNT(*)          FROM dbo.daily_metrics UNION ALL
SELECT 'logins',                   COUNT(*)          FROM dbo.logins        UNION ALL
SELECT 'events',                   COUNT(*)          FROM dbo.events        UNION ALL
SELECT 'notifications',            COUNT(*)          FROM dbo.notifications;
GO

PRINT '✅ All tables created and loaded successfully.';
PRINT '';
PRINT 'Tables ready:';
PRINT '  dbo.employees     → ROW_NUMBER, RANK, DENSE_RANK, NTILE, recursive CTE, org hierarchy';
PRINT '  dbo.customers     → JOINs, segmentation, aggregation';
PRINT '  dbo.products      → JOINs, margin calculations';
PRINT '  dbo.orders        → LAG/LEAD (MoM growth), NTILE (spend quartiles), CTEs';
PRINT '  dbo.daily_metrics → Rolling windows (ROWS BETWEEN), cumulative SUM, time-series';
PRINT '  dbo.logins        → Gaps-and-islands (streak analysis)';
PRINT '  dbo.events        → Funnel analysis, LEAD (next event), CTEs';
PRINT '  dbo.notifications → PIVOT with CASE WHEN, channel analysis';
GO


-- ============================================================
--  STARTER PRACTICE QUERIES
--  Uncomment and run each block to try the concepts
-- ============================================================

-- ─── WEEK 1: ROW_NUMBER, RANK, DENSE_RANK, NTILE ────────────

-- Q1: Top 2 earners per department (ROW_NUMBER dedup pattern)
/*
SELECT department, name, salary
FROM (
    SELECT
        department, name, salary,
        ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
    FROM dbo.employees
) ranked
WHERE rn <= 2;
*/

-- Q2: RANK vs DENSE_RANK — spot the difference on tied salaries
/*
SELECT
    department, name, salary,
    RANK()       OVER (PARTITION BY department ORDER BY salary DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dense_rnk
FROM dbo.employees
WHERE department IN ('Engineering','Sales')
ORDER BY department, salary DESC;
*/

-- Q3: NTILE — segment customers into spend quartiles
/*
SELECT
    c.customer_id, c.name,
    SUM(o.amount) AS total_spend,
    NTILE(4) OVER (ORDER BY SUM(o.amount) DESC) AS spend_quartile
FROM dbo.customers c
JOIN dbo.orders o ON c.customer_id = o.customer_id
WHERE o.status = 'completed'
GROUP BY c.customer_id, c.name
ORDER BY total_spend DESC;
*/


-- ─── WEEK 2: LAG, LEAD, Rolling Windows ─────────────────────

-- Q4: Day-over-day signup change using LAG
/*
SELECT
    metric_date,
    daily_signups,
    LAG(daily_signups, 1, 0) OVER (ORDER BY metric_date) AS prev_day,
    daily_signups - LAG(daily_signups, 1, 0) OVER (ORDER BY metric_date) AS dod_change
FROM dbo.daily_metrics
ORDER BY metric_date;
*/

-- Q5: 7-day rolling average signups
/*
SELECT
    metric_date,
    daily_signups,
    AVG(CAST(daily_signups AS DECIMAL)) OVER (
        ORDER BY metric_date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS rolling_7d_avg,
    SUM(daily_signups) OVER (
        ORDER BY metric_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_signups
FROM dbo.daily_metrics;
*/


-- ─── WEEK 3: CTEs ───────────────────────────────────────────

-- Q6: Multi-step CTE — top spending active customers by segment
/*
WITH completed_orders AS (
    SELECT customer_id, SUM(amount) AS total_spend
    FROM dbo.orders
    WHERE status = 'completed'
    GROUP BY customer_id
),
ranked_customers AS (
    SELECT
        c.customer_id, c.name, c.segment,
        co.total_spend,
        ROW_NUMBER() OVER (PARTITION BY c.segment ORDER BY co.total_spend DESC) AS rn
    FROM dbo.customers c
    JOIN completed_orders co ON c.customer_id = co.customer_id
    WHERE c.status = 'active'
)
SELECT segment, name, total_spend
FROM ranked_customers
WHERE rn <= 2
ORDER BY segment, total_spend DESC;
*/

-- Q7: Recursive CTE — org hierarchy (who reports to the CEO?)
/*
WITH RECURSIVE_ORG AS (
    SELECT employee_id, name, manager_id, job_title, 1 AS depth
    FROM dbo.employees
    WHERE manager_id IS NULL   -- start at CEO

    UNION ALL

    SELECT e.employee_id, e.name, e.manager_id, e.job_title, r.depth + 1
    FROM dbo.employees e
    JOIN RECURSIVE_ORG r ON e.manager_id = r.employee_id
)
SELECT depth, name, job_title
FROM RECURSIVE_ORG
ORDER BY depth, name;
*/


-- ─── WEEK 4: Funnel & PIVOT ──────────────────────────────────

-- Q8: Funnel conversion — how many users reach each step?
/*
SELECT
    event_type,
    COUNT(DISTINCT user_id) AS users,
    ROUND(100.0 * COUNT(DISTINCT user_id) /
        MAX(COUNT(DISTINCT user_id)) OVER (), 1) AS pct_of_signups
FROM dbo.events
GROUP BY event_type
ORDER BY users DESC;
*/

-- Q9: Notification channel breakdown per user (PIVOT with CASE WHEN)
/*
SELECT
    user_id,
    SUM(CASE WHEN channel = 'email'  THEN 1 ELSE 0 END) AS email_count,
    SUM(CASE WHEN channel = 'push'   THEN 1 ELSE 0 END) AS push_count,
    SUM(CASE WHEN channel = 'in_app' THEN 1 ELSE 0 END) AS in_app_count,
    SUM(CASE WHEN channel = 'sms'    THEN 1 ELSE 0 END) AS sms_count,
    ROUND(100.0 * SUM(CAST(opened AS INT)) / COUNT(*), 1) AS open_rate_pct
FROM dbo.notifications
GROUP BY user_id
ORDER BY user_id;
*/

-- Q10: Gaps-and-islands — find each user's login streaks
/*
WITH numbered AS (
    SELECT
        user_id,
        login_date,
        ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY login_date) AS rn
    FROM dbo.logins
),
island_key AS (
    SELECT
        user_id,
        login_date,
        DATEADD(DAY, -rn, login_date) AS streak_group   -- same value = same streak
    FROM numbered
)
SELECT
    user_id,
    MIN(login_date) AS streak_start,
    MAX(login_date) AS streak_end,
    COUNT(*)        AS streak_length_days
FROM island_key
GROUP BY user_id, streak_group
ORDER BY streak_length_days DESC;
*/
