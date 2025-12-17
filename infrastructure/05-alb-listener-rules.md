# ALB & Listener Rules Configuration

This document details the Application Load Balancer setup and path-based routing rules.

---

## ALB Configuration

### Basic Settings

| Setting | Value |
|---------|-------|
| **Name** | ShopSphere-ALB |
| **Scheme** | Internet-facing |
| **IP address type** | IPv4 |
| **VPC** | ShopSphere-VPC |

### Network Mapping

| Availability Zone | Subnet |
|-------------------|--------|
| us-east-1a | Public-Subnet-1A |
| us-east-1b | Public-Subnet-1B |
| us-east-1c | Public-Subnet-1C |

### Security Groups

- **ShopSphere-ALB-SG** (Allows HTTP:80 from 0.0.0.0/0)

### Listeners

| Protocol | Port | Default Action |
|----------|------|----------------|
| HTTP | 80 | Forward to TG-General |

---

## Listener Rules Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    ALB Listener (HTTP:80)                   │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Rule Evaluation Order                    │
│                   (Lower Priority = First)                  │
└─────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌───────────────┐    ┌───────────────┐    ┌───────────────┐
│   Priority 10 │    │   Priority 20 │    │   Priority 30 │
│  Electronics  │    │    Fashion    │    │     Home      │
│               │    │               │    │               │
│ /electronics* │    │  /fashion*    │    │   /home*      │
│   /mobile*    │    │    /men*      │    │  /kitchen*    │
│               │    │               │    │               │
│      ↓        │    │      ↓        │    │      ↓        │
│TG-Electronics │    │  TG-Fashion   │    │   TG-Home     │
└───────────────┘    └───────────────┘    └───────────────┘
        │                     │                     │
        └─────────────────────┼─────────────────────┘
                              │
                              ▼ (No match)
                    ┌───────────────┐
                    │  Priority 100 │
                    │   (Default)   │
                    │               │
                    │      /*       │
                    │               │
                    │  TG-General   │
                    └───────────────┘
```

---

## Rule 1: Electronics Traffic (Priority 10)

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | Electronics-Mobile-Rule |
| **Priority** | 10 |
| **Action** | Forward to TG-Electronics |

### Conditions (OR Logic)

| Condition Type | Value |
|----------------|-------|
| Path pattern | `/electronics*` |
| Path pattern | `/mobile*` |

### Matching URLs

- ✅ `/electronics/`
- ✅ `/electronics/index.html`
- ✅ `/electronics/laptops`
- ✅ `/mobile/`
- ✅ `/mobile/iphone`
- ❌ `/fashion/` (doesn't match)

---

## Rule 2: Fashion Traffic (Priority 20)

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | Fashion-Men-Rule |
| **Priority** | 20 |
| **Action** | Forward to TG-Fashion |

### Conditions (OR Logic)

| Condition Type | Value |
|----------------|-------|
| Path pattern | `/fashion*` |
| Path pattern | `/men*` |

### Matching URLs

- ✅ `/fashion/`
- ✅ `/fashion/dresses`
- ✅ `/men/`
- ✅ `/men/shirts`
- ❌ `/electronics/` (doesn't match)

---

## Rule 3: Home & Kitchen Traffic (Priority 30)

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | Home-Kitchen-Rule |
| **Priority** | 30 |
| **Action** | Forward to TG-Home |

### Conditions (OR Logic)

| Condition Type | Value |
|----------------|-------|
| Path pattern | `/home*` |
| Path pattern | `/kitchen*` |

### Matching URLs

- ✅ `/home/`
- ✅ `/home/furniture`
- ✅ `/kitchen/`
- ✅ `/kitchen/appliances`

---

## Default Rule (Priority 100)

### Configuration

| Setting | Value |
|---------|-------|
| **Name** | Default |
| **Priority** | Last (default) |
| **Action** | Forward to TG-General |

### Behavior

Catches all requests that don't match any other rule. Distributes traffic round-robin across M1, M2, M3.

### Matching URLs

- ✅ `/`
- ✅ `/about`
- ✅ `/contact`
- ✅ `/cart`
- ✅ Any path not matching above rules

---

## AWS Console Steps

### Step 1: Create ALB

1. Navigate to **EC2** > **Load Balancers** > **Create Load Balancer**
2. Select **Application Load Balancer**
3. Configure:
   - Name: `ShopSphere-ALB`
   - Scheme: Internet-facing
   - IP address type: IPv4
4. Network mapping:
   - VPC: ShopSphere-VPC
   - Select all 3 AZs and their public subnets
5. Security groups:
   - Remove default
   - Select `ShopSphere-ALB-SG`
6. Listeners:
   - Protocol: HTTP
   - Port: 80
   - Default action: Forward to `TG-General`
7. Click **Create load balancer**

### Step 2: Add Listener Rules

1. Select `ShopSphere-ALB`
2. Go to **Listeners and rules** tab
3. Click on the HTTP:80 listener
4. Click **Manage rules** > **Add rules**

#### Add Electronics Rule

1. Click **Add rule**
2. Name: `Electronics-Mobile-Rule`
3. Add condition:
   - Condition type: Path
   - Path pattern: `/electronics*`
4. Add another condition (click + Add condition):
   - Condition type: Path
   - Path pattern: `/mobile*`
5. Action: Forward to `TG-Electronics`
6. Priority: 10
7. Save

#### Add Fashion Rule

1. Add rule with name: `Fashion-Men-Rule`
2. Conditions: `/fashion*` AND `/men*`
3. Action: Forward to `TG-Fashion`
4. Priority: 20

#### Add Home Rule

1. Add rule with name: `Home-Kitchen-Rule`
2. Conditions: `/home*` AND `/kitchen*`
3. Action: Forward to `TG-Home`
4. Priority: 30

---

## Testing the Configuration

### Get ALB DNS Name

```bash
aws elbv2 describe-load-balancers \
  --names ShopSphere-ALB \
  --query 'LoadBalancers[0].DNSName' \
  --output text
```

### Test Each Path

```bash
ALB_DNS="<your-alb-dns-name>"

# Test Electronics (should hit M1)
curl http://$ALB_DNS/electronics/
curl http://$ALB_DNS/mobile/

# Test Fashion (should hit M2)
curl http://$ALB_DNS/fashion/
curl http://$ALB_DNS/men/

# Test Home (should hit M3)
curl http://$ALB_DNS/home/
curl http://$ALB_DNS/kitchen/

# Test Default (round-robin M1/M2/M3)
for i in {1..6}; do curl -s http://$ALB_DNS/ | grep "Instance"; done
```

### Expected Results

```
/electronics/ → "Instance M1 (us-east-1a)"
/mobile/      → "Instance M1 (us-east-1a)"
/fashion/     → "Instance M2 (us-east-1b)"
/men/         → "Instance M2 (us-east-1b)"
/home/        → "Instance M3 (us-east-1c)"
/kitchen/     → "Instance M3 (us-east-1c)"
/             → Rotates between M1, M2, M3
```

---

## Rule Priority Explained

Rules are evaluated in order of priority (lowest number first):

1. **Priority 10** - Check if path matches `/electronics*` or `/mobile*`
2. **Priority 20** - Check if path matches `/fashion*` or `/men*`
3. **Priority 30** - Check if path matches `/home*` or `/kitchen*`
4. **Default** - If no rules match, use default action

### Why Priority Matters

```
Example: Request to /electronics/mobile-phones

Priority 10 (Electronics): /electronics* ✓ MATCH → TG-Electronics
(Rule evaluation stops here)

If priorities were reversed:
Priority 10 (Home): /home* ✗ No match
Priority 20 (Fashion): /fashion* ✗ No match
Priority 30 (Electronics): /electronics* ✓ MATCH → TG-Electronics
```

Lower priority numbers = higher precedence = evaluated first.
