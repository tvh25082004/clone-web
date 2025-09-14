#!/bin/bash

# Script để setup WordPress sites hoàn chỉnh
# Cài đặt WordPress cho cả source và target sites

echo "🚀 Setting up WordPress sites..."

# Cài đặt WP-CLI cho source container
echo "🔧 Installing WP-CLI in source container..."
docker exec wp-real-source bash -c "apt-get update && apt-get install -y wget && wget https://github.com/wp-cli/wp-cli/releases/download/v2.10.0/wp-cli-2.10.0.phar && chmod +x wp-cli-2.10.0.phar && mv wp-cli-2.10.0.phar /usr/local/bin/wp"

# Cài đặt WP-CLI cho target container (nếu chưa có)
echo "🔧 Installing WP-CLI in target container..."
docker exec wp-real-target bash -c "apt-get update && apt-get install -y wget && wget https://github.com/wp-cli/wp-cli/releases/download/v2.10.0/wp-cli-2.10.0.phar && chmod +x wp-cli-2.10.0.phar && mv wp-cli-2.10.0.phar /usr/local/bin/wp"

# Chờ WordPress khởi động hoàn toàn
echo "⏳ Waiting for WordPress to fully initialize..."
sleep 30

# Setup source WordPress site
echo "🌐 Setting up source WordPress site..."
docker exec wp-real-source wp core install \
  --url="https://mycompany.com" \
  --title="My Company - Production Site" \
  --admin_user="admin" \
  --admin_password="admin123" \
  --admin_email="admin@mycompany.com" \
  --allow-root

# Setup target WordPress site
echo "🌐 Setting up target WordPress site..."
docker exec wp-real-target wp core install \
  --url="https://mycompany-staging.com" \
  --title="My Company - Staging Site" \
  --admin_user="admin" \
  --admin_password="admin123" \
  --admin_email="admin@mycompany-staging.com" \
  --allow-root

# Tạo uploads folder nếu chưa có
echo "📁 Creating uploads folders..."
docker exec wp-real-source mkdir -p /var/www/html/wp-content/uploads
docker exec wp-real-target mkdir -p /var/www/html/wp-content/uploads

# Tạo nội dung thật sự cho website công ty
echo "📝 Creating real company content..."
docker exec wp-real-source wp post create \
  --post_title="Chào mừng đến với My Company" \
  --post_content="<h2>Giới thiệu về công ty chúng tôi</h2><p>My Company là một công ty công nghệ hàng đầu chuyên cung cấp các giải pháp phần mềm và dịch vụ IT chất lượng cao. Với hơn 10 năm kinh nghiệm trong ngành, chúng tôi đã phục vụ hàng nghìn khách hàng trên toàn quốc.</p><h3>Dịch vụ của chúng tôi:</h3><ul><li>Phát triển phần mềm tùy chỉnh</li><li>Thiết kế website chuyên nghiệp</li><li>Dịch vụ bảo trì hệ thống</li><li>Tư vấn công nghệ</li></ul><p>Liên hệ với chúng tôi ngay hôm nay để được tư vấn miễn phí!</p>" \
  --post_status="publish" \
  --allow-root

docker exec wp-real-source wp post create \
  --post_title="Sản phẩm và Dịch vụ" \
  --post_content="<h2>Danh mục sản phẩm</h2><p>Chúng tôi cung cấp đa dạng các sản phẩm và dịch vụ công nghệ:</p><h3>1. Phát triển Website</h3><p>Thiết kế và phát triển website responsive, tối ưu SEO với các công nghệ hiện đại như React, Vue.js, WordPress.</p><h3>2. Ứng dụng Mobile</h3><p>Phát triển ứng dụng di động cho iOS và Android với giao diện đẹp và trải nghiệm người dùng tốt.</p><h3>3. Hệ thống ERP</h3><p>Xây dựng hệ thống quản lý doanh nghiệp toàn diện, tích hợp đầy đủ các module cần thiết.</p><h3>4. Cloud Services</h3><p>Dịch vụ cloud computing, backup dữ liệu, và bảo mật thông tin doanh nghiệp.</p>" \
  --post_status="publish" \
  --allow-root

docker exec wp-real-source wp post create \
  --post_title="Tin tức và Sự kiện" \
  --post_content="<h2>Tin tức mới nhất</h2><p>Chúng tôi vừa ra mắt sản phẩm mới - <strong>MyCompany Cloud Platform</strong> - một giải pháp toàn diện cho doanh nghiệp.</p><h3>Thông báo quan trọng:</h3><ul><li>Nâng cấp hệ thống bảo mật vào tháng 12/2024</li><li>Mở rộng dịch vụ hỗ trợ 24/7</li><li>Chương trình khuyến mãi đặc biệt cho khách hàng mới</li></ul><p>Hãy theo dõi trang web để cập nhật những tin tức mới nhất!</p>" \
  --post_status="publish" \
  --allow-root

docker exec wp-real-source wp post create \
  --post_title="Liên hệ" \
  --post_content="<h2>Thông tin liên hệ</h2><p><strong>Địa chỉ:</strong> 123 Đường ABC, Quận 1, TP.HCM</p><p><strong>Điện thoại:</strong> (028) 1234-5678</p><p><strong>Email:</strong> info@mycompany.com</p><p><strong>Website:</strong> https://mycompany.com</p><h3>Giờ làm việc:</h3><p>Thứ 2 - Thứ 6: 8:00 - 17:30<br>Thứ 7: 8:00 - 12:00<br>Chủ nhật: Nghỉ</p><h3>Hỗ trợ khách hàng:</h3><p>Hotline: 1900-1234 (miễn phí)<br>Email: support@mycompany.com</p>" \
  --post_status="publish" \
  --allow-root

docker exec wp-real-target wp post create \
  --post_title="Staging Site Ready" \
  --post_content="<p>Đây là staging site để test và phát triển. Nội dung sẽ được clone từ production site.</p>" \
  --post_status="publish" \
  --allow-root

echo "✅ WordPress sites setup complete!"
echo ""
echo "📋 Access your sites:"
echo "  - Source: http://localhost:8080 (admin/admin123)"
echo "  - Target: http://localhost:8081 (admin/admin123)"
echo ""
echo "🌐 Domains configured:"
echo "  - Source: https://mycompany.com (Production)"
echo "  - Target: https://mycompany-staging.com (Staging)"
echo ""
echo "📝 Content created:"
echo "  - 4 real company posts in source site"
echo "  - 1 staging post in target site"
echo ""
echo "🎯 You can now run: ./clone_tool_ver2.sh"
