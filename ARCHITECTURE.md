# Sentiment Analysis Pipeline - Architecture Documentation

## Executive Summary

This document describes the end-to-end sentiment analysis pipeline architecture on AWS, designed to support both healthcare and financial services sectors with sector-specific compliance and performance requirements.

---

## Architecture Principles

### 1. **Security by Design**
- All data encrypted at rest (KMS) and in transit (TLS)
- VPC isolation with no internet gateway on data plane
- Private VPC endpoints for AWS service access
- Least-privilege IAM policies
- Separate KMS keys per service for blast radius reduction

### 2. **Compliance-Driven**
- **Healthcare**: HIPAA-aligned (7-year retention, de-identification, audit trails, Macie PHI detection)
- **Finance**: SOC2/PCI-aligned (WAF, rate limiting, model drift monitoring, explainability)

### 3. **Scalability**
- Serverless where possible (Lambda, API Gateway, Glue, Comprehend)
- Auto-scaling enabled (DynamoDB on-demand, SageMaker auto-scaling)
- Event-driven architecture (S3 events, Kinesis, Step Functions)

### 4. **Observability**
- Centralized logging (CloudWatch Logs with KMS encryption)
- Distributed tracing (X-Ray integration)
- Proactive monitoring (CloudWatch Alarms → SNS)
- Audit trail (CloudTrail for all data access)

### 5. **Cost Optimization**
- S3 lifecycle policies (auto-tier to IA/Glacier)
- DynamoDB on-demand billing (no idle costs)
- Glue job bookmarks (incremental processing)
- S3 bucket keys (99% reduction in KMS API costs)

---

## Data Flow Architecture

### Healthcare (Batch-Oriented)

```
┌─────────────────┐
│  Clinical Notes │
│  Patient Forms  │  ────┐
│  Survey Data    │      │
└─────────────────┘      │
                         ▼
                    ┌─────────┐
                    │ S3 Raw  │
                    │ Bucket  │
                    └────┬────┘
                         │ S3 Event Notification
                         ▼
                    ┌──────────────┐
                    │ Step Function│  (Orchestration)
                    └──────┬───────┘
                           │
                 ┌─────────┼─────────┐
                 ▼         ▼         ▼
           ┌─────────┐ ┌─────────┐ ┌──────────────┐
           │ Glue Job│ │ Glue Job│ │ Comprehend   │
           │ (Clean) │ │(De-ID)  │ │ Medical API  │
           └────┬────┘ └────┬────┘ └──────┬───────┘
                │           │              │
                └───────────┼──────────────┘
                            ▼
                    ┌──────────────┐
                    │ S3 Curated   │
                    │ + DynamoDB   │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ API Gateway  │
                    │ + Lambda     │
                    └──────┬───────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ CloudFront   │
                    │ Dashboard    │
                    └──────────────┘
```

### Finance (Real-Time + Batch)

```
┌─────────────────┐     ┌─────────────────┐
│  Market News    │     │  Earnings       │
│  Social Media   │     │  Reports        │
│  Analyst Reports│     │  10-K/10-Q      │
└────────┬────────┘     └────────┬────────┘
         │                       │
         │ REST API              │ S3 Upload
         ▼                       ▼
    ┌─────────┐             ┌─────────┐
    │ API GW  │             │ S3 Raw  │
    │ + WAF   │             │ Bucket  │
    └────┬────┘             └────┬────┘
         │                       │
         ▼                       │
    ┌─────────┐                 │
    │ Kinesis │                 │
    │ Stream  │                 │
    └────┬────┘                 │
         │                      │
         ▼                      │
    ┌─────────┐                │
    │ Lambda  │                │
    │ (Stream)│                │
    └────┬────┘                │
         │                     │
         └──────────┬──────────┘
                    ▼
            ┌───────────────┐
            │ Step Function │
            └───────┬───────┘
                    │
         ┌──────────┼──────────┐
         ▼          ▼          ▼
    ┌─────────┐ ┌─────────┐ ┌──────────────┐
    │ Glue Job│ │ Lambda  │ │ SageMaker    │
    │ (ETL)   │ │ (Prep)  │ │ Endpoint     │
    │         │ │         │ │ (FinBERT)    │
    └────┬────┘ └────┬────┘ └──────┬───────┘
         │           │              │
         └───────────┼──────────────┘
                     ▼
            ┌────────────────┐
            │ DynamoDB +     │
            │ OpenSearch     │
            └────────┬───────┘
                     │
         ┌───────────┼───────────┐
         ▼                       ▼
    ┌─────────┐           ┌──────────────┐
    │ API GW  │           │ QuickSight   │
    │ + Lambda│           │ Dashboard    │
    └─────────┘           └──────────────┘
```

