# EC2 Instance Configuration

This document details the EC2 instance provisioning for the ShopSphere microservices architecture.

---

## Instance Overview

| Instance | Name | AZ | Subnet | Services | Target Groups |
|----------|------|-----|--------|----------|---------------|
| **M1** | ShopSphere-M1 | us-east-1a | Public-Subnet-1A | Electronics, Mobile | TG-Electronics, TG-General |
| **M2** | ShopSphere-M2 | us-east-1b | Public-Subnet-1B | Fashion, Men | TG-Fashion, TG-General |
| **M3** | ShopSphere-M3 | us-east-1c | Public-Subnet-1C | Home, Kitchen | TG-Home, TG-General |

---

## Instance M1: Electronics & Mobile (us-east-1a)

### Launch Configuration

| Setting | Value |
|---------|-------|
| **Name** | ShopSphere-M1 |
| **AMI** | Amazon Linux 2023 |
| **Instance Type** | t2.micro (Free Tier) |
| **VPC** | ShopSphere-VPC |
| **Subnet** | Public-Subnet-1A |
| **Auto-assign Public IP** | Enable |
| **Security Group** | ShopSphere-Web-SG |
| **Key Pair** | Your existing key pair |

### User Data Script

```bash
#!/bin/bash
yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

# Create directory structure
mkdir -p /var/www/html/electronics
mkdir -p /var/www/html/mobile

# Deploy Electronics page
cat > /var/www/html/electronics/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere Electronics</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
        }
        .container {
            text-align: center;
            padding: 40px;
            max-width: 600px;
        }
        h1 { font-size: 3em; margin-bottom: 10px; }
        .emoji { font-size: 4em; margin-bottom: 20px; }
        .subtitle { font-size: 1.3em; opacity: 0.9; margin-bottom: 30px; }
        .server-info {
            background: rgba(255,255,255,0.15);
            padding: 25px;
            border-radius: 15px;
            backdrop-filter: blur(10px);
        }
        .server-info h3 { margin-bottom: 15px; font-size: 1.2em; }
        .info-row { margin: 10px 0; font-size: 0.95em; }
        .label { opacity: 0.8; }
        .value { font-weight: bold; }
        .status { 
            display: inline-block;
            background: #4CAF50;
            padding: 5px 15px;
            border-radius: 20px;
            margin-top: 15px;
            font-size: 0.9em;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="emoji">🔌</div>
        <h1>ShopSphere Electronics</h1>
        <p class="subtitle">Latest Gadgets, Laptops & Home Appliances</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row">
                <span class="label">Instance:</span>
                <span class="value">M1 (ShopSphere-M1)</span>
            </div>
            <div class="info-row">
                <span class="label">Availability Zone:</span>
                <span class="value">us-east-1a</span>
            </div>
            <div class="info-row">
                <span class="label">Target Group:</span>
                <span class="value">TG-Electronics</span>
            </div>
            <div class="info-row">
                <span class="label">Path Routing:</span>
                <span class="value">/electronics/* OR /mobile/*</span>
            </div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
EOF

# Deploy Mobile page
cat > /var/www/html/mobile/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere Mobile</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
        }
        .container { text-align: center; padding: 40px; max-width: 600px; }
        h1 { font-size: 3em; margin-bottom: 10px; }
        .emoji { font-size: 4em; margin-bottom: 20px; }
        .subtitle { font-size: 1.3em; opacity: 0.9; margin-bottom: 30px; }
        .server-info {
            background: rgba(255,255,255,0.15);
            padding: 25px;
            border-radius: 15px;
        }
        .info-row { margin: 10px 0; }
        .status { 
            display: inline-block;
            background: #4CAF50;
            padding: 5px 15px;
            border-radius: 20px;
            margin-top: 15px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="emoji">📱</div>
        <h1>ShopSphere Mobile</h1>
        <p class="subtitle">Smartphones & Accessories</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row"><strong>Instance:</strong> M1 (us-east-1a)</div>
            <div class="info-row"><strong>Target Group:</strong> TG-Electronics</div>
            <div class="info-row"><strong>Path:</strong> /mobile/*</div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
EOF

# Root landing page
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere - Main Landing</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #232f3e;
            color: white;
            text-align: center;
            padding: 100px 20px;
        }
        h1 { font-size: 2.5em; margin-bottom: 20px; }
        .instance-badge {
            background: #ff9900;
            padding: 10px 20px;
            border-radius: 5px;
            display: inline-block;
            margin-top: 20px;
        }
    </style>
</head>
<body>
    <h1>🛒 Welcome to ShopSphere</h1>
    <p>Your one-stop e-commerce destination</p>
    <div class="instance-badge">
        <strong>Served by:</strong> Instance M1 (us-east-1a)
    </div>
    <p style="margin-top: 30px; opacity: 0.7;">
        This is the default landing page served by TG-General (round-robin)
    </p>
</body>
</html>
EOF
```

