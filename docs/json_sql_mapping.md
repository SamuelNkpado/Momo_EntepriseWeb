JSON ↔ SQL mapping

This document maps the JSON examples in `examples/json_schemas.json` to the SQL schema in `database/database_setup.sql`.

- Users
  - JSON: `user_example` -> fields: `user_id` (INT), `name` (VARCHAR), `phone_number` (VARCHAR)
  - SQL: `Users(user_id, name, phone_number)`

- Transaction_Categories
  - JSON: `transaction_category_example` -> `category_id`, `category_name`, `description`
  - SQL: `Transaction_Categories(category_id, category_name, description)`

- Transactions
  - JSON: `transaction_complete_example` -> `transaction_id` (BIGINT as string in JSON to avoid JS precision loss), `amount` (number), `transaction_date` (ISO 8601 string), `balance_after`, `fee`, `category` (nested object)
  - SQL: `Transactions(transaction_id BIGINT, amount DECIMAL(12,2), transaction_date DATETIME, balance_after DECIMAL, fee DECIMAL, category_id INT)`
  - Note: JSON nests the category object; when persisting, use `category.category_id` to set `Transactions.category_id`.

- Transaction_Participants
  - JSON: `participants` array with objects `{ role, user }` where `user.user_id` maps to `user_id` in SQL.
  - SQL: `Transaction_Participants(transaction_id, user_id, role)`

- System_Logs
  - JSON: `system_log_example` -> `log_id`, `transaction_id`, `action`, `timestamp` (ISO 8601)
  - SQL: `System_Logs(log_id, transaction_id, action, timestamp)`

Design decisions and notes:
- `transaction_id` is stored as BIGINT in SQL; JSON uses a string for large integers to avoid JavaScript number precision issues. Document this in API contracts.
- Timestamps in JSON use ISO 8601 (`YYYY-MM-DDTHH:MM:SSZ`). When ingesting, parse to MySQL DATETIME.
- The JSON representation is denormalized for API responses (category and participant user objects included) to simplify client consumption.
