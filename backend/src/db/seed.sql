-- Optional starter data. Run after schema.sql:
--   mysql -u root -p ceylon_vault < src/db/seed.sql

INSERT INTO categories (name, icon_name, is_expense) VALUES
    ('Food', 'restaurant', 1),
    ('Transport', 'directions_car', 1),
    ('Shopping', 'shopping_bag', 1),
    ('Bills', 'receipt_long', 1),
    ('Entertainment', 'movie', 1),
    ('Health', 'local_hospital', 1),
    ('Other Expense', 'category', 1),
    ('Salary', 'work', 0),
    ('Freelance', 'laptop', 0),
    ('Other Income', 'attach_money', 0);

INSERT INTO transactions (title, amount, is_expense, category_id, txn_date) VALUES
    ('Salary - August', 1200.00, 0, 8, '2026-08-01'),
    ('Keells Grocery', 45.50, 1, 1, '2026-08-03'),
    ('PickMe Ride', 6.20, 1, 2, '2026-08-05'),
    ('Electricity Bill', 32.00, 1, 4, '2026-08-08');
