#!/bin/bash

# Script để setup môi trường WordPress với Docker
# Tạo các container cần thiết cho clone_tool_ver2.sh

echo "🚀 Setting up WordPress environment..."

# Tạo network nếu chưa có
echo "📡 Creating Docker network..."
docker network create wpnet 2>/dev/null || echo "Network wpnet already exists"

# Tạo source database container
echo "🗄️ Creating source database container (wp-real-source-db)..."
docker run -d \
  --name wp-real-source-db \
  --network wpnet \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=wordpress_real_source \
  -e MYSQL_USER=wordpress \
  -e MYSQL_PASSWORD=wordpress \
  mysql:8

# Tạo target database container  
echo "🗄️ Creating target database container (wp-real-target-db)..."
docker run -d \
  --name wp-real-target-db \
  --network wpnet \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=wordpress_real_target \
  -e MYSQL_USER=wordpress \
  -e MYSQL_PASSWORD=wordpress \
  mysql:8

# Chờ database khởi động
echo "⏳ Waiting for databases to start..."
sleep 30

# Tạo source WordPress container
echo "🌐 Creating source WordPress container (wp-real-source)..."
docker run -d \
  --name wp-real-source \
  --network wpnet \
  -p 8080:80 \
  -e WORDPRESS_DB_HOST=wp-real-source-db:3306 \
  -e WORDPRESS_DB_NAME=wordpress_real_source \
  -e WORDPRESS_DB_USER=wordpress \
  -e WORDPRESS_DB_PASSWORD=wordpress \
  -e WORDPRESS_TABLE_PREFIX=wp_ \
  wordpress:latest

# Tạo target WordPress container
echo "🌐 Creating target WordPress container (wp-real-target)..."
docker run -d \
  --name wp-real-target \
  --network wpnet \
  -p 8081:80 \
  -e WORDPRESS_DB_HOST=wp-real-target-db:3306 \
  -e WORDPRESS_DB_NAME=wordpress_real_target \
  -e WORDPRESS_DB_USER=wordpress \
  -e WORDPRESS_DB_PASSWORD=wordpress \
  -e WORDPRESS_TABLE_PREFIX=real_ \
  wordpress:latest

# Chờ WordPress khởi động
echo "⏳ Waiting for WordPress to start..."
sleep 60

# Cài đặt WP-CLI cho target container
echo "🔧 Installing WP-CLI in target container..."
docker exec wp-real-target bash -c "curl -O https://raw.githubusercontent.com/wp-cli/wp-cli/gh-pages/phar/wp-cli.phar && chmod +x wp-cli.phar && mv wp-cli.phar /usr/local/bin/wp"

echo "✅ WordPress environment setup complete!"
echo ""
echo "📋 Available containers:"
echo "  - Source DB: wp-real-source-db (wordpress_real_source)"
echo "  - Target DB: wp-real-target-db (wordpress_real_target)" 
echo "  - Source WP: wp-real-source (http://localhost:8080)"
echo "  - Target WP: wp-real-target (http://localhost:8081)"
echo ""
echo "🎯 You can now run: ./clone_tool_ver2.sh"