---

## Instance M2: Fashion & Men (us-east-1b)

### Launch Configuration

| Setting | Value |
|---------|-------|
| **Name** | ShopSphere-M2 |
| **AMI** | Amazon Linux 2023 |
| **Instance Type** | t2.micro |
| **Subnet** | Public-Subnet-1B |
| **Security Group** | ShopSphere-Web-SG |

### User Data Script

```bash
#!/bin/bash
yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

# Create directory structure
mkdir -p /var/www/html/fashion
mkdir -p /var/www/html/men

# Deploy Fashion page
cat > /var/www/html/fashion/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere Fashion</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
        }
        .container { text-align: center; padding: 40px; max-width: 600px; }
        h1 { font-size: 3em; margin-bottom: 10px; }
        .emoji { font-size: 4em; margin-bottom: 20px; }
        .subtitle { font-size: 1.3em; opacity: 0.9; margin-bottom: 30px; }
        .server-info {
            background: rgba(255,255,255,0.15);
            padding: 25px;
            border-radius: 15px;
        }
        .info-row { margin: 10px 0; }
        .status { 
            display: inline-block;
            background: #4CAF50;
            padding: 5px 15px;
            border-radius: 20px;
            margin-top: 15px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="emoji">👗</div>
        <h1>ShopSphere Fashion</h1>
        <p class="subtitle">Trending Styles & Collections</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row"><strong>Instance:</strong> M2 (ShopSphere-M2)</div>
            <div class="info-row"><strong>Availability Zone:</strong> us-east-1b</div>
            <div class="info-row"><strong>Target Group:</strong> TG-Fashion</div>
            <div class="info-row"><strong>Path Routing:</strong> /fashion/* OR /men/*</div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
EOF

# Deploy Men's page
cat > /var/www/html/men/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere Men's Wear</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
        }
        .container { text-align: center; padding: 40px; max-width: 600px; }
        h1 { font-size: 3em; margin-bottom: 10px; }
        .emoji { font-size: 4em; margin-bottom: 20px; }
        .subtitle { font-size: 1.3em; opacity: 0.9; margin-bottom: 30px; }
        .server-info {
            background: rgba(255,255,255,0.15);
            padding: 25px;
            border-radius: 15px;
        }
        .info-row { margin: 10px 0; }
        .status { 
            display: inline-block;
            background: #4CAF50;
            padding: 5px 15px;
            border-radius: 20px;
            margin-top: 15px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="emoji">👔</div>
        <h1>ShopSphere Men's Wear</h1>
        <p class="subtitle">Formal & Casual Clothing</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row"><strong>Instance:</strong> M2 (us-east-1b)</div>
            <div class="info-row"><strong>Target Group:</strong> TG-Fashion</div>
            <div class="info-row"><strong>Path:</strong> /men/*</div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
EOF

# Root landing page
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>ShopSphere - Main Landing</title>
    <style>
        body { font-family: Arial; background: #232f3e; color: white; text-align: center; padding: 100px; }
        .instance-badge { background: #ff9900; padding: 10px 20px; border-radius: 5px; display: inline-block; margin-top: 20px; }
    </style>
</head>
<body>
    <h1>🛒 Welcome to ShopSphere</h1>
    <p>Your one-stop e-commerce destination</p>
    <div class="instance-badge"><strong>Served by:</strong> Instance M2 (us-east-1b)</div>
</body>
</html>
EOF
```

---

## Instance M3: Home & Kitchen (us-east-1c)

### Launch Configuration

| Setting | Value |
|---------|-------|
| **Name** | ShopSphere-M3 |
| **AMI** | Amazon Linux 2023 |
| **Instance Type** | t2.micro |
| **Subnet** | Public-Subnet-1C |
| **Security Group** | ShopSphere-Web-SG |

