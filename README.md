# Data Engineering Learning Path

A sequential roadmap to master Data Engineering — structured for the depth and scale expected at FAANG and top-tier tech companies.

> **How to use this path:** Work through each phase in order. Phases build on prior ones. Within a phase, topics are listed top-to-bottom. Do not skip foundations — FAANG interviews and on-the-job work assume strong SQL, distributed systems intuition, and system design skills.

---

## Phase 1: Foundations (Weeks 1–4)

> **Start here:** Full curriculum with theory, exercises, solutions, and assessments → **[phase-01-foundations/](./phase-01-foundations/)**

### 1.1 Programming & Computer Science Basics
- [ ] **Python** — core syntax, OOP, error handling, virtual environments, packaging (`pip`, `poetry`)
- [ ] **Data structures & algorithms** — arrays, hash maps, trees, graphs, sorting, BFS/DFS, Big-O complexity
- [ ] **Git & version control** — branching, PRs, rebasing, code review workflow
- [ ] **Linux & CLI** — shell scripting (`bash`), file permissions, `grep`/`awk`/`sed`, process management
- [ ] **Networking basics** — TCP/IP, HTTP/HTTPS, DNS, load balancers (needed for distributed systems later)

### 1.2 SQL Mastery (Non-Negotiable)
- [ ] **Relational model** — tables, keys, constraints, indexes, normalization (1NF–3NF)
- [ ] **SQL fundamentals** — `SELECT`, `JOIN` (inner/left/full/cross), `GROUP BY`, `HAVING`, subqueries, CTEs
- [ ] **Advanced SQL** — window functions (`ROW_NUMBER`, `RANK`, `LAG`/`LEAD`), pivot/unpivot, recursive CTEs
- [ ] **Query optimization** — execution plans, index usage, query tuning, partition pruning
- [ ] **Practice** — LeetCode SQL, HackerRank SQL, real-world analytical queries (funnels, cohorts, retention)

### 1.3 Data Modeling Fundamentals
- [ ] **Conceptual & logical modeling** — entities, relationships, ER diagrams
- [ ] **Dimensional modeling (Kimball)** — fact tables, dimension tables, star schema, snowflake schema
- [ ] **Slowly Changing Dimensions (SCD)** — Type 1, 2, and 3
- [ ] **Data vault modeling** — hubs, links, satellites (used at scale in enterprise/FAANG-adjacent orgs)
- [ ] **OLTP vs OLAP** — when to use each, trade-offs

---

## Phase 2: Core Data Engineering Concepts (Weeks 5–8)

### 2.1 ETL / ELT Fundamentals
- [ ] **Batch vs streaming** — latency, throughput, use-case trade-offs
- [ ] **Extract** — APIs, databases, files, web scraping, CDC (Change Data Capture)
- [ ] **Transform** — cleansing, deduplication, enrichment, aggregation, schema evolution
- [ ] **Load** — full load, incremental load, upsert/merge patterns, idempotency
- [ ] **Data quality** — null checks, uniqueness, referential integrity, anomaly detection, Great Expectations / dbt tests

### 2.2 Databases Deep Dive
- [ ] **PostgreSQL / MySQL** — administration, replication, partitioning, indexing strategies
- [ ] **NoSQL overview** — document (MongoDB), key-value (Redis/DynamoDB), column-family (Cassandra/HBase), graph (Neo4j)
- [ ] **When to pick which store** — CAP theorem, consistency models, read/write patterns
- [ ] **Connection pooling & ORMs** — SQLAlchemy, connection limits at scale

### 2.3 File Formats & Storage
- [ ] **Columnar vs row-based formats** — Parquet, ORC, Avro, CSV, JSON
- [ ] **Compression & serialization** — Snappy, Gzip, ZSTD; schema evolution with Avro/Protobuf
- [ ] **Object storage** — S3, GCS, Azure Blob; lifecycle policies, versioning, pre-signed URLs
- [ ] **Partitioning & bucketing** — hive-style partitioning, partition skew, small-file problem

---

## Phase 3: Distributed Systems & Big Data (Weeks 9–14)

### 3.1 Distributed Systems Fundamentals
- [ ] **Core concepts** — fault tolerance, replication, sharding, consistency, availability
- [ ] **CAP & PACELC theorems** — practical implications for data systems
- [ ] **Consensus & coordination** — leader election, ZooKeeper/etcd basics
- [ ] **MapReduce paradigm** — map, shuffle, reduce; limitations that led to Spark

