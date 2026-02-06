# Sentiment Analysis Pipeline on AWS

End-to-end sentiment analysis infrastructure for healthcare and financial sectors, built with Terraform on AWS.

## Architecture Overview

### Data Flow

```
Data Sources → Ingestion → Raw Storage → Processing → ML Inference → Results Storage → API/Dashboard
```

**Detailed Flow:**

1. **Ingestion Layer**
   - Healthcare: Batch uploads via S3/SFTP (clinical notes, patient feedback)
   - Finance: Hybrid - API Gateway + Kinesis for real-time market sentiment, S3 for reports

2. **Raw Storage** (S3 Data Lake - Raw Bucket)
   - Encrypted at rest with KMS
   - Versioning enabled for audit trail
   - Lifecycle policies (90d → IA, 180d → Glacier)

3. **Processing Layer** (AWS Glue + Step Functions)
   - Text preprocessing (cleaning, tokenization, normalization)
   - Healthcare: De-identification via Comprehend Medical entity detection
   - Finance: High-throughput stream processing with Kinesis + Lambda
   - Orchestrated via Step Functions state machines

4. **ML Inference**
   - **Healthcare**: Amazon Comprehend Medical (managed service)
     - Medical entity extraction + sentiment analysis
     - No infrastructure to manage
   - **Finance**: Custom SageMaker endpoint with FinBERT model
     - Financial-domain sentiment classification
     - SageMaker Model Monitor for drift detection
     - Explainability via SageMaker Clarify

5. **Results Storage**
   - DynamoDB: Low-latency sentiment scores lookup
   - OpenSearch (finance only): Search/analytics on sentiment trends
   - S3 Curated Bucket: Partitioned analytics-ready data

6. **API + Visualization**
   - API Gateway + Lambda: Query sentiment results
   - CloudFront + S3: Interactive dashboard

### Architectural Differences by Sector

| Component | Healthcare | Finance |
|-----------|-----------|---------|
| **Ingestion** | Batch-oriented (S3, SFTP) | Hybrid (API + Kinesis streaming) |
| **Storage Retention** | 7 years (HIPAA) | 2 years |
| **Processing** | De-identification required | High-throughput, low-latency |
| **ML Inference** | Comprehend Medical (managed) | SageMaker custom endpoint |
| **Model Monitoring** | Basic logging | Drift detection + explainability |
| **Access Control** | MFA, IP restrictions, API keys | WAF, rate limiting |
| **Audit** | CloudTrail + Macie (PHI detection) | CloudTrail + Config |
| **Networking** | VPC private subnets only | VPC with egress for APIs |

---

## AWS Resources Deployed

### Foundation Layer

**Network (VPC)**
- `aws_vpc` - Private VPC (10.0.0.0/16)
- `aws_subnet` - Private + isolated subnets across 2 AZs
- `aws_vpc_endpoint` - S3, DynamoDB, SageMaker, Comprehend, Secrets Manager, CloudWatch, STS, ECR
- `aws_security_group` - Least-privilege security groups per service
- `aws_flow_log` - VPC flow logs to CloudWatch

**Security (IAM + KMS)**
- `aws_kms_key` × 5 - Separate keys for S3, DynamoDB, SageMaker, Lambda, CloudWatch
- `aws_iam_role` × 7 - Service roles (Glue, Lambda, SageMaker, Step Functions, CloudTrail, etc.)
- `aws_iam_policy` - Least-privilege policies per role

### Data Lake Layer

**Storage (S3)**
- `aws_s3_bucket` × 3 - Raw, Processed, Curated buckets
- `aws_s3_bucket_server_side_encryption_configuration` - KMS encryption
- `aws_s3_bucket_versioning` - Enabled for audit trail
- `aws_s3_bucket_lifecycle_configuration` - Auto-tiering and expiration
- `aws_s3_bucket_public_access_block` - Block all public access

**Catalog (Glue)**
- `aws_glue_catalog_database` - Metadata repository
- `aws_glue_catalog_table` × 3 - Raw, Processed, Sentiment Results schemas

### Ingestion Layer

**Batch Ingestion (Healthcare)**
- `aws_lambda_function` - S3 event-triggered processor
- `aws_s3_bucket_notification` - Trigger on new uploads

**API Ingestion (Finance)**
- `aws_apigatewayv2_api` - HTTP API for data submission
- `aws_lambda_function` - API handler
- `aws_wafv2_web_acl` - WAF protection (finance only)

