-- SUP-10  Can't find a customer by last name
-- Type: data problem (extra spaces in names) + small bug (search is an exact match)

-- 1. What the front desk sees: exact match.
SELECT COUNT(*) AS found_by_exact_search FROM customers WHERE last_name = 'Thompson';

-- 2. The same search with spaces ignored finds one more.
SELECT customer_id, '[' || last_name || ']' AS last_name_with_brackets
FROM customers
WHERE TRIM(last_name) = 'Thompson' AND last_name <> 'Thompson';

-- 3. Everyone with extra spaces in a name.
SELECT customer_id, '[' || first_name || ']' AS first_name, '[' || last_name || ']' AS last_name
FROM customers
WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name)
ORDER BY customer_id;

-- ---------- FIX ----------
INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-10', 'customers', customer_id, 'first_name',
       first_name, TRIM(first_name), 'removed extra spaces'
FROM customers WHERE first_name <> TRIM(first_name);

INSERT INTO corrections_log
SELECT CURRENT_TIMESTAMP, 'SUP-10', 'customers', customer_id, 'last_name',
       last_name, TRIM(last_name), 'removed extra spaces'
FROM customers WHERE last_name <> TRIM(last_name);

UPDATE customers
SET first_name = TRIM(first_name), last_name = TRIM(last_name)
WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name);

-- ---------- CHECK ----------
SELECT COUNT(*) AS found_by_exact_search_now FROM customers WHERE last_name = 'Thompson';
SELECT COUNT(*) AS names_with_spaces_left
FROM customers WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name);
