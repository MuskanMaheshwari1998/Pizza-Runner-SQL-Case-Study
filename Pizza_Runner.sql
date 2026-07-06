CREATE DATABASE pizza_runner;
use pizza_runner;

CREATE TABLE runners (  runner_id INTEGER, registration_date DATE );
INSERT INTO runners VALUES (1, '2021-01-01'), (2, '2021-01-03'), (3, '2021-01-08'), (4, '2021-01-15');
SELECT * FROM runners;

CREATE TABLE customer_orders ( order_id INTEGER, customer_id INTEGER, pizza_id INTEGER, exclusions VARCHAR(4), extras VARCHAR(4), order_time TIMESTAMP );
INSERT INTO customer_orders VALUES ('1', '101', '1', NULL, NULL, '2020-01-01 18:05:02'), ('2', '101', '1', NULL, NULL, '2020-01-01 19:00:52'),
('3', '102', '1', NULL, NULL, '2020-01-02 23:51:23'), ('3', '102', '2', NULL, NULL, '2020-01-02 23:51:23'), ('4', '103', '1', '4', NULL, '2020-01-04 13:23:46'),
('4', '103', '1', '4', NULL, '2020-01-04 13:23:46'), ('4', '103', '2', '4', NULL, '2020-01-04 13:23:46'), ('5', '104', '1', NULL, '1', '2020-01-08 21:00:29'),
('6', '101', '2', NULL, NULL, '2020-01-08 21:03:13'), ('7', '105', '2', NULL, '1', '2020-01-08 21:20:29'),('8', '102', '1', NULL,NULL, '2020-01-09 23:54:33'),
('9', '103', '1', '4', '1, 5', '2020-01-10 11:22:59'), ('10', '104', '1', NULL, NULL, '2020-01-11 18:34:49'), ('10', '104', '1', '2, 6', '1, 4', '2020-01-11 18:34:49');
SELECT * FROM customer_orders;

CREATE TABLE runner_orders ( order_id INTEGER, runner_id INTEGER, pickup_time VARCHAR(19), distance VARCHAR(7), duration VARCHAR(10), cancellation VARCHAR(23) );
INSERT INTO runner_orders VALUES ('1', '1', '2020-01-01 18:15:34', '20', '32', NULL), ('2', '1', '2020-01-01 19:10:54', '20', '27', NULL),
('3', '1', '2020-01-03 00:12:37', '13.4', '20', NULL), ('4', '2', '2020-01-04 13:53:03', '23.4', '40', NULL), ('5', '3', '2020-01-08 21:10:57', '10', '15', NULL),
('6', '3', NULL,NULL,NULL, 'Restaurant Cancellation'), ('7', '2', '2020-01-08 21:30:45', '25', '25', NULL), ('8', '2', '2020-01-10 00:15:02', '23.4', '15', NULL),
('9', '2', NULL,NULL,NULL, 'Customer Cancellation'), ('10', '1', '2020-01-11 18:50:20', '10', '10', NULL);
SELECT * FROM runner_orders;

CREATE TABLE pizza_names ( pizza_id INTEGER, pizza_name TEXT );
INSERT INTO pizza_names VALUES (1, 'Meatlovers'), (2, 'Vegetarian');
SELECT * FROM pizza_names;

CREATE TABLE pizza_recipes ( pizza_id INTEGER, toppings TEXT );
INSERT INTO pizza_recipes VALUES (1, '1, 2, 3, 4, 5, 6, 8, 10'), (2, '4, 6, 7, 9, 11, 12');
SELECT * FROM pizza_recipes;

CREATE TABLE pizza_toppings ( topping_id INTEGER, topping_name TEXT );
INSERT INTO pizza_toppings VALUES (1, 'Bacon'), (2, 'BBQ Sauce'), (3, 'Beef'), (4, 'Cheese'), (5, 'Chicken'), (6, 'Mushrooms'), (7, 'Onions'), (8, 'Pepperoni'),
(9, 'Peppers'), (10, 'Salami'), (11, 'Tomatoes'), (12, 'Tomato Sauce');
SELECT * FROM pizza_toppings;


-- ------------------------------------------------------------------ CASE STUDY ------------------------------------------------------------------------------

-- ----------------------------------------------------------------- PIZZA METRICS ----------------------------------------------------------------------------

-- 1. How many pizzas were ordered?
SELECT COUNT(pizza_id) FROM customer_orders;

-- 2. How many unique customer orders were made?
SELECT COUNT(DISTINCT order_id) as unique_orders FROM customer_orders;

