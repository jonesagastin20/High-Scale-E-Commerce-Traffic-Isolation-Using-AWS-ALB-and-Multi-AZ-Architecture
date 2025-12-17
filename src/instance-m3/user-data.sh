#!/bin/bash
# ShopSphere Instance M3 - Home & Kitchen
# Availability Zone: us-east-1c
# Target Groups: TG-Home, TG-General

yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

# Create directory structure
mkdir -p /var/www/html/home
mkdir -p /var/www/html/kitchen

# Deploy Home page
cat > /var/www/html/home/index.html << 'HOME_EOF'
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
HOME_EOF


# Deploy Kitchen page
cat > /var/www/html/kitchen/index.html << 'KITCHEN_EOF'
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
KITCHEN_EOF

# Root landing page
cat > /var/www/html/index.html << 'ROOT_EOF'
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
ROOT_EOF
