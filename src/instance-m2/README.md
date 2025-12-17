# Instance M2 - Fashion & Men's Service

## Overview

| Property | Value |
|----------|-------|
| **Instance Name** | ShopSphere-M2 |
| **Availability Zone** | us-east-1b |
| **Subnet** | Public-Subnet-1B (10.0.2.0/24) |
| **Services** | Fashion, Men's Wear |
| **Target Groups** | TG-Fashion, TG-General |

## Directory Structure

```
/var/www/html/
├── index.html           # Root landing page (TG-General)
├── fashion/
│   └── index.html       # Fashion department page
└── men/
    └── index.html       # Men's clothing page
```

## Path Routing

| Path Pattern | Target Group | Description |
|--------------|--------------|-------------|
| `/fashion/*` | TG-Fashion | Fashion department |
| `/men/*` | TG-Fashion | Men's clothing section |
| `/` | TG-General | Default landing (round-robin) |

## Deployment

Copy `user-data.sh` to EC2 User Data field during instance launch, or run manually:

```bash
sudo bash user-data.sh
```

## Health Check

- **Path:** `/fashion/index.html`
- **Expected Response:** HTTP 200