---

## Network Architecture

### VPC Layout

```
┌───────────────────────────────────────────────────────────┐
│  VPC: 10.0.0.0/16                                         │
│                                                            │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  Private Subnets (10.0.0.0/20, 10.0.16.0/20)       │  │
│  │                                                     │  │
│  │  ┌───────────┐  ┌───────────┐  ┌───────────┐      │  │
│  │  │ API Lambda│  │ Ingestion │  │    API    │      │  │
│  │  │           │  │  Lambda   │  │  Gateway  │      │  │
│  │  └───────────┘  └───────────┘  └───────────┘      │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                            │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  Isolated Subnets (10.0.64.0/20, 10.0.80.0/20)     │  │
│  │                                                     │  │
│  │  ┌───────────┐  ┌───────────┐  ┌───────────┐      │  │
│  │  │ Glue Jobs │  │ SageMaker │  │ Comprehend│      │  │
│  │  │    ETL    │  │ Endpoint  │  │   (VPC)   │      │  │
│  │  └───────────┘  └───────────┘  └───────────┘      │  │
│  └─────────────────────────────────────────────────────┘  │
│                                                            │
│  ┌─────────────────────────────────────────────────────┐  │
│  │  VPC Endpoints (Interface + Gateway)                │  │
│  │                                                     │  │
│  │  • S3 (Gateway)          • Secrets Manager         │  │
│  │  • DynamoDB (Gateway)    • CloudWatch Logs         │  │
│  │  • SageMaker Runtime     • Comprehend Medical      │  │
│  │  • ECR (API + DKR)       • STS                     │  │
│  └─────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────┘

Note: NO Internet Gateway or NAT Gateway (air-gapped data plane)
```

### Security Group Rules (Least Privilege)

**Glue Security Group:**
```
Ingress: Self-referencing on all TCP (for Glue ENI communication)
Egress:  0.0.0.0/0 (to VPC endpoints only, enforced by route table)
```

**SageMaker Security Group:**
```
Ingress: 443 from VPC CIDR (10.0.0.0/16)
Egress:  0.0.0.0/0 (to VPC endpoints)
```

**Lambda Security Groups:**
```
Ingress: None
Egress:  0.0.0.0/0 (to VPC endpoints, S3, DynamoDB)
```

---

## Storage Architecture

### S3 Data Lake (3-Tier)

**Raw Bucket (`*-raw-*`):**
- Purpose: Landing zone for unprocessed text data
- Lifecycle: 90d → Standard-IA → 180d → Glacier → Expire (730d healthcare, 365d finance)
- Versioning: Enabled (audit trail)
- Encryption: KMS (aws:kms with dedicated key)
- Access: Write-only for ingestion, read for processing

**Processed Bucket (`*-processed-*`):**
- Purpose: Cleaned, tokenized, de-identified text
- Lifecycle: 60d → Standard-IA → Expire (2555d healthcare, 365d finance)
- Versioning: Enabled
- Encryption: KMS
- Access: Read/write for Glue, read for ML inference

**Curated Bucket (`*-curated-*`):**
- Purpose: Sentiment results in analytics-ready format (Parquet, partitioned by date)
- Lifecycle: No expiration (long-term analytics)
- Versioning: Enabled
- Encryption: KMS
- Partitioning: `year=YYYY/month=MM/day=DD/`
- Access: Read-only for API, write for ML inference

### DynamoDB Schema

**Table: `sentiment_results`**

