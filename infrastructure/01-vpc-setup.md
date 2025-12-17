# VPC & Network Configuration

This document details the Virtual Private Cloud (VPC) setup for the ShopSphere multi-AZ architecture.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         ShopSphere-VPC (10.0.0.0/16)                    │
│                                                                         │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐          │
│  │ Public-Subnet-1A│  │ Public-Subnet-1B│  │ Public-Subnet-1C│          │
│  │   10.0.1.0/24   │  │   10.0.2.0/24   │  │   10.0.3.0/24   │          │
│  │   us-east-1a    │  │   us-east-1b    │  │   us-east-1c    │          │
│  │                 │  │                 │  │                 │          │
│  │    ┌─────┐      │  │    ┌─────┐      │  │    ┌─────┐      │          │
│  │    │ M1  │      │  │    │ M2  │      │  │    │ M3  │      │          │
│  │    └─────┘      │  │    └─────┘      │  │    └─────┘      │          │
│  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘          │
│           │                    │                    │                   │
│           └────────────────────┼────────────────────┘                   │
│                                │                                        │
│                    ┌───────────┴───────────┐                            │
│                    │    Route Table        │                            │
│                    │  0.0.0.0/0 → IGW      │                            │
│                    └───────────┬───────────┘                            │
│                                │                                        │
└────────────────────────────────┼────────────────────────────────────────┘
                                 │
                    ┌────────────┴────────────┐
                    │   Internet Gateway      │
                    │    ShopSphere-IGW       │
                    └────────────┬────────────┘
                                 │
                            [ Internet ]
```

---

## Step 1: Create VPC

### AWS Console Steps

1. Navigate to **VPC Dashboard** > **Your VPCs** > **Create VPC**
2. Configure:

| Setting | Value |
|---------|-------|
| **Name tag** | ShopSphere-VPC |
| **IPv4 CIDR block** | 10.0.0.0/16 |
| **IPv6 CIDR block** | No IPv6 CIDR block |
| **Tenancy** | Default |

3. Click **Create VPC**

### Enable DNS Settings

1. Select the newly created VPC
2. Click **Actions** > **Edit VPC settings**
3. Enable:
   - ✅ DNS resolution
   - ✅ DNS hostnames
4. Save changes

---

## Step 2: Create Internet Gateway

### AWS Console Steps

1. Navigate to **VPC Dashboard** > **Internet Gateways** > **Create internet gateway**
2. Configure:

| Setting | Value |
|---------|-------|
| **Name tag** | ShopSphere-IGW |

3. Click **Create internet gateway**
4. Select the IGW > **Actions** > **Attach to VPC**
5. Select **ShopSphere-VPC** > **Attach**

---

## Step 3: Create Subnets

### Subnet 1A (us-east-1a)

| Setting | Value |
|---------|-------|
| **VPC** | ShopSphere-VPC |
| **Subnet name** | Public-Subnet-1A |
| **Availability Zone** | us-east-1a |
| **IPv4 CIDR block** | 10.0.1.0/24 |

### Subnet 1B (us-east-1b)

| Setting | Value |
|---------|-------|
| **VPC** | ShopSphere-VPC |
| **Subnet name** | Public-Subnet-1B |
| **Availability Zone** | us-east-1b |
| **IPv4 CIDR block** | 10.0.2.0/24 |

### Subnet 1C (us-east-1c)

| Setting | Value |
|---------|-------|
| **VPC** | ShopSphere-VPC |
| **Subnet name** | Public-Subnet-1C |
| **Availability Zone** | us-east-1c |
| **IPv4 CIDR block** | 10.0.3.0/24 |

### Enable Auto-Assign Public IP

For each subnet:
1. Select subnet > **Actions** > **Edit subnet settings**
2. Enable **Auto-assign public IPv4 address**
3. Save

---

## Step 4: Configure Route Table

### Create Route Table

1. Navigate to **Route Tables** > **Create route table**
2. Configure:

| Setting | Value |
|---------|-------|
| **Name** | ShopSphere-Public-RT |
| **VPC** | ShopSphere-VPC |

### Add Internet Route

1. Select route table > **Routes** tab > **Edit routes**
2. Add route:

| Destination | Target |
|-------------|--------|
| 0.0.0.0/0 | ShopSphere-IGW |

3. Save changes

### Associate Subnets

1. Select route table > **Subnet associations** tab
2. Click **Edit subnet associations**
3. Select all three subnets:
   - ✅ Public-Subnet-1A
   - ✅ Public-Subnet-1B
   - ✅ Public-Subnet-1C
4. Save associations

---

## IP Address Planning

| Resource | CIDR | Available IPs | Purpose |
|----------|------|---------------|---------|
| **VPC** | 10.0.0.0/16 | 65,536 | Overall network |
| **Subnet-1A** | 10.0.1.0/24 | 251* | Zone A resources |
| **Subnet-1B** | 10.0.2.0/24 | 251* | Zone B resources |
| **Subnet-1C** | 10.0.3.0/24 | 251* | Zone C resources |
| **Reserved** | 10.0.4.0 - 10.0.255.0 | ~64,000 | Future expansion |

*AWS reserves 5 IPs per subnet (first 4 + last 1)

---

## Verification Commands

```bash
# List VPCs
aws ec2 describe-vpcs \
  --filters "Name=tag:Name,Values=ShopSphere-VPC" \
  --query 'Vpcs[*].[VpcId,CidrBlock,State]' \
  --output table

# List Subnets
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=<VPC-ID>" \
  --query 'Subnets[*].[SubnetId,AvailabilityZone,CidrBlock]' \
  --output table

# Verify Internet Gateway attachment
aws ec2 describe-internet-gateways \
  --filters "Name=attachment.vpc-id,Values=<VPC-ID>" \
  --query 'InternetGateways[*].[InternetGatewayId,Attachments[0].State]' \
  --output table
```

---

## Best Practices Applied

1. **Multi-AZ Deployment** - Subnets span 3 Availability Zones for high availability
2. **CIDR Planning** - Reserved IP space for future growth (private subnets, databases)
3. **DNS Enabled** - Required for ALB DNS resolution and service discovery
4. **Public Subnets** - Direct internet access for web servers (production would use NAT Gateway for private subnets)
