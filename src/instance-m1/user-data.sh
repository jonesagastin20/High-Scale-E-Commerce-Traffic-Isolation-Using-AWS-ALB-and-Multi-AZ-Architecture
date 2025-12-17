#!/bin/bash
# ShopSphere Instance M1 - Electronics & Mobile
# Availability Zone: us-east-1a
# Target Groups: TG-Electronics, TG-General

yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

# Create directory structure
mkdir -p /var/www/html/electronics
mkdir -p /var/www/html/mobile

# Deploy Electronics page
cat > /var/www/html/electronics/index.html << 'ELECTRONICS_EOF'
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
        .container { text-align: center; padding: 40px; max-width: 600px; }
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
        <div class="emoji">🔌</div>
        <h1>ShopSphere Electronics</h1>
        <p class="subtitle">Latest Gadgets, Laptops & Home Appliances</p>
        <div class="server-info">
            <h3>🖥️ Server Information</h3>
            <div class="info-row"><strong>Instance:</strong> M1 (ShopSphere-M1)</div>
            <div class="info-row"><strong>Availability Zone:</strong> us-east-1a</div>
            <div class="info-row"><strong>Target Group:</strong> TG-Electronics</div>
            <div class="info-row"><strong>Path Routing:</strong> /electronics/* OR /mobile/*</div>
            <div class="status">✓ Service Healthy</div>
        </div>
    </div>
</body>
</html>
ELECTRONICS_EOF


# Deploy Mobile page
cat > /var/www/html/mobile/index.html << 'MOBILE_EOF'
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
MOBILE_EOF

# Root landing page
cat > /var/www/html/index.html << 'ROOT_EOF'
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
ROOT_EOF
