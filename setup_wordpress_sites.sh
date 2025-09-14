#!/bin/bash

# Script để setup WordPress sites hoàn chỉnh
# Cài đặt WordPress cho cả source và target sites

echo "🚀 Setting up WordPress sites..."

# Cài đặt WP-CLI cho source container
echo "🔧 Installing WP-CLI in source container..."
docker exec wp-site16 bash -c "apt-get update && apt-get install -y wget && wget https://github.com/wp-cli/wp-cli/releases/download/v2.10.0/wp-cli-2.10.0.phar && chmod +x wp-cli-2.10.0.phar && mv wp-cli-2.10.0.phar /usr/local/bin/wp"

# Cài đặt WP-CLI cho target container (nếu chưa có)
echo "🔧 Installing WP-CLI in target container..."
docker exec wp-sitetest bash -c "apt-get update && apt-get install -y wget && wget https://github.com/wp-cli/wp-cli/releases/download/v2.10.0/wp-cli-2.10.0.phar && chmod +x wp-cli-2.10.0.phar && mv wp-cli-2.10.0.phar /usr/local/bin/wp"

# Chờ WordPress khởi động hoàn toàn
echo "⏳ Waiting for WordPress to fully initialize..."
sleep 30

# Setup source WordPress site
echo "🌐 Setting up source WordPress site..."
docker exec wp-site16 wp core install \
  --url="https://fulfillmentmmoha.com" \
  --title="Fulfillment MM" \
  --admin_user="admin" \
  --admin_password="admin123" \
  --admin_email="admin@fulfillmentmmoha.com" \
  --allow-root

# Setup target WordPress site
echo "🌐 Setting up target WordPress site..."
docker exec wp-sitetest wp core install \
  --url="https://thedesignertotes.xyz" \
  --title="The Designer Totes" \
  --admin_user="admin" \
  --admin_password="admin123" \
  --admin_email="admin@thedesignertotes.xyz" \
  --allow-root

# Tạo uploads folder nếu chưa có
echo "📁 Creating uploads folders..."
docker exec wp-site16 mkdir -p /var/www/html/wp-content/uploads
docker exec wp-sitetest mkdir -p /var/www/html/wp-content/uploads

# Tạo một số sample content
echo "📝 Creating sample content..."
docker exec wp-site16 wp post create \
  --post_title="Sample Post" \
  --post_content="This is a sample post for testing." \
  --post_status="publish" \
  --allow-root

docker exec wp-sitetest wp post create \
  --post_title="Sample Post" \
  --post_content="This is a sample post for testing." \
  --post_status="publish" \
  --allow-root

echo "✅ WordPress sites setup complete!"
echo ""
echo "📋 Access your sites:"
echo "  - Source: http://localhost:8080 (admin/admin123)"
echo "  - Target: http://localhost:8081 (admin/admin123)"
echo ""
echo "🎯 You can now run: ./clone_tool_ver2.sh"