### 3.2 Apache Spark (Critical for FAANG)
- [ ] **Spark architecture** — Driver, Executors, Cluster Manager (YARN/K8s/Standalone)
- [ ] **RDDs, DataFrames, Datasets** — transformations vs actions, lazy evaluation
- [ ] **Spark SQL** — Catalyst optimizer, reading/writing Parquet/Delta/Iceberg
- [ ] **Performance tuning** — partitioning, caching, broadcast joins, shuffle optimization, data skew handling
- [ ] **Structured Streaming** — micro-batch vs continuous processing, watermarks, late data
- [ ] **PySpark in production** — logging, error handling, unit testing Spark jobs

### 3.3 Hadoop Ecosystem (Still Interview-Relevant)
- [ ] **HDFS** — NameNode, DataNode, block size, replication, rack awareness
- [ ] **YARN** — resource management, application lifecycle
- [ ] **Hive** — HiveQL, metastore, partitioning, bucketing
- [ ] **Presto / Trino** — federated querying across data sources

### 3.4 Stream Processing
- [ ] **Apache Kafka** — topics, partitions, consumer groups, offsets, exactly-once semantics
- [ ] **Kafka Connect & Schema Registry** — Avro schemas, compatibility modes
- [ ] **Apache Flink** — event time vs processing time, stateful stream processing
- [ ] **Spark Structured Streaming** — (reinforce from 3.2)
- [ ] **Kappa vs Lambda architecture** — when to use each

---

## Phase 4: Cloud Platforms (Weeks 15–20)

> FAANG and top companies run at cloud scale. Pick **one primary cloud** first (AWS is most common in interviews), then learn cross-cloud concepts.

### 4.1 AWS (Primary Recommendation)
- [ ] **S3** — storage classes, event notifications, data lake patterns
- [ ] **IAM** — roles, policies, least-privilege for data pipelines
- [ ] **Glue** — crawlers, catalog, ETL jobs, Spark on Glue
- [ ] **EMR** — managed Spark/Hadoop clusters, spot instances, cost optimization
- [ ] **Redshift** — columnar warehouse, distribution keys, sort keys, Spectrum
- [ ] **Kinesis** — Data Streams, Firehose, analytics
- [ ] **Lambda** — serverless ETL triggers, event-driven pipelines
- [ ] **Athena** — serverless SQL on S3
- [ ] **MSK** — managed Kafka

### 4.2 GCP
- [ ] **BigQuery** — serverless warehouse, partitioning, clustering, slot management
- [ ] **Cloud Storage (GCS)** — data lake on GCP
- [ ] **Dataflow** — Apache Beam, batch + streaming unified model
- [ ] **Pub/Sub** — messaging, push/pull subscriptions
- [ ] **Dataproc** — managed Spark/Hadoop
- [ ] **Cloud Composer** — managed Airflow

### 4.3 Azure
- [ ] **Azure Data Lake Storage (ADLS)**
- [ ] **Synapse Analytics** — unified analytics, dedicated vs serverless SQL pools
- [ ] **Azure Data Factory (ADF)** — orchestration, copy activities, pipelines
- [ ] **Event Hubs** — Kafka-compatible streaming
- [ ] **Databricks on Azure**

---

## Phase 5: Modern Data Stack & Orchestration (Weeks 21–26)

### 5.1 Data Warehouses & Lakehouses
- [ ] **Snowflake** — micro-partitions, virtual warehouses, stages, Time Travel, cloning
- [ ] **Databricks / Delta Lake** — ACID transactions on data lakes, MERGE, OPTIMIZE, Z-ORDER
- [ ] **Apache Iceberg / Apache Hudi** — open table formats, time travel, schema evolution
- [ ] **Data lake vs data warehouse vs lakehouse** — architecture decision framework
- [ ] **Medallion architecture** — Bronze → Silver → Gold layers

### 5.2 Pipeline Orchestration
- [ ] **Apache Airflow** — DAGs, operators, sensors, XComs, backfilling, SLA monitoring
- [ ] **dbt (data build tool)** — models, tests, documentation, incremental models, snapshots
- [ ] **Dagster / Prefect** — modern orchestration alternatives, asset-based pipelines
- [ ] **CI/CD for data** — GitHub Actions, testing pipelines, environment promotion (dev → staging → prod)