### User Data Script

```bash
#!/bin/bash
yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

# Create directory structure
mkdir -p /var/www/html/home
mkdir -p /var/www/html/kitchen

# Deploy Home page
cat > /var/www/html/home/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere Home & Living</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
        }
        .container { text-align: center; padding: 40px; max-width: 600px; }
        h1 { font-size: 3em; margin-bottom: 10px; text-shadow: 2px 2px 4px rgba(0,0,0,0.2); }
        .emoji { font-size: 4em; margin-bottom: 20px; }
        .subtitle { font-size: 1.3em; opacity: 0.9; margin-bottom: 30px; }
        .server-info {
            background: rgba(255,255,255,0.2);
            padding: 25px;
            border-radius: 15px;
            color: #333;
        }
        .info-row { margin: 10px 0; }
        .status { 
            display: inline-block;
            background: #4CAF50;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            margin-top: 15px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="emoji">🏠</div>
        <h1>ShopSphere Home & Living</h1>
        <p class="subtitle">Furniture, Décor & More</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row"><strong>Instance:</strong> M3 (ShopSphere-M3)</div>
            <div class="info-row"><strong>Availability Zone:</strong> us-east-1c</div>
            <div class="info-row"><strong>Target Group:</strong> TG-Home</div>
            <div class="info-row"><strong>Path Routing:</strong> /home/* OR /kitchen/*</div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
EOF

# Deploy Kitchen page
cat > /var/www/html/kitchen/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ShopSphere Kitchen</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: linear-gradient(135deg, #ff9a9e 0%, #fecfef 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #333;
        }
        .container { text-align: center; padding: 40px; max-width: 600px; }
        h1 { font-size: 3em; margin-bottom: 10px; }
        .emoji { font-size: 4em; margin-bottom: 20px; }
        .subtitle { font-size: 1.3em; opacity: 0.8; margin-bottom: 30px; }
        .server-info {
            background: rgba(255,255,255,0.5);
            padding: 25px;
            border-radius: 15px;
        }
        .info-row { margin: 10px 0; }
        .status { 
            display: inline-block;
            background: #4CAF50;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            margin-top: 15px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="emoji">🍳</div>
        <h1>ShopSphere Kitchen</h1>
        <p class="subtitle">Cookware & Appliances</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row"><strong>Instance:</strong> M3 (us-east-1c)</div>
            <div class="info-row"><strong>Target Group:</strong> TG-Home</div>
            <div class="info-row"><strong>Path:</strong> /kitchen/*</div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
EOF

# Root landing page
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>ShopSphere - Main Landing</title>
    <style>
        body { font-family: Arial; background: #232f3e; color: white; text-align: center; padding: 100px; }
        .instance-badge { background: #ff9900; padding: 10px 20px; border-radius: 5px; display: inline-block; margin-top: 20px; }
    </style>
</head>
<body>
    <h1>🛒 Welcome to ShopSphere</h1>
    <p>Your one-stop e-commerce destination</p>
    <div class="instance-badge"><strong>Served by:</strong> Instance M3 (us-east-1c)</div>
</body>
</html>
EOF
```

---

## Verification Steps

### 1. Check Instance Status

```bash
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=ShopSphere-M*" \
  --query 'Reservations[*].Instances[*].[Tags[?Key==`Name`].Value|[0],InstanceId,State.Name,PublicIpAddress]' \
  --output table
```

### 2. Verify Apache is Running

```bash
# SSH into each instance
ssh -i your-key.pem ec2-user@<PUBLIC-IP>

# Check Apache status
sudo systemctl status httpd

# Verify content
curl localhost/electronics/index.html
curl localhost/mobile/index.html
```

### 3. Test Direct Access (Before ALB)

```bash
# Test M1 directly
curl http://<M1-PUBLIC-IP>/electronics/
curl http://<M1-PUBLIC-IP>/mobile/

# Test M2 directly
curl http://<M2-PUBLIC-IP>/fashion/
curl http://<M2-PUBLIC-IP>/men/

# Test M3 directly
curl http://<M3-PUBLIC-IP>/home/
curl http://<M3-PUBLIC-IP>/kitchen/
```