-- 3. How many successful orders were delivered by each runner?
SELECT runner_id, COUNT(order_id) as order_delivered FROM runner_orders where cancellation is null group by runner_id;

-- 4. How many of each type of pizza was delivered?
SELECT p.pizza_name, COUNT(r.order_id) as no_of_pizza FROM runner_orders r JOIN customer_orders c ON r.order_id = c.order_id JOIN pizza_names p 
ON p.pizza_id = c.pizza_id where r.cancellation is null group by p.pizza_name;

-- 5. How many Vegetarian and Meatlovers were ordered by each customer?
SELECT c.customer_id, SUM(CASE WHEN pizza_name = 'Meatlovers' THEN 1 ELSE 0 END) AS meatlovers_count,
SUM(CASE WHEN pizza_name = 'Vegetarian' THEN 1 ELSE 0 END) AS vegetarian_count FROM customer_orders c JOIN pizza_names p ON c.pizza_id = p.pizza_id 
group by c.customer_id order by c.customer_id;

-- 6. What was the maximum number of pizzas delivered in a single order?
SELECT max(pizza_count) AS max_pizzas_in_order FROM (SELECT c.order_id, count(*) as pizza_count FROM customer_orders c JOIN runner_orders r 
ON c.order_id = r.order_id WHERE r.cancellation is null group by c.order_id) sub;

-- 7. For each customer, how many delivered pizzas had at least 1 change and how many had no changes?
SELECT c.customer_id, SUM(CASE WHEN c.exclusions IS NOT NULL OR c.extras IS NOT NULL THEN 1 ELSE 0 END) as pizza_with_changes, 
SUM(CASE WHEN c.exclusions IS NULL AND c.extras IS NULL THEN 1 ELSE 0 END) as pizza_with_no_changes from customer_orders c JOIN runner_orders r 
ON c.order_id = r.order_id WHERE r.cancellation IS NULL GROUP BY c.customer_id;

-- 8. How many pizzas were delivered that had both exclusions and extras?
SELECT count(c.pizza_id) AS pizzas_with_both_changes FROM customer_orders c JOIN runner_orders r ON c.order_id = r.order_id 
WHERE r.cancellation IS NOT NULL AND c.exclusions IS NOT NULL AND c.extras IS NOT NULL;

-- 9. What was the total volume of pizzas ordered for each hour of the day?
SELECT EXTRACT(HOUR FROM order_time) AS order_hour, COUNT(*) AS total_pizzas FROM customer_orders GROUP BY order_hour ORDER BY order_hour;

-- 10. What was the volume of orders for each day of the week?
SELECT DAYNAME(order_time) AS day_name, COUNT(DISTINCT order_id) AS total_pizzas FROM customer_orders GROUP BY day_name ORDER BY total_pizzas DESC;

-- ------------------------------------------------------ RUNNER AND CUSTOMER EXPERIENCE -----------------------------------------------------------------------

-- 1. How many runners signed up for each 1 week period? (i.e. week starts 2021-01-01)
SELECT FLOOR(DATEDIFF(registration_date, '2021-01-01')/7) + 1 AS week_number, COUNT(*) AS runners_signed_up FROM runners 
GROUP BY week_number ORDER BY week_number;

-- 2. What was the average time in minutes it took for each runner to arrive at the Pizza Runner HQ to pickup the order?
SELECT r.runner_id, ROUND(AVG(TIMESTAMPDIFF(MINUTE, c.order_time, r.pickup_time)),1) AS avg_pickup_time_minutes FROM runner_orders r JOIN customer_orders c ON 
c.order_id = r.order_id WHERE r.cancellation IS NULL GROUP BY r.runner_id ORDER BY r.runner_id;

-- 3. Is there any relationship between the number of pizzas and how long the order takes to prepare?
SELECT c.order_id, COUNT(*) AS pizza_count, ROUND(AVG(TIMESTAMPDIFF(MINUTE, c.order_time, r.pickup_time)),0) AS prep_time FROM runner_orders r 
JOIN customer_orders c ON c.order_id = r.order_id WHERE r.pickup_time IS NOT NULL AND r.cancellation IS NULL GROUP BY r.order_id;

-- 4. What was the average distance travelled for each customer?
SELECT c.customer_id, ROUND(AVG(r.distance),2) AS avg_distance_km FROM runner_orders r JOIN customer_orders c ON r.order_id = c.order_id 
WHERE r.distance IS NOT NULL AND r.cancellation IS NULL GROUP BY c.customer_id;