**Streaming Ingestion (Finance)**
- `aws_kinesis_stream` - Real-time data ingestion
- `aws_lambda_event_source_mapping` - Stream processor

### Processing Layer

**ETL (Glue)**
- `aws_glue_job` - PySpark/Python jobs for text preprocessing
- `aws_glue_connection` - VPC connection for private access

**Orchestration (Step Functions)**
- `aws_sfn_state_machine` - Coordinates Glue → Inference → Storage workflow
- `aws_cloudwatch_event_rule` - Scheduled triggers

**Buffering**
- `aws_sqs_queue` - Dead-letter queues for failed processing

### ML Inference Layer

**Healthcare (Managed)**
- IAM permissions for Comprehend Medical API calls
- VPC endpoint for private API access

**Finance (Custom Model)**
- `aws_ecr_repository` - Container registry for FinBERT model
- `aws_sagemaker_model` - Model artifact reference
- `aws_sagemaker_endpoint_config` - Instance type, scaling config
- `aws_sagemaker_endpoint` - Real-time inference endpoint
- `aws_sagemaker_data_quality_job_definition` - Drift monitoring

### Results Storage Layer

**DynamoDB**
- `aws_dynamodb_table` - Sentiment scores table
- Point-in-time recovery enabled
- KMS encryption
- Auto-scaling (on-demand capacity)

**OpenSearch (Finance)**
- `aws_opensearch_domain` - Search/analytics cluster
- VPC deployment for security
- Encryption at rest and in transit

### API Layer

**Query API**
- `aws_apigatewayv2_api` - HTTP API for results access
- `aws_lambda_function` - Query handler (DynamoDB/OpenSearch)
- `aws_api_gateway_api_key` - API key authentication (healthcare)
- `aws_wafv2_web_acl` - WAF protection (finance)

### Observability Layer

**Logging**
- `aws_cloudwatch_log_group` - Application logs (per service)
- `aws_cloudtrail` - Audit trail (data access, API calls)
- `aws_config` - Configuration compliance monitoring

**Monitoring**
- `aws_cloudwatch_metric_alarm` - Latency, error rates, drift alerts
- `aws_sns_topic` - Alarm notifications

**Security Monitoring**
- `aws_macie2_classification_job` - PHI detection (healthcare only)

### Frontend Layer

**Dashboard**
- `aws_s3_bucket` - Static website hosting
- `aws_cloudfront_distribution` - CDN with HTTPS
- Origin Access Control (OAC) for secure S3 access

---

## Module Structure

```
terraform/
├── main.tf                 # Root module orchestration
├── variables.tf            # Input variables (sector, environment, region)
├── outputs.tf              # Outputs (endpoints, bucket names, KMS keys)
├── terraform.tfvars        # Example values
├── modules/
│   ├── network/           # VPC, subnets, VPC endpoints, security groups
│   ├── security/          # IAM roles, KMS keys, Secrets Manager
│   ├── data-lake/         # S3 buckets, Glue catalog
│   ├── ingestion/         # API Gateway, Kinesis, Lambda ingestors
│   ├── processing/        # Glue jobs, Step Functions
│   ├── ml-inference/      # SageMaker endpoints OR Comprehend permissions
│   ├── storage/           # DynamoDB, OpenSearch
│   ├── api/               # Results API (API Gateway + Lambda)
│   ├── observability/     # CloudWatch, CloudTrail, Config, Macie
│   └── frontend/          # CloudFront + S3 dashboard
```

---

## Key Variables

Variables control sector-specific behavior and compliance requirements.

### Required Variables

```hcl
sector              # "healthcare" or "finance"
environment         # "dev", "staging", or "prod"
alarm_email         # Email for CloudWatch alarms
```

### Sector-Driven Defaults

| Variable | Healthcare | Finance |
|----------|-----------|---------|
| `raw_retention_days` | 2555 (7 years) | 730 (2 years) |
| `processed_retention_days` | 2555 | 365 |
| `cloudtrail_retention_days` | 2555 | 365 |
| `log_retention_days` | 2555 | 365 |
| `enable_streaming` | false | true |
| `enable_waf` | false | true |
| `use_comprehend_medical` | true | false |
| `deploy_custom_endpoint` | false | true |
| `enable_model_monitoring` | false | true |
| `enable_macie` | true | false |
| `require_api_key` | true | false |

### Optional Variables

