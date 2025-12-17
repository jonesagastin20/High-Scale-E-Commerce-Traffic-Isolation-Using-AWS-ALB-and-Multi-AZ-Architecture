# Target Groups Configuration

This document details the Target Group setup for ShopSphere's path-based routing architecture.

---

## Target Group Overview

| Target Group | Purpose | Registered Instances | Health Check Path |
|--------------|---------|---------------------|-------------------|
| **TG-General** | Default catch-all (round-robin) | M1, M2, M3 | `/` |
| **TG-Electronics** | Electronics & Mobile traffic | M1 only | `/electronics/index.html` |
| **TG-Fashion** | Fashion & Men's traffic | M2 only | `/fashion/index.html` |
| **TG-Home** | Home & Kitchen traffic | M3 only | `/home/index.html` |

---

## T1: TG-General (Default Traffic Handler)

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | TG-General |
| **Target Type** | Instances |
| **Protocol** | HTTP |
| **Port** | 80 |
| **VPC** | ShopSphere-VPC |

### Health Check Settings

| Setting | Value |
|---------|-------|
| **Protocol** | HTTP |
| **Path** | `/` |
| **Port** | Traffic port |
| **Healthy threshold** | 2 |
| **Unhealthy threshold** | 3 |
| **Timeout** | 5 seconds |
| **Interval** | 30 seconds |
| **Success codes** | 200 |


### Registered Targets

- ✅ ShopSphere-M1 (us-east-1a)
- ✅ ShopSphere-M2 (us-east-1b)
- ✅ ShopSphere-M3 (us-east-1c)

### Purpose

Handles all traffic that doesn't match specific path patterns. Uses round-robin distribution across all instances for load balancing.

---

## T2: TG-Electronics

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | TG-Electronics |
| **Target Type** | Instances |
| **Protocol** | HTTP |
| **Port** | 80 |
| **VPC** | ShopSphere-VPC |

### Health Check Settings

| Setting | Value |
|---------|-------|
| **Protocol** | HTTP |
| **Path** | `/electronics/index.html` |
| **Healthy threshold** | 2 |
| **Unhealthy threshold** | 3 |
| **Timeout** | 5 seconds |
| **Interval** | 30 seconds |

### Registered Targets

- ✅ ShopSphere-M1 (us-east-1a) **ONLY**

### Purpose

Dedicated target group for Electronics and Mobile traffic. Isolates tech-heavy traffic to prevent impact on other departments during flash sales.

---

## T3: TG-Fashion

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | TG-Fashion |
| **Target Type** | Instances |
| **Protocol** | HTTP |
| **Port** | 80 |
| **VPC** | ShopSphere-VPC |

### Health Check Settings

| Setting | Value |
|---------|-------|
| **Protocol** | HTTP |
| **Path** | `/fashion/index.html` |
| **Healthy threshold** | 2 |
| **Unhealthy threshold** | 3 |

### Registered Targets

- ✅ ShopSphere-M2 (us-east-1b) **ONLY**

### Purpose

Dedicated target group for Fashion and Men's clothing traffic. Provides fault isolation from Electronics and Home departments.

---

## T4: TG-Home

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | TG-Home |
| **Target Type** | Instances |
| **Protocol** | HTTP |
| **Port** | 80 |
| **VPC** | ShopSphere-VPC |

### Health Check Settings

| Setting | Value |
|---------|-------|
| **Protocol** | HTTP |
| **Path** | `/home/index.html` |
| **Healthy threshold** | 2 |
| **Unhealthy threshold** | 3 |

### Registered Targets

- ✅ ShopSphere-M3 (us-east-1c) **ONLY**

### Purpose

Dedicated target group for Home & Living and Kitchen traffic.

---

## AWS Console Steps

### Creating TG-General

1. Navigate to **EC2** > **Target Groups** > **Create target group**
2. Select **Instances** as target type
3. Enter name: `TG-General`
4. Protocol: HTTP, Port: 80
5. Select VPC: `ShopSphere-VPC`
6. Health check path: `/`
7. Click **Next**
8. Select ALL three instances (M1, M2, M3)
9. Click **Include as pending below**
10. Click **Create target group**

### Creating TG-Electronics

1. Create target group with name: `TG-Electronics`
2. Health check path: `/electronics/index.html`
3. Register **ONLY** M1 instance
4. Create target group

### Creating TG-Fashion

1. Create target group with name: `TG-Fashion`
2. Health check path: `/fashion/index.html`
3. Register **ONLY** M2 instance
4. Create target group

### Creating TG-Home

1. Create target group with name: `TG-Home`
2. Health check path: `/home/index.html`
3. Register **ONLY** M3 instance
4. Create target group

---

## Health Check Best Practices

### Why Path-Specific Health Checks?

```
❌ WRONG: Health check path = /
   Problem: Root path exists on all instances, but doesn't validate
   that the specific service (/electronics, /fashion, etc.) is working

✅ CORRECT: Health check path = /electronics/index.html
   Benefit: Validates the actual service endpoint that ALB routes to
```

### Threshold Recommendations

| Scenario | Healthy Threshold | Unhealthy Threshold |
|----------|-------------------|---------------------|
| **Quick Recovery** | 2 | 2 |
| **Balanced (Recommended)** | 2 | 3 |
| **Stable (Avoid Flapping)** | 3 | 5 |

---

## Verification Commands

```bash
# List all target groups
aws elbv2 describe-target-groups \
  --query 'TargetGroups[*].[TargetGroupName,TargetGroupArn]' \
  --output table

# Check health of specific target group
aws elbv2 describe-target-health \
  --target-group-arn <TG-ARN> \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State,TargetHealth.Reason]' \
  --output table

# View health check configuration
aws elbv2 describe-target-groups \
  --names TG-Electronics \
  --query 'TargetGroups[0].{Path:HealthCheckPath,Interval:HealthCheckIntervalSeconds,Threshold:HealthyThresholdCount}'
```