-- 5. What was the difference between the longest and shortest delivery times for all orders?
SELECT CONCAT(MAX(duration) - MIN(duration),' minutes') AS delivery_times FROM runner_orders WHERE duration IS NOT NULL and cancellation IS NULL;

-- 6. What was the average speed for each runner for each delivery and do you notice any trend for these values?
SELECT runner_id, order_id, ROUND(AVG(distance/duration*60),1) AS avg_speed FROM runner_orders 
WHERE distance IS NOT NULL AND duration IS NOT NULL AND cancellation IS NULL GROUP BY runner_id, order_id ORDER BY runner_id, order_id;

-- 7. What is the successful delivery percentage for each runner?
WITH order_status AS (SELECT runner_id, CASE WHEN cancellation IS NULL THEN 1 ELSE 0 END AS is_success FROM runner_orders)
SELECT runner_id, COUNT(*) AS total_orders, SUM(is_success) AS successful_orders, 
CONCAT(ROUND(SUM(is_success) * 100 / COUNT(*),0),'%') AS successful_delivery_percentage FROM order_status GROUP BY runner_id;

-- ---------------------------------------------------------- INGREDIENT OPTIMISATION --------------------------------------------------------------------------

-- 1. What are the standard ingredients for each pizza?
SELECT pn.pizza_name, pt.topping_name FROM pizza_names pn JOIN pizza_recipes pr ON pn.pizza_id = pr.pizza_id 
JOIN pizza_toppings pt ON FIND_IN_SET(pt.topping_id, REPLACE(pr.toppings, ' ', '')) ORDER BY pn.pizza_name, pt.topping_name;

-- 2. What was the most commonly added extra?
WITH RECURSIVE split_extras AS (
SELECT order_id, TRIM(SUBSTRING_INDEX(extras, ',', 1)) AS topping_id, SUBSTRING(extras, LENGTH(SUBSTRING_INDEX(extras, ',', 1)) + 2) AS rest
FROM customer_orders WHERE extras IS NOT NULL     
UNION ALL
SELECT order_id, TRIM(SUBSTRING_INDEX(rest, ',', 1)), SUBSTRING(rest, LENGTH(SUBSTRING_INDEX(rest, ',', 1)) + 2) FROM split_extras WHERE rest <> '')
SELECT pt.topping_name, COUNT(*) AS frequency FROM split_extras se JOIN pizza_toppings pt ON pt.topping_id = se.topping_id
GROUP BY pt.topping_name ORDER BY frequency DESC LIMIT 1;

-- 3. What was the most common exclusion?
WITH RECURSIVE split_exclusion AS (
SELECT order_id, TRIM(SUBSTRING_INDEX(exclusions, ',', 1)) AS topping_id, SUBSTRING(exclusions, LENGTH(SUBSTRING_INDEX(exclusions, ',', 1)) + 2) AS rest
FROM customer_orders WHERE exclusions IS NOT NULL     
UNION ALL
SELECT order_id, TRIM(SUBSTRING_INDEX(rest, ',', 1)), SUBSTRING(rest, LENGTH(SUBSTRING_INDEX(rest, ',', 1)) + 2) FROM split_exclusion WHERE rest <> '')
SELECT pt.topping_name, COUNT(*) AS frequency FROM split_exclusion se JOIN pizza_toppings pt ON pt.topping_id = se.topping_id
GROUP BY pt.topping_name ORDER BY frequency DESC LIMIT 1;

-- 4. Generate an order item for each record in the customers_orders table in the format of one of the following:
-- Meat Lovers
-- Meat Lovers - Exclude Beef
-- Meat Lovers - Extra Bacon
-- Meat Lovers - Exclude Cheese, Bacon - Extra Mushroom, Peppers
SELECT c.order_id, 
CONCAT(pn.pizza_name, CASE WHEN c.exclusions IS NOT NULL THEN CONCAT(' - Exclude ', ( 
SELECT GROUP_CONCAT(pt.topping_name ORDER BY pt.topping_name SEPARATOR ', ') FROM pizza_toppings pt
WHERE FIND_IN_SET(pt.topping_id, REPLACE(c.exclusions, ' ', '')))) ELSE '' END,
CASE WHEN c.extras IS NOT NULL THEN CONCAT(' - Extra ',(
SELECT GROUP_CONCAT(pt.topping_name ORDER BY pt.topping_name SEPARATOR ', ') FROM pizza_toppings pt
WHERE FIND_IN_SET(pt.topping_id, REPLACE(c.extras, ' ', '')))) ELSE '' END) AS order_item
FROM customer_orders c JOIN pizza_names pn ON c.pizza_id = pn.pizza_id WHERE pn.pizza_name = 'Meatlovers' ORDER BY c.order_id;