```hcl
aws_region                 # Default: us-east-1
vpc_cidr                   # Default: 10.0.0.0/16
availability_zones         # Default: [us-east-1a, us-east-1b]
sagemaker_instance_type    # Default: ml.m5.xlarge (finance)
enable_opensearch          # Default: false (finance optional)
kms_admin_arns            # IAM ARNs with KMS admin access
dashboard_allowed_ips      # IP restrictions for dashboard
```

---

## Usage

### Prerequisites

1. AWS CLI configured with credentials
2. Terraform >= 1.13
3. AWS account with sufficient permissions

### Deployment

**1. Clone and configure:**

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

**2. Healthcare deployment:**

```bash
terraform init
terraform plan -var="sector=healthcare" -var="environment=prod"
terraform apply -var="sector=healthcare" -var="environment=prod"
```

**3. Finance deployment:**

```bash
terraform init
terraform plan -var="sector=finance" -var="environment=prod"
terraform apply -var="sector=finance" -var="environment=prod"
```

### Example terraform.tfvars

**Healthcare:**

```hcl
project_name  = "sentiment-analysis"
environment   = "prod"
sector        = "healthcare"
aws_region    = "us-east-1"
alarm_email   = "healthcare-ops@example.com"

# Security
kms_admin_arns = [
  "arn:aws:iam::123456789012:user/admin"
]
dashboard_allowed_ips = [
  "10.0.0.0/8"  # Internal network only
]
```

**Finance:**

```hcl
project_name  = "sentiment-analysis"
environment   = "prod"
sector        = "finance"
aws_region    = "us-east-1"
alarm_email   = "fintech-ops@example.com"

# ML configuration
sagemaker_instance_type = "ml.m5.2xlarge"
enable_opensearch       = true  # Enable for analytics

# Security
dashboard_allowed_ips = [
  "203.0.113.0/24"  # Office IP range
]
```

---

## Outputs

After deployment, Terraform outputs key resource identifiers:

```hcl
vpc_id                    # VPC ID
raw_bucket_name           # S3 raw data bucket
processed_bucket_name     # S3 processed data bucket
curated_bucket_name       # S3 curated data bucket
ingestion_api_endpoint    # Data ingestion API URL
kinesis_stream_name       # Kinesis stream (finance only)
step_function_arn         # Orchestration state machine ARN
sagemaker_endpoint_name   # ML endpoint name (finance only)
sentiment_table_name      # DynamoDB results table
results_api_endpoint      # Query API URL
dashboard_url             # CloudFront dashboard URL
kms_key_ids              # Map of KMS key IDs
```

---

## Compliance & Security Features

### Healthcare (HIPAA-Aligned)

- Encryption at rest (KMS) and in transit (TLS)
- 7-year data retention with immutable archives
- VPC isolation (no internet gateway on data plane)
- Private VPC endpoints for all AWS services
- De-identification via Comprehend Medical
- CloudTrail + Macie for audit and PHI detection
- MFA and IP-based access controls
- API key authentication on results API

### Finance (SOC2/PCI)

- Same encryption standards as healthcare
- WAF protection on public-facing APIs
- Rate limiting and DDoS protection
- Model drift monitoring (SageMaker Model Monitor)
- Low-latency inference (<500ms p99)
- Explainability via SageMaker Clarify
- Real-time streaming ingestion (Kinesis)
- CloudTrail + Config for audit

---

## Cost Optimization

### Estimated Monthly Costs (Prod, Moderate Usage)

**Healthcare (Batch-oriented):**
- VPC + Endpoints: $50
- S3 Storage (10TB): $230
- Glue Jobs (100 DPU-hours): $440
- Comprehend Medical (1M texts): $1,000
- DynamoDB (10GB, on-demand): $25
- Lambda + Step Functions: $50
- CloudWatch + CloudTrail: $30
- **Total: ~$1,825/month**

**Finance (Real-time):**
- VPC + Endpoints: $50
- S3 Storage (5TB): $115
- Kinesis Stream (2 shards): $72
- Lambda (10M invocations): $20
- SageMaker Endpoint (ml.m5.xlarge): $350
- DynamoDB (20GB, on-demand): $50
- OpenSearch (3-node, m5.large): $450
- CloudWatch + CloudTrail: $40
- **Total: ~$1,147/month**

### Cost Optimization Tips