```
Primary Key:
  - Partition Key: text_id (String) - Unique identifier
  - Sort Key: timestamp (Number) - Unix timestamp

Attributes:
  - sentiment (String) - POSITIVE, NEGATIVE, NEUTRAL, MIXED
  - confidence_positive (Number) - 0.0 to 1.0
  - confidence_negative (Number) - 0.0 to 1.0
  - confidence_neutral (Number) - 0.0 to 1.0
  - confidence_mixed (Number) - 0.0 to 1.0 (optional)
  - entities (List) - Extracted entities
  - source (String) - Data source identifier
  - sector (String) - "healthcare" or "finance"
  - metadata (Map) - Additional context

Global Secondary Index (GSI):
  - source-timestamp-index
    - Partition Key: source
    - Sort Key: timestamp
    - Projection: ALL

Settings:
  - Billing: On-demand
  - Encryption: KMS
  - Point-in-time recovery: Enabled
  - DeletionProtection: Enabled (prod)
```

---

## Processing Architecture

### Glue ETL Jobs

**Job 1: Text Preprocessing (`preprocess-text`)**

```python
# Input: S3 Raw Bucket (JSON/CSV/TXT)
# Output: S3 Processed Bucket (Parquet)

# Steps:
1. Load raw text from S3
2. Normalize (lowercase, strip whitespace)
3. Remove HTML/special characters
4. Tokenize
5. Remove stopwords (optional, configurable)
6. Write to Parquet with schema
```

**Job 2: De-identification (Healthcare only, `deidentify-phi`)**

```python
# Input: S3 Processed Bucket
# Output: S3 Processed Bucket (overwrite with de-identified)

# Steps:
1. Call Comprehend Medical DetectPHI API
2. Redact/mask detected entities:
   - NAME → [NAME]
   - DATE → [DATE]
   - AGE → [AGE]
   - ID → [ID]
   - LOCATION → [LOCATION]
3. Write de-identified text back to Processed bucket
```

**Job 3: Sentiment Inference Batch (`batch-sentiment`)**

```python
# Input: S3 Processed Bucket
# Output: S3 Curated Bucket + DynamoDB

# Steps:
1. Load processed text
2. Call ML inference:
   - Healthcare: Comprehend Medical DetectSentiment API
   - Finance: SageMaker InvokeEndpoint (FinBERT)
3. Parse sentiment scores
4. Write results to:
   a. S3 Curated (Parquet, partitioned by date)
   b. DynamoDB (for low-latency lookup)
```

### Step Functions State Machine

**Workflow: `sentiment-pipeline-orchestrator`**

```json
{
  "StartAt": "PreprocessText",
  "States": {
    "PreprocessText": {
      "Type": "Task",
      "Resource": "arn:aws:states:::glue:startJobRun.sync",
      "Parameters": {
        "JobName": "preprocess-text"
      },
      "Next": "SectorChoice"
    },
    "SectorChoice": {
      "Type": "Choice",
      "Choices": [
        {
          "Variable": "$.sector",
          "StringEquals": "healthcare",
          "Next": "DeidentifyPHI"
        }
      ],
      "Default": "InvokeSentiment"
    },
    "DeidentifyPHI": {
      "Type": "Task",
      "Resource": "arn:aws:states:::glue:startJobRun.sync",
      "Parameters": {
        "JobName": "deidentify-phi"
      },
      "Next": "InvokeSentiment"
    },
    "InvokeSentiment": {
      "Type": "Task",
      "Resource": "arn:aws:states:::glue:startJobRun.sync",
      "Parameters": {
        "JobName": "batch-sentiment"
      },
      "End": true
    }
  }
}
```

---

## ML Inference Architecture

### Healthcare: Amazon Comprehend Medical

**Why Managed Service?**
- No infrastructure to manage
- Pre-trained on medical text
- Built-in PHI detection
- HIPAA-eligible service
- Auto-scales with API request rate

**API Calls:**
1. `DetectPHI` - Identify protected health information
2. `DetectEntities` - Extract medical concepts (medications, conditions, procedures)
3. `DetectSentiment` - Analyze sentiment (not medical-specific, but HIPAA-eligible)

**Limitations:**
- General-purpose sentiment model (not healthcare-optimized)
- For clinical note sentiment, consider fine-tuning custom model

### Finance: SageMaker Custom Endpoint (FinBERT)

**Why Custom Model?**
- Financial domain-specific (trained on financial texts)
- Better accuracy on earnings reports, market news, analyst sentiment
- Control over model versioning
- Explainability via SageMaker Clarify

