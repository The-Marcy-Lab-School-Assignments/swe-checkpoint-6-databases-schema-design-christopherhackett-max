-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================

DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================

CREATE TABLE chefs (
    chef_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    hometown TEXT NOT NULL,
    specialty_cuisine TEXT NOT NULL
);

CREATE TABLE ingredients (
    ingredient_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    unit TEXT NOT NULL
);

CREATE TABLE recipes (
    recipie_id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    cook_time INT NOT NULL,
    chef_id INT NOT NULL REFERENCES chefs(chef_id)
);

CREATE TABLE recipe_ingredients (
    recipe_ingredient_id SERIAL PRIMARY KEY,
    recipie_id INT REFERENCES recipes(recipie_id),
    ingredient_id INT REFERENCES ingredients(ingredient_id),
    UNIQUE(recipie_id, ingredient_id),
    quantity INT NOT NULL
);

-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================

-- Chefs
INSERT INTO chefs (name, hometown, specialty_cuisine) VALUES
  ('Marcus Samuelsson', 'Gothenburg, Sweden', 'African'),
  ('Sofia Reyes', 'Mexico City, Mexico', 'Mexican'),
  ('James Park', 'Seoul, South Korea', 'Korean'),
  ('Lena Bauer', 'Munich, Germany', 'German');

-- Ingredients
INSERT INTO ingredients (name, unit) VALUES
  ('rice', 'cups'),
  ('tomato', 'whole'),
  ('onion', 'whole'),
  ('garlic', 'cloves'),
  ('olive oil', 'tbsp'),
  ('chicken broth', 'cups'),
  ('scotch bonnet pepper', 'whole'),
  ('tomato paste', 'tbsp'),
  ('beef', 'lbs'),
  ('soy sauce', 'tbsp'),
  ('sesame oil', 'tbsp'),
  ('ginger', 'tsp'),
  ('sauerkraut', 'cups'),
  ('pork', 'lbs'),
  ('black pepper', 'tsp');

-- Recipes
INSERT INTO recipes (title, description, cook_time, chef_id) VALUES
  ('Jollof Rice',      'West African spiced tomato rice',           45, 1),
  ('Marcus Beef Stew', 'Slow-cooked beef stew with aromatics',      90, 1),
  ('Tacos al Pastor',  'Marinated pork tacos',                      40, 2),
  ('Bibimbap',         'Korean rice bowl with vegetables and beef',  30, 3),
  ('Beef Bulgogi',     'Marinated grilled beef with sesame',         25, 3),
  ('Sauerbraten',      'German pot roast with sauerkraut',          120, 4);

-- Recipe Ingredients
INSERT INTO recipe_ingredients (recipie_id, ingredient_id, quantity) VALUES
  -- Jollof Rice: rice, tomato, onion, garlic, chicken broth, scotch bonnet, tomato paste
  (1, 1, 3), (1, 2, 4), (1, 3, 2), (1, 4, 4), (1, 6, 2), (1, 7, 2), (1, 8, 2),

  -- Marcus Beef Stew: beef, onion, garlic, tomato, olive oil, black pepper, chicken broth
  (2, 9, 2), (2, 3, 2), (2, 4, 3), (2, 2, 3), (2, 5, 2), (2, 15, 1), (2, 6, 2),

  -- Tacos al Pastor: pork, onion, garlic, tomato paste, black pepper
  (3, 14, 2), (3, 3, 1), (3, 4, 3), (3, 8, 2), (3, 15, 1),

  -- Bibimbap: rice, beef, soy sauce, sesame oil, garlic, ginger
  (4, 1, 2), (4, 9, 1), (4, 10, 3), (4, 11, 2), (4, 4, 3), (4, 12, 1),

  -- Beef Bulgogi: beef, soy sauce, sesame oil, garlic, ginger, onion
  (5, 9, 2), (5, 10, 3), (5, 11, 2), (5, 4, 4), (5, 12, 2), (5, 3, 1),

  -- Sauerbraten: beef, sauerkraut, onion, garlic, black pepper
  (6, 9, 3), (6, 13, 2), (6, 3, 2), (6, 4, 2), (6, 15, 1);

-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.

SELECT recipes.title, recipes.cook_time FROM recipes JOIN chefs ON recipes.chef_id = chefs.chef_id WHERE chefs.name = 'Marcus Samuelsson';

-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.

SELECT ingredients.name, ingredients.unit, recipe_ingredients.quantity FROM recipe_ingredients JOIN recipes ON recipe_ingredients.recipie_id = recipes.recipie_id JOIN ingredients ON recipe_ingredients.ingredient_id = ingredients.ingredient_id WHERE recipes.title = 'Jollof Rice';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.

SELECT chefs.name, COUNT(recipes.recipie_id) AS recipe_count FROM chefs LEFT JOIN recipes ON chefs.chef_id = recipes.chef_id GROUP BY chefs.chef_id, chefs.name ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.

SELECT ingredients.name, COUNT(recipe_ingredients.recipie_id) AS recipe_count FROM ingredients JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id GROUP BY ingredients.ingredient_id, ingredients.name HAVING COUNT(recipe_ingredients.recipie_id) > 3;