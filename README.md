<p align="center">
  <img src="banner.jpeg" alt="Online Shopping System, Database Design and SQL Server Implementation" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQL%20Server-CC2927?style=flat-square" alt="SQL Server">
  <img src="https://img.shields.io/badge/T--SQL-1E4E8C?style=flat-square" alt="T-SQL">
  <img src="https://img.shields.io/badge/Database%20Design-0F766E?style=flat-square" alt="Database Design">
  <img src="https://img.shields.io/badge/License-All%20rights%20reserved-4B5563?style=flat-square" alt="License: All rights reserved">
</p>

<p align="center">
  A relational database for an online store: 11 tables, 13 foreign keys and 4 views, written in T-SQL for SQL Server.
</p>

<p align="center">
  <a href="https://mariealyuossif-collab.github.io/onlineshopping-db/"><b>Live demo</b></a>
  &nbsp;·&nbsp;
  <a href="OnlineShoppingDB_Final.sql">SQL script</a>
  &nbsp;·&nbsp;
  <a href="OnlineShopping_ERD_Chen.jpeg">ERD</a>
</p>

---

## 🛒 What it is

This is the database behind an online shopping system, built as a Databases course project. It follows a customer from signing up to leaving a review: an account, a delivery address, a cart, an order, a payment, a shipment, and finally a rating on the product.

Everything sits in one T-SQL script. It creates the database, the tables and their constraints, loads sample rows, creates four views, and then runs the queries that demonstrate them. The sample data is invented: 20 customers, a 20-item catalogue, and a few months of orders and payments.

The live demo page is a static walk through the design, listing every table with its columns, keys and sample rows, so the schema can be reviewed without opening SQL Server. The same page is `index.html` in this repo, served with GitHub Pages.

## 🔗 The ERD

<p align="center">
  <img src="OnlineShopping_ERD_Chen.jpeg" alt="Entity relationship diagram in Chen notation: entities as rectangles, relationships as diamonds, attributes as ellipses" width="100%">
</p>

Rectangles are entities, diamonds are the relationships between them, and ellipses are attributes; the 1, M and N labels on the lines are the cardinalities.

## 🏗️ The relational schema

This is the same design after mapping it to tables. The nine entities become nine tables, and the two many-to-many relationships, `cart_contains` and `order_contains`, become tables of their own, `CartItems` and `OrderItems`. The nine one-to-many relationships become foreign keys, and the two junction tables add two each, which is where the 13 foreign keys come from. The editable source of the diagram is in the repo as a `.drawio` file.