**Model: FinBERT**
- Base: BERT (transformer architecture)
- Fine-tuned on: Financial PhraseBank, analyst reports, 10-K/10-Q filings
- Output: 3-class sentiment (positive, negative, neutral)
- Container: Custom Docker image (Hugging Face transformers)

**Deployment:**
```
ECR Repository → SageMaker Model → Endpoint Config → Endpoint
```

**Endpoint Configuration:**
- Instance: ml.m5.xlarge (baseline), scale up for higher throughput
- Auto-scaling: Target p99 latency < 500ms
- Model Monitor: Track data drift, model quality drift
- Explainability: SageMaker Clarify for feature importance

**Inference Request:**
```json
POST /invocations
{
  "text": "The company exceeded earnings expectations by 15%."
}
```

**Inference Response:**
```json
{
  "sentiment": "POSITIVE",
  "scores": {
    "positive": 0.92,
    "negative": 0.03,
    "neutral": 0.05
  },
  "latency_ms": 45
}
```

---

## API Architecture

### Ingestion API (Finance)

**Endpoint:** `POST /ingest`

**Authentication:** WAF + API key (optional)

**Request:**
```json
{
  "text": "Stock markets rallied on strong economic data.",
  "source": "market-news",
  "timestamp": "2025-01-15T10:30:00Z",
  "metadata": {
    "ticker": "AAPL",
    "author": "Bloomberg"
  }
}
```

**Response:**
```json
{
  "text_id": "abc123",
  "status": "ACCEPTED",
  "message": "Text queued for processing"
}
```

**Flow:**
```
API Gateway → Lambda → Kinesis Stream → Lambda (Stream Processor) → S3 Raw
```

### Results API (Both Sectors)

**Endpoint:** `GET /results?text_id={id}`

**Authentication:**
- Healthcare: API key required
- Finance: IP allowlist (optional)

**Response:**
```json
{
  "text_id": "abc123",
  "sentiment": "POSITIVE",
  "confidence": {
    "positive": 0.92,
    "negative": 0.03,
    "neutral": 0.05
  },
  "entities": ["earnings", "revenue", "growth"],
  "timestamp": "2025-01-15T10:35:22Z",
  "source": "market-news"
}
```

**Flow:**
```
API Gateway → Lambda → DynamoDB Query → Response
```

---

## Observability Architecture

### Logging Strategy

**Application Logs:**
- Lambda: CloudWatch Logs (auto)
- Glue: CloudWatch Logs (custom log group per job)
- Step Functions: CloudWatch Logs (execution history)
- SageMaker: CloudWatch Logs (endpoint invocations)

**Audit Logs:**
- CloudTrail: Data events for S3 (all data access)
- CloudTrail: Management events (API calls)
- VPC Flow Logs: Network traffic analysis

**Log Retention:**
- Healthcare: 2555 days (7 years)
- Finance: 365 days (1 year)
- Encryption: KMS (dedicated key)

### Monitoring & Alerting

**Key Metrics:**

| Metric | Threshold | Action |
|--------|-----------|--------|
| API Error Rate | > 5% | Page on-call |
| SageMaker p99 Latency | > 500ms | Auto-scale endpoint |
| Glue Job Failure | Any | Retry 3x, then alert |
| Step Functions Failure | Any | Alert + investigate |
| DynamoDB Throttles | > 10/min | Increase capacity |
| Model Drift Score | > 0.1 | Trigger retraining |
| Macie PHI Detection | Any | Block data, alert security |

**Alarms → SNS Topic → Email/Slack/PagerDuty**

### Dashboards

**CloudWatch Dashboard:**
- Ingestion rate (requests/sec)
- Processing throughput (texts/hour)
- Inference latency (p50, p99)
- Error rates by component
- Cost by service

**QuickSight Dashboard (Finance):**
- Sentiment trends over time
- Sentiment by source/ticker
- Top positive/negative entities
- Volume vs. sentiment correlation

---

## Security Architecture

### Encryption

**At Rest:**
- S3: SSE-KMS (dedicated key per sector)
- DynamoDB: KMS encryption
- SageMaker: Encrypted volumes (KMS)
- Lambda: Environment variables (KMS)
- CloudWatch Logs: KMS encryption

