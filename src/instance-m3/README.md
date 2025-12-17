# Instance M3 - Home & Kitchen Service

## Overview

| Property | Value |
|----------|-------|
| **Instance Name** | ShopSphere-M3 |
| **Availability Zone** | us-east-1c |
| **Subnet** | Public-Subnet-1C (10.0.3.0/24) |
| **Services** | Home & Living, Kitchen |
| **Target Groups** | TG-Home, TG-General |

## Directory Structure

```
/var/www/html/
├── index.html           # Root landing page (TG-General)
├── home/
│   └── index.html       # Home & Living department page
└── kitchen/
    └── index.html       # Kitchen appliances page
```

## Path Routing

| Path Pattern | Target Group | Description |
|--------------|--------------|-------------|
| `/home/*` | TG-Home | Home & Living department |
| `/kitchen/*` | TG-Home | Kitchen section |
| `/` | TG-General | Default landing (round-robin) |

## Deployment

Copy `user-data.sh` to EC2 User Data field during instance launch, or run manually:

```bash
sudo bash user-data.sh
```

## Health Check

- **Path:** `/home/index.html`
- **Expected Response:** HTTP 200
