#!/bin/bash

# Script để setup môi trường WordPress với Docker
# Tạo các container cần thiết cho clone_tool_ver2.sh

echo "🚀 Setting up WordPress environment..."

# Tạo network nếu chưa có
echo "📡 Creating Docker network..."
docker network create wpnet 2>/dev/null || echo "Network wpnet already exists"

# Tạo source database container
echo "🗄️ Creating source database container (wp-site6-db)..."
docker run -d \
  --name wp-site6-db \
  --network wpnet \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=wordpress_site_6 \
  -e MYSQL_USER=wordpress \
  -e MYSQL_PASSWORD=wordpress \
  mysql:8

# Tạo target database container  
echo "🗄️ Creating target database container (wp-sitetest-db)..."
docker run -d \
  --name wp-sitetest-db \
  --network wpnet \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=wordpress_site_test \
  -e MYSQL_USER=wordpress \
  -e MYSQL_PASSWORD=wordpress \
  mysql:8

# Chờ database khởi động
echo "⏳ Waiting for databases to start..."
sleep 30

# Tạo source WordPress container
echo "🌐 Creating source WordPress container (wp-site16)..."
docker run -d \
  --name wp-site16 \
  --network wpnet \
  -p 8080:80 \
  -e WORDPRESS_DB_HOST=wp-site6-db:3306 \
  -e WORDPRESS_DB_NAME=wordpress_site_6 \
  -e WORDPRESS_DB_USER=wordpress \
  -e WORDPRESS_DB_PASSWORD=wordpress \
  -e WORDPRESS_TABLE_PREFIX=ffm_ \
  wordpress:latest

# Tạo target WordPress container
echo "🌐 Creating target WordPress container (wp-sitetest)..."
docker run -d \
  --name wp-sitetest \
  --network wpnet \
  -p 8081:80 \
  -e WORDPRESS_DB_HOST=wp-sitetest-db:3306 \
  -e WORDPRESS_DB_NAME=wordpress_site_test \
  -e WORDPRESS_DB_USER=wordpress \
  -e WORDPRESS_DB_PASSWORD=wordpress \
  -e WORDPRESS_TABLE_PREFIX=jtest_ \
  wordpress:latest

# Chờ WordPress khởi động
echo "⏳ Waiting for WordPress to start..."
sleep 60

# Cài đặt WP-CLI cho target container
echo "🔧 Installing WP-CLI in target container..."
docker exec wp-sitetest bash -c "curl -O https://raw.githubusercontent.com/wp-cli/wp-cli/gh-pages/phar/wp-cli.phar && chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp"

echo "✅ WordPress environment setup complete!"
echo ""
echo "📋 Available containers:"
echo "  - Source DB: wp-site6-db (wordpress_site_6)"
echo "  - Target DB: wp-sitetest-db (wordpress_site_test)" 
echo "  - Source WP: wp-site16 (http://localhost:8080)"
echo "  - Target WP: wp-sitetest (http://localhost:8081)"
echo ""
echo "🎯 You can now run: ./clone_tool_ver2.sh"