**In Transit:**
- API Gateway: TLS 1.2+
- VPC Endpoints: TLS 1.2+
- SageMaker: HTTPS only
- S3: HTTPS only (enforced by bucket policy)

### IAM Policies (Least Privilege)

**Glue Role:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:PutObject"],
      "Resource": [
        "arn:aws:s3:::*-raw-*/*",
        "arn:aws:s3:::*-processed-*/*"
      ]
    },
    {
      "Effect": "Allow",
      "Action": ["comprehendmedical:*"],
      "Resource": "*"
    }
  ]
}
```

**Lambda (API) Role:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["dynamodb:GetItem", "dynamodb:Query"],
      "Resource": "arn:aws:dynamodb:*:*:table/sentiment-*"
    }
  ]
}
```

### Network Isolation

**Ingress:**
- API Gateway: Public (protected by WAF)
- Dashboard: CloudFront (IP allowlist)
- All other resources: VPC-only (no public IPs)

**Egress:**
- Data plane: VPC endpoints only (no internet access)
- Control plane: Managed by AWS (CloudWatch, SageMaker APIs)

---

## Disaster Recovery

### RTO/RPO Targets

| Component | RTO | RPO | Strategy |
|-----------|-----|-----|----------|
| S3 Data Lake | 1 hour | 0 (versioned) | Versioning + replication |
| DynamoDB | 4 hours | 5 minutes | PITR + backups |
| SageMaker Endpoint | 30 minutes | 0 (stateless) | Redeploy from model registry |
| Lambda Functions | 15 minutes | 0 (infra-as-code) | Terraform redeploy |
| Glue Jobs | 30 minutes | 0 (code in S3/Git) | Terraform redeploy |

### Backup Strategy

**Automated:**
- S3: Versioning (recover deleted objects)
- DynamoDB: Point-in-time recovery (last 35 days)
- Terraform state: S3 versioned backend

**Manual:**
- Weekly DynamoDB export to S3
- Monthly Terraform state snapshot

---

## Cost Breakdown (Production)

### Healthcare (Batch, ~10M texts/month)

| Service | Cost |
|---------|------|
| S3 Storage (10TB) | $230 |
| S3 Requests | $20 |
| Glue (100 DPU-hours) | $440 |
| Comprehend Medical (10M texts) | $1,000 |
| DynamoDB (10GB) | $25 |
| Lambda | $50 |
| Step Functions | $25 |
| VPC Endpoints | $50 |
| CloudWatch | $30 |
| **Total** | **~$1,870/month** |

### Finance (Real-time, ~5M texts/month)

| Service | Cost |
|---------|------|
| S3 Storage (5TB) | $115 |
| Kinesis (2 shards) | $72 |
| Lambda (10M invocations) | $20 |
| SageMaker Endpoint (ml.m5.xlarge) | $350 |
| DynamoDB (20GB) | $50 |
| OpenSearch (3-node m5.large) | $450 |
| API Gateway (5M requests) | $18 |
| CloudWatch | $40 |
| VPC Endpoints | $50 |
| **Total** | **~$1,165/month** |

---

## Appendix

### Terraform Module Dependency Graph

```
security (KMS, IAM)
    ↓
network (VPC, Subnets, Endpoints)
    ↓
data-lake (S3, Glue Catalog) ← security
    ↓
ingestion (API Gateway, Kinesis, Lambda) ← network, security, data-lake
    ↓
processing (Glue Jobs, Step Functions) ← network, security, data-lake
    ↓
ml-inference (SageMaker/Comprehend) ← network, security, data-lake
    ↓
storage (DynamoDB, OpenSearch) ← network, security
    ↓
api (API Gateway, Lambda) ← network, security, storage
    ↓
observability (CloudWatch, CloudTrail) ← security, data-lake
    ↓
frontend (CloudFront, S3) ← api, security
```

### References

- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [HIPAA on AWS](https://aws.amazon.com/compliance/hipaa-compliance/)
- [Financial Services on AWS](https://aws.amazon.com/financial-services/)
- [Amazon Comprehend Medical Documentation](https://docs.aws.amazon.com/comprehend-medical/)
- [SageMaker Best Practices](https://docs.aws.amazon.com/sagemaker/latest/dg/best-practices.html)
- [FinBERT Model](https://huggingface.co/ProsusAI/finbert)