### 5.3 Ingestion Patterns
- [ ] **Batch ingestion** — scheduled pulls, bulk loads, file-based ingestion
- [ ] **CDC (Change Data Capture)** — Debezium, DMS, log-based replication
- [ ] **API ingestion** — rate limiting, pagination, incremental sync
- [ ] **Event-driven ingestion** — Kafka → S3/GCS → warehouse (ELT pattern)

---

## Phase 6: Data Architecture & System Design (Weeks 27–32)

> This phase separates mid-level engineers from senior/FAANG-level hires.

### 6.1 Scalable Data Architecture Patterns
- [ ] **Lambda architecture** — batch + speed layers
- [ ] **Kappa architecture** — stream-only processing
- [ ] **Data mesh** — domain-oriented ownership, data as a product, self-serve platform
- [ ] **Event sourcing & CQRS** — append-only logs, read/write separation
- [ ] **Multi-tenant data platforms** — isolation, quota management, cost allocation

### 6.2 System Design for Data Engineers
- [ ] **Design a real-time analytics pipeline** — Kafka → Flink/Spark → OLAP store → dashboard
- [ ] **Design a batch ETL at petabyte scale** — partitioning, parallelism, failure recovery
- [ ] **Design a data lakehouse** — ingestion, catalog, governance, query layer
- [ ] **Design CDC pipeline** — source DB → Debezium → Kafka → warehouse with exactly-once
- [ ] **Capacity planning** — throughput estimation, storage growth, cost modeling
- [ ] **Backfill strategies** — reprocessing historical data without breaking production

### 6.3 Reliability & Operations
- [ ] **SLAs, SLOs, SLIs** — for data freshness, completeness, and availability
- [ ] **Monitoring & alerting** — Datadog, Prometheus/Grafana, pipeline health dashboards
- [ ] **Incident response** — on-call for data pipelines, runbooks, postmortems
- [ ] **Disaster recovery** — backups, cross-region replication, RPO/RTO
- [ ] **Data reconciliation** — source vs target row counts, checksum validation

---

## Phase 7: Data Governance, Security & Compliance (Weeks 33–36)

### 7.1 Data Governance
- [ ] **Data catalog** — Apache Atlas, AWS Glue Catalog, DataHub, Amundsen
- [ ] **Data lineage** — OpenLineage, tracking upstream/downstream dependencies
- [ ] **Metadata management** — business glossary, data dictionary, tagging
- [ ] **Access control** — RBAC, column-level security, row-level security, data masking

### 7.2 Security & Privacy
- [ ] **Encryption** — at rest (KMS) and in transit (TLS)
- [ ] **PII handling** — identification, tokenization, anonymization, pseudonymization
- [ ] **Compliance frameworks** — GDPR, CCPA, HIPAA (awareness level)
- [ ] **Audit logging** — who accessed what, when

### 7.3 Cost Optimization
- [ ] **Storage tiering** — hot/warm/cold/archive
- [ ] **Compute optimization** — spot/preemptible instances, auto-scaling, right-sizing clusters
- [ ] **Query cost management** — BigQuery slots, Redshift WLM, Snowflake warehouse sizing
- [ ] **FinOps for data teams** — tagging, chargeback, budget alerts

---

## Phase 8: Advanced & FAANG-Specific Topics (Weeks 37–44)

### 8.1 Performance at Scale
- [ ] **Data skew** — salting, adaptive query execution, custom partitioners
- [ ] **Small file problem** — compaction, file sizing strategies
- [ ] **Zero-copy reads** — column pruning, predicate pushdown
- [ ] **Caching layers** — Redis/Memcached for hot data, materialized views

### 8.2 ML & Data Platform Integration
- [ ] **Feature stores** — Feast, Tecton; online vs offline features
- [ ] **ML pipeline basics** — training data pipelines, batch inference, model serving data flows
- [ ] **Experiment tracking data** — logging metrics, A/B test data pipelines

### 8.3 Infrastructure as Code & Platform Engineering
- [ ] **Terraform / CloudFormation** — provisioning data infrastructure
- [ ] **Docker & Kubernetes** — containerizing Spark jobs, K8s operators for data workloads
- [ ] **Internal data platforms** — self-serve tooling, SDK design for data producers/consumers

