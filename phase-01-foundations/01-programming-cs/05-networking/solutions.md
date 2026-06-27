# Networking — Solutions

---

## Problem 1: DNS

```bash
dig github.com +short
# e.g. 140.82.121.4
```

**Why domain names:**
- IPs change (load balancers, failover) — DNS updates transparently
- Readable config: `kafka-broker.prod.internal` vs `10.0.47.123`
- TLS certificates are issued to domain names

---

## Problem 2: HTTP Status Codes

| URL | Code | Pipeline Action |
|-----|------|-----------------|
| /status/200 | 200 | Process body |
| /status/429 | 429 | Sleep 60s (Retry-After), retry |
| /status/500 | 500 | Exponential backoff, retry up to N times, alert if exhausted |

```bash
curl -s "https://httpbin.org/get?page=1&limit=100" | python3 -m json.tool
```

Response includes `"args": {"page": "1", "limit": "100"}` — confirms query params received.

---

## Problem 3: API Retry Policy

```python
import time
import requests


def fetch_orders(page: int, api_key: str) -> dict:
    headers = {"Authorization": f"Bearer {api_key}"}
    max_retries = 5

    for attempt in range(max_retries):
        response = requests.get(
            f"https://api.example.com/orders?page={page}",
            headers=headers,
            timeout=30,
        )

        if response.status_code == 200:
            return response.json()

        if response.status_code == 401:
            raise PermissionError("Invalid API key — fix credentials, do not retry")

        if response.status_code == 429:
            wait = int(response.headers.get("Retry-After", 60))
            time.sleep(wait)
            continue

        if response.status_code >= 500:
            time.sleep(2**attempt)
            continue

        response.raise_for_status()

    raise RuntimeError(f"Failed to fetch page {page} after {max_retries} retries")
```

**Key:** Never retry 401 (won't fix itself). Respect 429 Retry-After. Backoff on 5xx.

---

## Problem 4: JDBC URL Anatomy

```
jdbc:postgresql://db-prod-lb.internal:5432/analytics?ssl=true&connectTimeout=10
```

| Component | Value |
|-----------|-------|
| Protocol | JDBC (Java DB connectivity) over PostgreSQL driver |
| Host | `db-prod-lb.internal` — `-lb` suggests load balancer |
| Port | 5432 (PostgreSQL default) |
| Database | `analytics` |
| Params | SSL required, 10s connect timeout |

---

## Problem 5: EMR → RDS Connection Failure Checklist

1. **Security groups** — Does RDS SG allow inbound 5432 from EMR SG?
2. **Subnet/VPC** — Same VPC? If not, VPC peering configured?
3. **RDS endpoint** — Correct hostname in connection string?
4. **Credentials** — Username/password/SSL cert correct?
5. **RDS status** — Instance running? Not in maintenance?
6. **DNS resolution** — Can EMR node resolve RDS endpoint? (`nslookup`)
7. **Network ACLs** — Subnet-level rules blocking traffic?
8. **Connection limit** — RDS max_connections reached?

---

## Problem 6: Latency vs Bandwidth Math

Transfer time ≈ data size / bandwidth (latency negligible for large transfers).

**Option A:** 1 Gbps = 125 MB/s → 100 GB / 125 MB/s ≈ **800 seconds (~13 min)**

**Option B:** 100 Mbps = 12.5 MB/s → 100 GB / 12.5 MB/s ≈ **8000 seconds (~2.2 hours)**

**Option A wins** — bandwidth dominates bulk transfer. Latency matters for small request/response cycles (API calls), not 100 GB uploads.

---

## Problem 7: Connection Pool

**Problems without pooling:**
- TCP handshake overhead on every query (3-way handshake × 1000/sec)
- DB exhausts max connections
- Slow query performance

**Connection pool:**
- Maintains N open TCP connections (e.g. 20)
- Queries borrow/return connections
- Amortizes handshake cost
- Caps total DB connections

Tools: SQLAlchemy pool, HikariCP (Java), psycopg2 pool.

---

## Problem 8: HTTPS

HTTPS encrypts data in transit (TLS). HTTP risks:
- **Eavesdropping** — API keys, PII visible on network
- **Tampering** — Man-in-the-middle modifies payloads
- **Compliance failure** — GDPR/PCI require encryption in transit

Production rule: HTTPS everywhere external; internal VPC may use TLS too.

---

## Kafka Connection Debugging Checklist

1. Verify broker hostname resolves: `nslookup kafka-broker:9092`
2. Test TCP port open: `nc -zv kafka-broker 9092`
3. Check security group allows 9092 from consumer host
4. Verify `bootstrap.servers` config value is correct
5. Check if SSL/SASL auth required — credentials configured?
6. Confirm Kafka cluster is healthy (broker logs, ZooKeeper/KRaft)
7. Check for DNS/firewall changes after infra update
8. Verify client and broker version compatibility

`node -1` in Kafka often means bootstrap broker unreachable — usually network/DNS, not Kafka logic.

---

## Mentor Note

In Phase 4 (Cloud), you'll configure security groups and VPC endpoints. The debugging mindset you build here — "is it DNS, firewall, credentials, or the service itself?" — saves hours of blind troubleshooting.
