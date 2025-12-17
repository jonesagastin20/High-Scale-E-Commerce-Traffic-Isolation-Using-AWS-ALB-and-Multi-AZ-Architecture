#!/bin/bash
# ShopSphere Instance M2 - Fashion & Men
# Availability Zone: us-east-1b
# Target Groups: TG-Fashion, TG-General

yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd

# Create directory structure
mkdir -p /var/www/html/fashion
mkdir -p /var/www/html/men

# Deploy Fashion page
cat > /var/www/html/fashion/index.html << 'FASHION_EOF'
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
FASHION_EOF


# Deploy Men's page
cat > /var/www/html/men/index.html << 'MEN_EOF'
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
MEN_EOF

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
    <div class="instance-badge"><strong>Served by:</strong> Instance M2 (us-east-1b)</div>
</body>
</html>
ROOT_EOF