1. **Use S3 Intelligent-Tiering** for unpredictable access patterns
2. **Right-size SageMaker instances** - start with ml.m5.large, scale up if needed
3. **Enable S3 bucket keys** (reduces KMS API costs by 99%)
4. **Use Glue job bookmarks** (avoid reprocessing data)
5. **Set CloudWatch log retention** (don't keep logs forever)
6. **Use reserved capacity for DynamoDB** if traffic is predictable

---

## Operational Runbooks

### Data Ingestion (Healthcare)

**Upload clinical notes via S3:**

```bash
aws s3 cp patient-feedback.json s3://sentiment-analysis-prod-raw-123456789012/ \
  --sse aws:kms \
  --sse-kms-key-id alias/sentiment-analysis-prod-s3
```

### Data Ingestion (Finance)

**Submit via API:**

```bash
curl -X POST https://abc123.execute-api.us-east-1.amazonaws.com/ingest \
  -H "Content-Type: application/json" \
  -d '{
    "text": "The company exceeded Q4 earnings expectations.",
    "source": "earnings-report",
    "timestamp": "2025-01-15T10:30:00Z"
  }'
```

**Stream via Kinesis:**

```bash
aws kinesis put-record \
  --stream-name sentiment-analysis-prod-stream \
  --partition-key "market-news" \
  --data "$(echo '{"text":"Stock price surged 10%."}' | base64)"
```

### Query Sentiment Results

**Via API:**

```bash
# Healthcare (requires API key)
curl https://def456.execute-api.us-east-1.amazonaws.com/results?text_id=12345 \
  -H "x-api-key: YOUR_API_KEY"

# Finance
curl https://def456.execute-api.us-east-1.amazonaws.com/results?text_id=12345
```

**Response:**

```json
{
  "text_id": "12345",
  "sentiment": "POSITIVE",
  "confidence": {
    "positive": 0.92,
    "negative": 0.03,
    "neutral": 0.05
  },
  "entities": ["earnings", "revenue", "growth"],
  "timestamp": "2025-01-15T10:35:22Z"
}
```

---

## Monitoring & Alerting

### Key Metrics

**Ingestion:**
- API request count (finance)
- API error rate
- Kinesis iterator age (finance)

**Processing:**
- Glue job duration
- Glue job failures
- Step Functions execution failures

**Inference:**
- SageMaker endpoint latency (p50, p99)
- SageMaker endpoint errors
- Model drift score (finance)

**Storage:**
- DynamoDB consumed capacity
- DynamoDB throttled requests

### CloudWatch Alarms

Alarms are automatically created for:
- API error rate > 5%
- SageMaker p99 latency > 500ms (finance)
- Glue job failure
- Step Functions execution failure
- Model drift detected (finance)
- Macie PHI detection (healthcare)

Notifications sent to `alarm_email` SNS topic.

---

## Disaster Recovery

### Backup Strategy

**S3 Buckets:**
- Versioning enabled (recover from accidental deletion)
- Replication to secondary region (optional, add `aws_s3_bucket_replication_configuration`)

**DynamoDB:**
- Point-in-time recovery (restore to any second in last 35 days)
- On-demand backups via `aws_dynamodb_table_export`

**State Machine Definitions:**
- Step Functions definitions stored in S3 via Terraform state

### Recovery Procedures

**Restore deleted S3 object:**

```bash
aws s3api list-object-versions --bucket BUCKET_NAME --prefix KEY
aws s3api copy-object \
  --copy-source BUCKET_NAME/KEY?versionId=VERSION_ID \
  --bucket BUCKET_NAME \
  --key KEY
```

**Restore DynamoDB table:**

```bash
aws dynamodb restore-table-to-point-in-time \
  --source-table-name sentiment-analysis-prod-results \
  --target-table-name sentiment-analysis-prod-results-restored \
  --restore-date-time 2025-01-15T10:00:00Z
```

---

## Contributing

When modifying this infrastructure:

1. **Test in dev environment first:**
   ```bash
   terraform apply -var="environment=dev"
   ```

2. **Validate Terraform configuration:**
   ```bash
   terraform init
   terraform validate
   terraform fmt -recursive
   ```

3. **Review security changes:**
   - IAM policies (least privilege?)
   - KMS key policies (correct principals?)
   - Security group rules (minimal ingress?)

4. **Update documentation** if adding/removing resources

---

## License

Proprietary - Internal use only

---

## Support

For issues or questions:
- Healthcare deployment: healthcare-ops@example.com
- Finance deployment: fintech-ops@example.com
- Infrastructure: devops@example.com
