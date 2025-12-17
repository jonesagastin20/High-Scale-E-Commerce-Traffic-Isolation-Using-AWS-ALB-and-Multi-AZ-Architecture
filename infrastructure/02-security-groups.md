# Security Groups Configuration

This document details the security group setup implementing zero-trust network architecture for ShopSphere.

---

## Security Architecture

```
                    ┌─────────────────────────────────────┐
                    │           INTERNET                  │
                    │         (0.0.0.0/0)                 │
                    └─────────────────┬───────────────────┘
                                      │
                                      │ HTTP (Port 80)
                                      ▼
                    ┌─────────────────────────────────────┐
                    │       ShopSphere-ALB-SG             │
                    │                                     │
                    │  Inbound:  0.0.0.0/0 → Port 80     │
                    │  Outbound: All Traffic              │
                    │                                     │
                    │         [ ALB Lives Here ]          │
                    └─────────────────┬───────────────────┘
                                      │
                                      │ HTTP (Port 80)
                                      │ Source: ALB-SG ID
                                      ▼
                    ┌─────────────────────────────────────┐
                    │       ShopSphere-Web-SG             │
                    │                                     │
                    │  Inbound:  ALB-SG → Port 80        │
                    │  Inbound:  My IP → Port 22 (SSH)   │
                    │  Outbound: All Traffic              │
                    │                                     │
                    │    [ EC2 Instances Live Here ]      │
                    │         M1    M2    M3              │
                    └─────────────────────────────────────┘
```

---

## Security Group 1: ShopSphere-ALB-SG

**Purpose:** Controls traffic to/from the Application Load Balancer

### Create Security Group

1. Navigate to **EC2** > **Security Groups** > **Create security group**
2. Configure:

| Setting | Value |
|---------|-------|
| **Security group name** | ShopSphere-ALB-SG |
| **Description** | Security group for ShopSphere Application Load Balancer |
| **VPC** | ShopSphere-VPC |

### Inbound Rules

| Type | Protocol | Port Range | Source | Description |
|------|----------|------------|--------|-------------|
| HTTP | TCP | 80 | 0.0.0.0/0 | Allow HTTP from internet |
| HTTPS | TCP | 443 | 0.0.0.0/0 | Allow HTTPS from internet (future) |

### Outbound Rules

| Type | Protocol | Port Range | Destination | Description |
|------|----------|------------|-------------|-------------|
| All traffic | All | All | 0.0.0.0/0 | Allow all outbound |

---

## Security Group 2: ShopSphere-Web-SG

**Purpose:** Controls traffic to/from EC2 web server instances

### Create Security Group

| Setting | Value |
|---------|-------|
| **Security group name** | ShopSphere-Web-SG |
| **Description** | Security group for ShopSphere EC2 web servers |
| **VPC** | ShopSphere-VPC |

### Inbound Rules

| Type | Protocol | Port Range | Source | Description |
|------|----------|------------|--------|-------------|
| HTTP | TCP | 80 | ShopSphere-ALB-SG | Allow HTTP from ALB only |
| SSH | TCP | 22 | `<Your-IP>/32` | Allow SSH for management |

> ⚠️ **Critical:** The HTTP rule source must be the **Security Group ID** of ShopSphere-ALB-SG, NOT an IP address!

### Outbound Rules

| Type | Protocol | Port Range | Destination | Description |
|------|----------|------------|-------------|-------------|
| All traffic | All | All | 0.0.0.0/0 | Allow all outbound (yum updates, etc.) |

---

## Security Group Chaining Explained

### Why Use Security Group IDs Instead of IPs?

**Traditional Approach (Less Secure):**
```
Inbound: 0.0.0.0/0 → Port 80
Problem: Anyone on the internet can directly access EC2 instances
```

**Security Group Chaining (Recommended):**
```
Inbound: sg-0abc123def456 (ALB-SG) → Port 80
Benefit: Only traffic originating from ALB can reach EC2 instances
```

### Benefits

1. **Defense in Depth** - Even if someone discovers EC2 public IPs, they cannot connect directly
2. **Dynamic Updates** - If ALB IPs change, rules automatically apply
3. **Audit Trail** - Clear documentation of allowed traffic flows
4. **Blast Radius Reduction** - Compromised instance cannot be accessed directly

---

## AWS Console Configuration Steps

### Step 1: Create ALB Security Group

1. Go to **EC2** > **Security Groups** > **Create security group**
2. Enter name: `ShopSphere-ALB-SG`
3. Select VPC: `ShopSphere-VPC`
4. Add Inbound Rule:
   - Type: HTTP
   - Source: Anywhere-IPv4 (0.0.0.0/0)
5. Click **Create security group**

### Step 2: Create Web Security Group

1. Create another security group: `ShopSphere-Web-SG`
2. Select VPC: `ShopSphere-VPC`
3. Add Inbound Rules:
   - **Rule 1:**
     - Type: HTTP
     - Source: Custom → Search and select `ShopSphere-ALB-SG`
   - **Rule 2:**
     - Type: SSH
     - Source: My IP (auto-fills your current IP)
4. Click **Create security group**

---

## Verification Commands

```bash
# List security groups in VPC
aws ec2 describe-security-groups \
  --filters "Name=vpc-id,Values=<VPC-ID>" \
  --query 'SecurityGroups[*].[GroupId,GroupName]' \
  --output table

# View ALB-SG rules
aws ec2 describe-security-groups \
  --group-names "ShopSphere-ALB-SG" \
  --query 'SecurityGroups[0].IpPermissions' \
  --output json

# View Web-SG rules (should show ALB-SG as source)
aws ec2 describe-security-groups \
  --group-names "ShopSphere-Web-SG" \
  --query 'SecurityGroups[0].IpPermissions' \
  --output json
```

---

## Common Mistakes to Avoid

### ❌ Mistake 1: Using 0.0.0.0/0 for Web-SG HTTP

```
# WRONG - Allows direct internet access to EC2
Inbound: HTTP | 80 | 0.0.0.0/0
```

### ✅ Correct: Use ALB Security Group ID

```
# RIGHT - Only ALB can reach EC2
Inbound: HTTP | 80 | sg-0abc123 (ShopSphere-ALB-SG)
```

### ❌ Mistake 2: Forgetting to Update SSH Source

```
# WRONG - Allows SSH from anywhere (security risk!)
Inbound: SSH | 22 | 0.0.0.0/0
```

### ✅ Correct: Restrict to Your IP

```
# RIGHT - Only your IP can SSH
Inbound: SSH | 22 | 203.0.113.50/32
```

---

## Production Enhancements

For production environments, consider:

1. **Remove SSH Access** - Use AWS Systems Manager Session Manager instead
2. **Add WAF** - Attach AWS WAF to ALB for application-layer protection
3. **Enable VPC Flow Logs** - Monitor all network traffic for security analysis
4. **Use Private Subnets** - Place EC2 in private subnets with NAT Gateway
5. **Implement NACLs** - Add Network ACLs as additional defense layer
