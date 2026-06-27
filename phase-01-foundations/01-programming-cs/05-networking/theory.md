# Networking Basics — Theory

Data engineering is moving data between systems over networks. When your Kafka consumer lags or your S3 upload times out, networking fundamentals help you diagnose the problem.

---

## 1. Why Networking for Data Engineers

| Scenario | Network Concept |
|----------|-----------------|
| API ingestion fails | HTTP status codes, timeouts, retries |
| Kafka broker unreachable | TCP, ports, DNS |
| S3 upload slow | Bandwidth, latency, multipart upload |
| Database connection pool exhausted | TCP connections, keep-alive |
| Load balancer in front of DB | Reverse proxy, health checks |

You don't need to configure routers — you need to **debug connectivity and understand protocols**.

---

## 2. OSI Model (Practical Subset)

| Layer | What DEs Care About |
|-------|---------------------|
| **Application (7)** | HTTP, HTTPS, JDBC, Kafka protocol |
| **Transport (4)** | TCP (reliable), UDP (fast, lossy) |
| **Network (3)** | IP addresses, routing |
| **Physical (1)** | Cables, WiFi — rarely your problem |

Focus on **Application + Transport**.

---

## 3. TCP/IP Essentials

### IP Addresses

- **IPv4:** `192.168.1.100` — identifies a machine on a network
- **Port:** `5432` (PostgreSQL), `9092` (Kafka), `443` (HTTPS)
- **Socket:** IP + port = endpoint, e.g. `10.0.1.5:9092`

### TCP vs UDP

| | TCP | UDP |
|---|-----|-----|
| Reliability | Guaranteed delivery, ordering | No guarantee |
| Speed | Slower (handshake, acks) | Faster |
| Use cases | DB connections, HTTP, Kafka | Streaming video, DNS queries |

**Data pipelines use TCP** — you can't lose rows.

### Three-Way Handshake

```
Client → SYN → Server
Client ← SYN-ACK ← Server
Client → ACK → Server
Connection established
```

Slow handshakes + many connections = connection pool exhaustion.

---

## 4. DNS (Domain Name System)

Translates `my-bucket.s3.amazonaws.com` → IP address.

```bash
nslookup google.com
dig api.example.com
```

**DE impact:** DNS failure = "can't connect to database" even when DB is healthy. Check DNS before blaming the app.

---

## 5. HTTP/HTTPS

### Request-Response Model

```
GET /api/v1/orders?since=2024-01-01 HTTP/1.1
Host: api.example.com
Authorization: Bearer token123
```

```
HTTP/1.1 200 OK
Content-Type: application/json

{"orders": [...]}
```

### Status Codes (Memorize These)

| Code | Meaning | DE Action |
|------|---------|-----------|
| 200 | OK | Process response |
| 401 | Unauthorized | Check credentials |
| 403 | Forbidden | Check permissions |
| 404 | Not Found | Check URL/endpoint |
| 429 | Too Many Requests | Back off, respect rate limits |
| 500 | Server Error | Retry with backoff |
| 503 | Service Unavailable | Retry, check upstream |

### HTTPS

HTTP + TLS encryption. All production API calls use HTTPS. Certificates validate server identity.

---

## 6. Load Balancers

Distribute traffic across multiple servers.

```
Clients → Load Balancer → [Server 1, Server 2, Server 3]
```

**Types:**
- **Layer 4 (TCP):** Routes by IP/port — fast, no content inspection
- **Layer 7 (HTTP):** Routes by URL path, headers — smarter

**DE impact:** Your JDBC connection string might point to a load balancer, not a single DB host. Connection pooling must account for this.

---

## 7. Firewalls & Security Groups (Cloud)

Rules controlling inbound/outbound traffic:

```
Allow: TCP 5432 from 10.0.0.0/8 (internal VPC only)
Deny:  everything else
```

**Common DE debugging:** "Connection timed out" often means firewall/security group blocking port — not wrong password.

---

## 8. Latency vs Bandwidth

| Term | Meaning | Analogy |
|------|---------|---------|
| **Latency** | Time for one packet to travel | Highway on-ramp delay |
| **Bandwidth** | Data volume per second | Number of highway lanes |

Transferring 1 TB:
- High bandwidth, high latency → still slow to *start*, but fast once flowing
- Small API payloads → latency dominates (why batch requests matter)

---

## 9. Debugging Connectivity

```bash
ping hostname.com              # ICMP reachability (may be blocked)
curl -I https://api.example.com   # HTTP headers
telnet db-host 5432            # test TCP port open
nc -zv kafka-broker 9092       # netcat port check
traceroute google.com          # path through network
```

---

## Key Takeaways

1. Data pipelines talk over TCP — reliability matters.
2. HTTP status codes tell you *how* to retry API ingestion.
3. DNS, firewalls, and security groups cause "mysterious" connection failures.
4. Load balancers sit in front of most production databases and services.

**Next:** [exercises.md](./exercises.md)
