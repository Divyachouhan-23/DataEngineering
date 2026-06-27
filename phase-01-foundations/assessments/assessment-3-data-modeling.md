# Assessment 3: Data Modeling

**Coverage:** ER modeling, Kimball, SCD, Data Vault, OLTP vs OLAP  
**Time limit:** 90 minutes  
**Pass score:** 80% (32/40 points)

> This assessment is mostly design and written answers. Draw diagrams on paper or use dbdiagram.io.

---

## Part A: Conceptual Modeling (8 points)

### A1 (4 pts)
Design an ER model for a **food delivery app** (DoorDash-style):

- Customers order from restaurants
- Orders contain menu items
- Delivery drivers deliver orders
- Restaurants have menus with items

List entities, relationships, cardinalities. State grain of the main order fact.

### A2 (4 pts)
What is **grain**? Why is declaring `"one row per order"` wrong if line items exist?

---

## Part B: Dimensional Modeling (12 points)

### B1 (4 pts)
Classify as fact measure, dimension attribute, or degenerate dimension:
1. `store_region`
2. `transaction_id`
3. `units_returned`
4. `return_rate_pct`

### B2 (4 pts)
Draw a star schema (text description acceptable) for **subscription analytics**:
- Metrics: MRR, new subs, churns
- Dimensions: customer, plan, date

State fact table grain.

### B3 (4 pts)
Explain **conformed dimensions**. Why must `dim_date` be shared across `fct_sales` and `fct_returns`?

---

## Part C: SCD (8 points)

### C1 (4 pts)
Customer moves from Boston to Seattle. Compare SCD Type 1 vs Type 2 impact on a report: "2023 orders by customer city."

### C2 (4 pts)
Write the ETL steps for SCD Type 2 when a dimension attribute changes. (Pseudocode or numbered steps)

---

## Part D: Data Vault & OLTP/OLAP (12 points)

### D1 (4 pts)
Match to Hub, Link, or Satellite:
1. `order_id` business key
2. Customer-to-Order relationship
3. Customer email and address
4. Order shipment status history

### D2 (4 pts)
Why do enterprises query Kimball marts instead of Raw Data Vault directly?

### D3 (4 pts)
A PM asks you to run a 10-table join aggregating 2 years of clicks on the production MySQL database. Explain why this is wrong and propose the correct architecture.

---

## Scoring

| Section | Points |
|---------|--------|
| A: Conceptual | 8 |
| B: Dimensional | 12 |
| C: SCD | 8 |
| D: Vault & OLTP/OLAP | 12 |
| **Total** | **40** |

**Pass:** 32+ points

→ [Solutions](./solutions/assessment-3-solutions.md)