The result can be browsed table by table on the [live demo](https://mariealyuossif-collab.github.io/onlineshopping-db/).

## 🗂️ The tables

Eleven tables and 228 sample rows.

| # | Table | What it holds | Rows |
|:-:|-------|---------------|-----:|
| 1 | **Customers** | Customer accounts: name, unique email, password, phone, sign-up date. | 20 |
| 2 | **Categories** | Product groupings, each with a unique name and a short description. | 20 |
| 3 | **Products** | Catalogue items: name, description, price, stock, availability flag and an optional category. | 20 |
| 4 | **Addresses** | Delivery addresses. One customer can keep more than one. | 21 |
| 5 | **ShoppingCarts** | One cart per shopping session, with a status of Active, CheckedOut or Abandoned. | 20 |
| 6 | **CartItems** | The products inside a cart, with quantity and the price at the time. | 22 |
| 7 | **Orders** | Placed orders: date, total amount, status, and the address the order ships to. | 20 |
| 8 | **OrderItems** | The line items of an order, with quantity and unit price. | 27 |
| 9 | **Payments** | One payment per order: method, amount, date and status. | 20 |
| 10 | **Shipments** | Shipping record for an order: tracking number, shipping and delivery dates, status. | 17 |
| 11 | **Reviews** | One review per customer per product, rated 1 to 5, with an optional comment. | 21 |
| | | **Total** | **228** |

Thirteen foreign keys hold the model together. `Customers` is the root of the order side, with `Addresses`, `ShoppingCarts`, `Orders` and `Reviews` pointing at it; `Orders` in turn owns `OrderItems`, `Payments` and `Shipments`; and `Products` is referenced by `CartItems`, `OrderItems` and `Reviews`, with `Categories` above it.

## 🧠 Design decisions

**Surrogate keys, with the real-world keys still enforced.** Every table has a primary key, and most are a small integer identity column, so foreign keys stay short and stable. The values that must be unique in reality are protected separately with `UNIQUE` constraints: one email per customer, one name per category, one shipment per order, one tracking number, and one review per customer per product.

**Composite keys where the pair is the identity.** `CartItems` is keyed on `(CartID, ProductID)` and `OrderItems` on `(OrderID, ProductID)`. The same product cannot be added twice to one cart or listed twice in one order.

**Prices are stored on the line, not looked up later.** `CartItems.UnitPrice` and `OrderItems.UnitPrice` record what the customer actually paid. Changing a product price next month leaves past orders untouched.

**Delete behaviour is chosen per relationship.** Removing a cart takes its cart items with it, and removing an order takes its line items. Removing a customer clears their addresses, carts and reviews, but stops when orders still reference them, which keeps order history intact. Removing a category only sets `Products.CategoryID` to `NULL`, so the catalogue survives a reorganisation.

**Domain rules live in the database.** `CHECK` constraints keep prices, stock and payment amounts non-negative, quantity above zero and ratings between 1 and 5, and they restrict the status columns to a fixed set of values (`Pending`, `Paid`, `Shipped`, `Delivered`, `Cancelled` for orders, and the matching lists for carts, payments and shipments). A bad row cannot get in through any application.

**Types sized for the data.** `DECIMAL(10,2)` for money, `NVARCHAR` for text that may hold Arabic or other non-Latin characters, `VARCHAR` for phone numbers, postal codes and tracking numbers.

**The script is repeatable.** It drops the database if it already exists and rebuilds it from scratch, so a failed run never leaves half a schema behind.

## 👁️ The four views

| View | Columns | What it is for |
|------|---------|----------------|
| `vw_CustomerInfo` | `CustomerID`, `FirstName`, `LastName`, `Email`, `Phone` | Customer contact details without the password column, the safe view for everyday lookups. |
| `vw_AvailableProducts` | `ProductID`, `ProductName`, `Price`, `StockQuantity` | Only the products marked `IsAvailable = 1`, ready for a storefront listing. |
| `vw_CategorySummary` | `CategoryName`, `NumberOfProducts`, `TotalStock` | Product count and total stock per category, built with a join and `GROUP BY`. |
| `vw_ProductPrices` | `ProductID`, `ProductName`, `Price` | A plain price list other queries can build on. |

## ⚙️ What the script does

1. Creates the `OnlineShoppingDB` database, dropping any existing copy first.
2. Creates the eleven tables, with primary keys, unique constraints, check constraints and foreign keys.
3. Loads 228 sample rows. `SET IDENTITY_INSERT` is used so the IDs stay predictable and the relationships between the sample rows line up.
4. Creates the four views.
5. Runs 66 `SELECT` statements that walk through the language features from the course:
   - projection, aliases and computed columns such as `Price * 0.9`
   - `WHERE` with `BETWEEN`, `IN`, `LIKE`, `IS NULL`, and `AND` / `OR` / `NOT`
   - sorting with `ORDER BY`, including multiple columns
   - set operators: `UNION`, `EXCEPT`, `INTERSECT`
   - inner joins between `Products`, `Categories`, `Customers` and `Orders`
   - the aggregate functions `COUNT`, `SUM`, `AVG`, `MIN`, `MAX`
   - `GROUP BY`, with and without `HAVING`
   - subqueries: scalar, `IN`, `ANY`, `ALL`, correlated, and `EXISTS` / `NOT EXISTS`
   - the views, a derived table, and a row count check across all eleven tables

## ▶️ How to run it

1. Open SQL Server Management Studio and connect to your instance.
2. Open `OnlineShoppingDB_Final.sql`.
3. Execute the whole script (F5). The database is created on that instance.
4. Refresh the object explorer: `Databases` → `OnlineShoppingDB` → `Tables` (11) and `Views` (4).
5. Run any of the `SELECT` statements at the end of the script to see the results.

One thing to know before you press F5: the script starts by dropping a database called `OnlineShoppingDB` if one already exists on that instance. Run it on a development instance, not on a server where that name is in use.

---

<p align="center">
  <sub>Databases course project, 2026. Sample data only, no real customer records.</sub>
</p>

<p align="center">
  <sub>All rights reserved. The code is published for review as coursework.</sub>
</p>

<p align="center">
  <sub>Built by <a href="https://github.com/mariealyuossif-collab">@mariealyuossif-collab</a></sub>
</p>
