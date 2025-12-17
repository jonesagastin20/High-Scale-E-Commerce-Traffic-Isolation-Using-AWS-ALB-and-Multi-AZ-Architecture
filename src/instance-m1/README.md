# Instance M1 - Electronics & Mobile Service

## Overview

| Property | Value |
|----------|-------|
| **Instance Name** | ShopSphere-M1 |
| **Availability Zone** | us-east-1a |
| **Subnet** | Public-Subnet-1A (10.0.1.0/24) |
| **Services** | Electronics, Mobile |
| **Target Groups** | TG-Electronics, TG-General |

## Directory Structure

```
/var/www/html/
├── index.html           # Root landing page (TG-General)
├── electronics/
│   └── index.html       # Electronics department page
└── mobile/
    └── index.html       # Mobile phones page
```

## Path Routing

| Path Pattern | Target Group | Description |
|--------------|--------------|-------------|
| `/electronics/*` | TG-Electronics | Electronics department |
| `/mobile/*` | TG-Electronics | Mobile phones section |
| `/` | TG-General | Default landing (round-robin) |

## Deployment

Copy `user-data.sh` to EC2 User Data field during instance launch, or run manually:

```bash
sudo bash user-data.sh
```

## Health Check

- **Path:** `/electronics/index.html`
- **Expected Response:** HTTP 200
