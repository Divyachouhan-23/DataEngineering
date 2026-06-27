# Conceptual & Logical Modeling — Solutions

---

## Problem 1: Hospital Entities

| Entity | Key Attributes |
|--------|----------------|
| Patient | patient_id, name, dob, insurance_id |
| Doctor | doctor_id, name, specialty, department_id |
| Department | department_id, name, floor |
| Appointment | appointment_id, patient_id, doctor_id, datetime, status |
| Bill | bill_id, appointment_id, total, status |
| BillLineItem | line_item_id, bill_id, description, amount |

---

## Problem 2: Cardinality

| Pair | Cardinality | Justification |
|------|-------------|---------------|
| User — UserProfile | **1:1** | One profile per user |
| Author — Book | **1:N** | One author, many books (simplified; co-authors = N:M) |
| Student — Course | **N:M** | Students take many courses; courses have many students |
| Order — Product | **N:M** | Via OrderItem junction |
| Employee — Department | **N:1** | Many employees, one department |

---

## Problem 3: Uber ER Diagram (Text)

```
Rider ||--o{ Ride : requests
Driver ||--o{ Ride : completes
Driver ||--|{ Vehicle : owns
Rider ||--o{ PaymentMethod : has
Ride }o--|| PaymentMethod : "paid with"

Ride: ride_id PK, rider_id FK, driver_id FK, vehicle_id FK,
      pickup_lat, pickup_lng, dropoff_lat, dropoff_lng,
      fare, status, requested_at, completed_at
```

---

## Problem 4: Grain

| Table | Grain |
|-------|-------|
| `click_events` | One row per click event |
| `daily_revenue_summary` | One row per day (or per day per region if dimensional) |
| `inventory_snapshot` | One row per product per snapshot date |
| `customer_dim` | One row per customer (current state, or SCD2 for history) |

---

## Problem 5: Bad Ride Model — Fix

**Problems:**
1. Rider/driver data repeated every ride — update anomaly
2. Vehicle data duplicated per ride
3. Can't represent multiple rides per rider cleanly
4. Mixed transactional (ride) and dimensional (rider name) data
5. No support for rider email changes over time

**Redesign:**

```
riders(rider_id PK, name, email, ...)
drivers(driver_id PK, name, phone, ...)
vehicles(vehicle_id PK, driver_id FK, make, model, ...)
rides(ride_id PK, rider_id FK, driver_id FK, vehicle_id FK,
      pickup_lat, pickup_lng, dropoff_lat, dropoff_lng, fare, status, ...)
```

---

## Problem 6: Netflix Model

```
users(user_id PK, ...)
titles(title_id PK, name, type, ...)
genres(genre_id PK, name)
title_genres(title_id FK, genre_id FK)        -- N:M junction
ratings(user_id FK, title_id FK, rating, rated_at, PK(user_id, title_id))
watch_events(event_id PK, user_id FK, title_id FK, started_at, duration_sec)
```

Watch events allow multiple rows per user-title pair (rewatches).

---

## Problem 7: Email Campaign Analytics

**Entities:** Campaign, Customer, EmailSend, EmailOpen, EmailClick, Order, CustomerSegment

**Main analytics fact grain:** One row per `(campaign_id, customer_id, send_id)` or aggregated at `(campaign_id, segment, date)` depending on reporting need.

**Metrics (derived):** open_rate, click_rate, conversion_rate — computed from fact counts.

```
campaign_performance(campaign_id, segment, date,
    sends, opens, clicks, conversions)
-- grain: one row per campaign per segment per day
```

---

## Problem 8: Attribute Classification

| Attribute | Type |
|-----------|------|
| full_address | **Composite** — split into street, city, zip |
| order_total | **Derived** — compute from line items |
| phone_numbers | **Multi-valued** — separate Phone table |
| product_price | **Simple** |
| age from birth_date | **Derived** — compute, don't store (or store for perf with refresh) |

---

## Why Grain Documentation Matters

Grain defines:
- What one row means (prevents double-counting in SUM)
- How tables join (must match or be intentionally rolled up)
- Whether metrics are additive

Wrong grain → revenue counted twice → executive dashboards wrong → your pager goes off.

At FAANG, "What's the grain?" is the first question in every modeling review.
