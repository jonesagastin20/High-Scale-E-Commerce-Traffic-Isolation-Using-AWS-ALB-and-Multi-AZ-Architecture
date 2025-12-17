# Incident Reports & Root Cause Analysis

This document contains detailed troubleshooting guides and incident reports encountered during the ShopSphere deployment.

---

## Incident #1: 503 Service Unavailable Error

### Incident Summary

| Field | Value |
|-------|-------|
| **Date** | December 16, 2025 |
| **Severity** | High |
| **Impact** | All traffic to `/electronics/*` path failing |
| **Duration** | ~12 minutes |
| **Status** | Resolved |

### Symptoms

- ALB returning HTTP 503 errors for all requests to `/electronics/*` and `/mobile/*` paths
- Other paths (`/fashion/*`, `/home/*`) working correctly
- EC2 instance M1 showing healthy status (2/2 checks passed)

### Investigation Steps

1. **Verified EC2 Instance Status**
   ```
   ✅ Instance M1: Running
   ✅ Status Checks: 2/2 passed
   ✅ Apache Service: Active (systemctl status httpd)
   ```

2. **Checked Security Groups**
   ```
   ✅ ShopSphere-ALB-SG: Inbound 80 from 0.0.0.0/0
   ✅ ShopSphere-Web-SG: Inbound 80 from ALB-SG
   ```

3. **Examined Target Group Health**
   ```
   ❌ TG-Electronics: Status = Unhealthy
   ❌ Health Check: Failing
   ```

4. **Analyzed Health Check Configuration**
   ```
   Current Health Check Path: /
   Expected Content Location: /electronics/index.html
   
   Problem: Health check was pinging root path, but ALB routes
   traffic to /electronics/* - mismatch in health validation
   ```

### Root Cause

The Target Group `TG-Electronics` was configured with a health check path of `/` (root), but the instance M1 was serving Electronics content at `/electronics/index.html`. 

While the root path `/` existed and returned 200 OK, the ALB's Listener Rule was routing traffic to `/electronics/*`. The health check was validating the wrong endpoint.

### Resolution

1. Navigate to **EC2 > Target Groups > TG-Electronics**
2. Click **Health checks** tab > **Edit**
3. Change Health Check Path:
   - **Before:** `/`
   - **After:** `/electronics/index.html`
4. Save changes

### Verification

```bash
# Wait for 2 health check intervals (60 seconds)
# Target Group status changed: Unhealthy → Healthy

# Test endpoint
curl -I http://<ALB-DNS>/electronics/
# HTTP/1.1 200 OK
```

### Prevention Measures

- Always configure health check paths to match the actual service endpoint
- Use path-specific health checks for path-based routing configurations
- Document health check requirements in deployment runbooks

---

## Incident #2: 502 Bad Gateway Error

### Incident Summary

| Field | Value |
|-------|-------|
| **Date** | December 16, 2025 |
| **Severity** | High |
| **Impact** | All ALB traffic returning 502 |
| **Duration** | ~8 minutes |
| **Status** | Resolved |

### Symptoms

- All paths returning HTTP 502 Bad Gateway
- ALB access logs showing connection failures to backend instances
- EC2 instances accessible via direct IP (SSH working)

### Investigation Steps

1. **Verified ALB Configuration**
   ```
   ✅ Listener: HTTP:80 configured
   ✅ Target Groups: All attached
   ✅ Availability Zones: All 3 selected
   ```

2. **Checked Security Group Rules**
   ```
   ShopSphere-Web-SG Inbound Rules:
   ❌ HTTP (80) - Source: 0.0.0.0/0 (WRONG!)
   
   Expected:
   ✅ HTTP (80) - Source: ShopSphere-ALB-SG (Security Group ID)
   ```

3. **Tested Direct Connectivity**
   ```bash
   # From ALB subnet to EC2 - BLOCKED
   # Security group was allowing public IP but not ALB SG
   ```

### Root Cause

The `ShopSphere-Web-SG` security group was initially configured with:
- Inbound: `0.0.0.0/0` on port 80

This seems permissive but actually **doesn't work** because ALB traffic comes from the ALB's internal IP addresses, which are identified by the ALB Security Group, not by public IP ranges.

### Resolution

1. Navigate to **EC2 > Security Groups > ShopSphere-Web-SG**
2. Edit Inbound Rules:
   - **Delete:** HTTP (80) from `0.0.0.0/0`
   - **Add:** HTTP (80) from `ShopSphere-ALB-SG` (select Security Group as source type)
3. Save rules

### Verification

```bash
# Immediate effect - no restart required
curl http://<ALB-DNS>/
# HTTP/1.1 200 OK
```

### Prevention Measures

- Always use Security Group chaining for ALB → EC2 communication
- Never rely on IP-based rules for internal AWS service communication
- Document security group dependencies in architecture diagrams

---

## Incident #3: Uneven Traffic Distribution

### Incident Summary

| Field | Value |
|-------|-------|
| **Date** | December 16, 2025 |
| **Severity** | Low |
| **Impact** | Default path always hitting same instance |
| **Status** | Resolved |

### Symptoms

- Requests to `/` (default path) always returning "Instance M1"
- Expected round-robin distribution across M1, M2, M3

### Root Cause

Browser caching and connection keep-alive were causing requests to reuse the same backend connection.

### Resolution

Testing with cache-disabled requests:

```bash
# Use curl with no caching
for i in {1..10}; do
  curl -s http://<ALB-DNS>/ | grep "Instance"
done

# Results showed proper round-robin:
# Instance M1
# Instance M2
# Instance M3
# Instance M1
# ...
```

### Notes

This is expected ALB behavior. For true load distribution testing:
- Use multiple clients or disable keep-alive
- Use load testing tools like Apache Bench or wrk
- Check CloudWatch metrics for request distribution

---

## Common Troubleshooting Commands

### Check Target Group Health

```bash
aws elbv2 describe-target-health \
  --target-group-arn <TG-ARN> \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State]' \
  --output table
```

### View ALB Access Logs

```bash
# Enable access logs first in ALB attributes
# Logs stored in S3 bucket
aws s3 ls s3://<bucket>/AWSLogs/<account-id>/elasticloadbalancing/<region>/
```

### Test Health Check Endpoint

```bash
# From EC2 instance
curl -v http://localhost/electronics/index.html

# Expected: HTTP 200 with HTML content
```

### Verify Security Group Rules

```bash
aws ec2 describe-security-groups \
  --group-ids <SG-ID> \
  --query 'SecurityGroups[*].IpPermissions' \
  --output json
```

---

## Health Check Best Practices

1. **Match health check path to service endpoint**
   - If routing `/api/*` → health check should be `/api/health`

2. **Use appropriate thresholds**
   - Healthy threshold: 2 (quick recovery)
   - Unhealthy threshold: 3 (avoid flapping)
   - Interval: 30 seconds (balance between responsiveness and cost)

3. **Return proper status codes**
   - Health endpoint should return 200 OK
   - Include basic validation (DB connection, dependencies)

4. **Monitor health check metrics**
   - Set CloudWatch alarms for unhealthy host count
   - Alert when healthy hosts < minimum required

---

## Escalation Procedures

| Severity | Response Time | Escalation Path |
|----------|---------------|-----------------|
| **Critical** (Site down) | 5 minutes | On-call → Team Lead → Manager |
| **High** (Partial outage) | 15 minutes | On-call → Team Lead |
| **Medium** (Degraded) | 1 hour | On-call |
| **Low** (Minor issue) | Next business day | Ticket queue |