-- 5. Generate an alphabetically ordered comma separated ingredient list for each pizza order from the customer_orders table and 
-- add a 2x in front of any relevant ingredients
-- For example: "Meat Lovers: 2xBacon, Beef, ... , Salami"
WITH all_toppings AS ( -- base toppings
SELECT co.order_id, pn.pizza_name, pt.topping_name FROM customer_orders co JOIN pizza_names pn ON co.pizza_id = pn.pizza_id 
JOIN pizza_recipes pr ON co.pizza_id = pr.pizza_id JOIN pizza_toppings pt ON FIND_IN_SET(pt.topping_id, REPLACE(pr.toppings, ' ', ''))
UNION ALL
-- extras
SELECT co.order_id, pn.pizza_name, pt.topping_name FROM customer_orders co JOIN pizza_names pn ON co.pizza_id = pn.pizza_id JOIN pizza_toppings pt 
ON FIND_IN_SET(pt.topping_id, REPLACE(co.extras, ' ', '')) WHERE co.extras IS NOT NULL)
-- FIRST: count toppings
, topping_counts AS (SELECT order_id, pizza_name, topping_name, COUNT(*) AS topping_count FROM all_toppings GROUP BY order_id, pizza_name, topping_name)
-- THEN: format output
SELECT order_id, CONCAT(pizza_name, ': ',GROUP_CONCAT(CASE WHEN topping_count > 1 THEN CONCAT(topping_count, 'x', topping_name) ELSE topping_name END
ORDER BY topping_name SEPARATOR ', ')) AS ingredient_list FROM topping_counts GROUP BY order_id, pizza_name ORDER BY order_id;
 
-- 6. What is the total quantity of each ingredient used in all delivered pizzas sorted by most frequent first?
WITH delivered_orders AS (
SELECT co.* FROM customer_orders co JOIN runner_orders ro ON co.order_id = ro.order_id WHERE ro.cancellation IS NULL ),
-- base toppings
base_toppings AS (
SELECT do.order_id, pt.topping_id, pt.topping_name FROM delivered_orders do JOIN pizza_recipes pr ON do.pizza_id = pr.pizza_id JOIN pizza_toppings pt 
ON FIND_IN_SET(pt.topping_id, REPLACE(pr.toppings, ' ', ''))),
-- remove exclusions
filtered_toppings AS (
SELECT bt.* FROM base_toppings bt LEFT JOIN delivered_orders do ON bt.order_id = do.order_id WHERE do.exclusions IS NULL
OR NOT FIND_IN_SET(bt.topping_id, REPLACE(do.exclusions, ' ', ''))),
-- extras
extras AS (
SELECT do.order_id, pt.topping_id, pt.topping_name FROM delivered_orders do JOIN pizza_toppings pt ON FIND_IN_SET(pt.topping_id, REPLACE(do.extras, ' ', '')) 
WHERE do.extras IS NOT NULL),
-- combine everything
all_toppings AS ( 
SELECT topping_name FROM filtered_toppings UNION ALL SELECT topping_name FROM extras)
-- final count
SELECT topping_name, COUNT(*) AS total_quantity FROM all_toppings GROUP BY topping_name ORDER BY total_quantity DESC;

-- ---------------------------------------------------------------- PRICING AND RATINGS -----------------------------------------------------------------------

-- 1. If a Meat Lovers pizza costs $12 and Vegetarian costs $10 and there were no charges for changes 
-- how much money has Pizza Runner made so far if there are no delivery fees?
SELECT SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 ELSE 10 END) AS total_revenue FROM pizza_names pn JOIN customer_orders c ON pn.pizza_id = c.pizza_id
JOIN runner_orders r ON c.order_id = r.order_id WHERE r.cancellation IS NULL;

-- 2. What if there was an additional $1 charge for any pizza extras?
-- Add cheese is $1 extra
SELECT SUM(CASE WHEN pn.pizza_name = 'Meatlovers' THEN 12 ELSE 10 END + 
CASE WHEN co.extras IS NULL THEN 0 ELSE LENGTH(REPLACE(co.extras, ' ', '')) - LENGTH(REPLACE(REPLACE(co.extras, ' ', ''), ',', '')) + 1 END) AS total_revenue
FROM customer_orders co JOIN runner_orders ro ON co.order_id = ro.order_id JOIN pizza_names pn ON co.pizza_id = pn.pizza_id WHERE ro.cancellation IS NULL;