### 8.4 Emerging Trends
- [ ] **Real-time OLAP** — Apache Druid, Pinot, ClickHouse
- [ ] **Data contracts** — schema enforcement between producers and consumers
- [ ] **AI-assisted data engineering** — LLM for SQL generation, pipeline debugging (awareness)

---

## Phase 9: Interview Preparation (Ongoing from Phase 3+)

### 9.1 Technical Interviews
- [ ] **SQL coding** — complex joins, window functions, optimization (45-min timed practice)
- [ ] **Python coding** — data manipulation, parsing, API integration
- [ ] **System design** — design Twitter feed pipeline, design metrics aggregation, design data warehouse
- [ ] **Conceptual questions** — CAP theorem, exactly-once vs at-least-once, batch vs stream trade-offs
- [ ] **Debugging scenarios** — "pipeline is slow" / "data is missing" / "duplicate records"

### 9.2 Behavioral & Leadership (Senior+ Roles)
- [ ] **STAR format stories** — cross-team projects, incident handling, cost savings, mentoring
- [ ] **Trade-off communication** — explaining technical decisions to non-technical stakeholders
- [ ] **Ownership & impact** — metrics-driven outcomes (latency reduced, cost saved, data quality improved)

### 9.3 Recommended Practice Resources
- [ ] **Books:** *Designing Data-Intensive Applications* (Kleppmann), *Fundamentals of Data Engineering* (Reis & Housley), *The Data Warehouse Toolkit* (Kimball)
- [ ] **Courses:** DataTalks.Club DE Zoomcamp, Coursera/Google Cloud DE Certificate
- [ ] **Practice:** LeetCode (SQL + Python), StrataScratch, InterviewQuery
- [ ] **Projects:** Build 2–3 end-to-end portfolio projects (see below)

---

## Phase 10: Portfolio Projects (Build Alongside Phases 5–9)

Complete these projects to demonstrate FAANG-level competency:

| # | Project | Skills Demonstrated |
|---|---------|---------------------|
| 1 | **End-to-end batch pipeline** — ingest API/CSV → S3/GCS → Spark transform → warehouse → dashboard | ETL, cloud storage, Spark, orchestration |
| 2 | **Real-time streaming pipeline** — Kafka → Spark/Flink → OLAP → live dashboard | Streaming, Kafka, low-latency processing |
| 3 | **Data lakehouse with dbt** — raw → staging → marts in Snowflake/BigQuery with tests & docs | dbt, dimensional modeling, data quality |
| 4 | **CDC replication pipeline** — PostgreSQL → Debezium → Kafka → warehouse (SCD Type 2) | CDC, incremental loading, SCD |
| 5 | **System design doc** — write a 5-page design doc for a petabyte-scale analytics platform | Architecture, trade-off analysis, scalability |

---

## Suggested Timeline Summary

| Phase | Focus | Duration |
|-------|-------|----------|
| 1 | Foundations (Python, SQL, modeling) | 4 weeks |
| 2 | Core DE concepts (ETL, databases, storage) | 4 weeks |
| 3 | Distributed systems & Spark/Kafka | 6 weeks |
| 4 | Cloud platforms (AWS primary) | 6 weeks |
| 5 | Modern data stack & orchestration | 6 weeks |
| 6 | Architecture & system design | 6 weeks |
| 7 | Governance, security, cost | 4 weeks |
| 8 | Advanced FAANG topics | 8 weeks |
| 9 | Interview prep | Ongoing |
| 10 | Portfolio projects | Parallel with Phases 5–9 |

**Total estimated time:** ~10–12 months of focused study (15–20 hrs/week)

---

## FAANG Interview Focus Areas (Priority Order)

1. **SQL** — complex queries under time pressure
2. **System design** — scalable data pipeline architecture
3. **Spark / distributed processing** — internals, tuning, failure modes
4. **Data modeling** — dimensional modeling, SCD, schema design
5. **Streaming** — Kafka, exactly-once, event-time processing
6. **Cloud services** — AWS/GCP managed data services
7. **Behavioral** — impact stories with measurable outcomes

---

*Track your progress by checking off topics as you complete them. Revisit earlier phases if gaps appear during interviews or project work.*
