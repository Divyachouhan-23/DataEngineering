# Networking — Exercises

Some exercises use your local machine and public endpoints. No special setup required.

---

## Problem 1: DNS Lookup

1. Run `nslookup github.com` (or `dig github.com`)
2. Record the IP address returned
3. **Question:** Why do we use domain names instead of IP addresses in config files when possible?

---

## Problem 2: HTTP with curl

Run these and record status code + what you'd do in a pipeline:

```bash
curl -s -o /dev/null -w "%{http_code}" https://httpbin.org/status/200
curl -s -o /dev/null -w "%{http_code}" https://httpbin.org/status/429
curl -s -o /dev/null -w "%{http_code}" https://httpbin.org/status/500
```

Fetch JSON from `https://httpbin.org/get?page=1&limit=100` and inspect the structure.

---

## Problem 3: Design an API Ingestion Retry Policy

An orders API returns:
- 200 → success
- 429 → rate limited (Retry-After: 60 seconds)
- 500 → server error
- 401 → bad API key

Write pseudocode (or Python) for `fetch_orders(page)` with appropriate handling for each status.

---

## Problem 4: Connection String Anatomy

Parse this JDBC URL:

```
jdbc:postgresql://db-prod-lb.internal:5432/analytics?ssl=true&connectTimeout=10
```

Identify:
1. Protocol
2. Host (is this likely a load balancer?)
3. Port
4. Database name
5. Parameters

---

## Problem 5: Firewall Scenario

Your Spark job on EMR can't connect to RDS PostgreSQL. List 5 things to check, in order of likelihood.

---

## Problem 6: Latency vs Bandwidth

You need to transfer 100 GB from on-prem to S3.

- Option A: 1 Gbps dedicated line, 50ms latency
- Option B: 100 Mbps line, 5ms latency

Which is faster for bulk transfer? Show the math.

---

## Problem 7: TCP Connection Pool

A Python service opens a new TCP connection to PostgreSQL for every query. It runs 1000 queries/second. What problems arise? How do connection pools help?

---

## Problem 8: HTTPS vs HTTP

Why must production pipelines use HTTPS for API calls? What risks does HTTP introduce?

---

## Written Scenario

Your Kafka consumer shows `Connection to node -1 could not be established`. Write a debugging checklist (at least 6 steps) before checking solutions.

---

## Reflection

Which networking concepts will matter most when you work with AWS S3, Kafka, and REST APIs in later phases?
