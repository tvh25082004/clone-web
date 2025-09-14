# WordPress Site Cloning System

## 📋 Tổng quan dự án

Hệ thống tự động hóa để **clone (sao chép) WordPress sites** từ một site nguồn sang site đích với đầy đủ tính năng:

- ✅ **Clone database**: Sao chép toàn bộ dữ liệu WordPress
- ✅ **Clone uploads**: Sao chép thư mục media/files  
- ✅ **Thay đổi domain**: Tự động cập nhật URL từ domain cũ sang domain mới
- ✅ **Thay đổi table prefix**: Đổi prefix bảng database (ví dụ: `wp_` → `jtest_`)
- ✅ **Serialize-safe**: Xử lý an toàn dữ liệu serialized trong WordPress
- ✅ **Docker-based**: Sử dụng Docker để tạo môi trường isolated

## 🎯 Use Cases

- **Staging → Production**: Deploy từ môi trường test sang live
- **Site migration**: Chuyển site từ domain cũ sang domain mới  
- **Backup & Restore**: Tạo bản sao site để test
- **Multi-site setup**: Tạo nhiều site từ template chung

## 🚀 Cài đặt và chạy

### Yêu cầu hệ thống
- Docker và Docker Compose
- Bash shell
- Internet connection

### Bước 1: Clone repository
```bash
git clone <repository-url>
cd backup
```

### Bước 2: Cấp quyền thực thi
```bash
chmod +x *.sh
```

### Bước 3: Setup môi trường Docker
```bash
./setup_wp_environment.sh
```

**Kết quả:**
- Tạo Docker network `wpnet`
- Tạo 2 MySQL containers: `wp-site6-db`, `wp-sitetest-db`
- Tạo 2 WordPress containers: `wp-site16`, `wp-sitetest`
- Cài đặt WP-CLI cho target container

### Bước 4: Setup WordPress sites
```bash
./setup_wordpress_sites.sh
```

**Kết quả:**
- Cài đặt WordPress hoàn chỉnh cho cả 2 sites
- Tạo admin users: `admin/admin123`
- Tạo sample content để test
- Tạo uploads folders

### Bước 5: Chạy clone
```bash
./clone_tool_ver2.sh
```

**Kết quả:**
- Clone database từ source sang target
- Thay đổi prefix: `ffm_` → `jtest_`
- Thay đổi domain: `fulfillmentmmoha.com` → `thedesignertotes.xyz`
- Copy uploads folder
- Chạy WP-CLI search-replace

## 📁 Cấu trúc project

```
backup/
├── README.md                    # Tài liệu hướng dẫn
├── clone_tool_ver2.sh          # Script clone chính
├── setup_wp_environment.sh     # Setup Docker environment
├── setup_wordpress_sites.sh    # Setup WordPress sites
├── dump_wp_db.sh              # Script dump database
├── get_backup_sql.sh          # Script backup database
├── push_backup_sql.sh         # Script restore database
└── wp-temp.sql                # File database tạm thời
```

## ⚙️ Cấu hình

### Source Site (Site nguồn)
```bash
SOURCE_DB_CONTAINER="wp-site6-db"
SOURCE_WEB_CONTAINER="wp-site16"
SOURCE_DB_NAME="wordpress_site_6"
SOURCE_DB_USER="wordpress"
SOURCE_DB_PASS="wordpress"
SOURCE_PREFIX="ffm_"
SOURCE_DOMAIN="fulfillmentmmoha.com"
```

### Target Site (Site đích)
```bash
TARGET_DB_CONTAINER="wp-sitetest-db"
TARGET_WEB_CONTAINER="wp-sitetest"
TARGET_DB_NAME="wordpress_site_test"
TARGET_DB_USER="wordpress"
TARGET_DB_PASS="wordpress"
TARGET_PREFIX="jtest_"
TARGET_DOMAIN="thedesignertotes.xyz"
```

## 🌐 Truy cập sites

Sau khi setup hoàn tất, bạn có thể truy cập:

- **Source Site**: http://localhost:8080
  - Username: `admin`
  - Password: `admin123`

- **Target Site**: http://localhost:8081
  - Username: `admin`
  - Password: `admin123`

## 🔧 Scripts chi tiết

### `clone_tool_ver2.sh` - Script clone chính
**Chức năng:**
1. Dump database từ source container
2. Thay đổi prefix và domain trong dump file
3. Drop các bảng cũ trong target database
4. Import database đã được cập nhật
5. Copy uploads folder từ source sang target
6. Chạy WP-CLI search-replace để cập nhật domain
7. Cleanup file tạm thời

**Cách chạy:**
```bash
./clone_tool_ver2.sh
```

### `setup_wp_environment.sh` - Setup Docker environment
**Chức năng:**
- Tạo Docker network `wpnet`
- Tạo MySQL containers với cấu hình phù hợp
- Tạo WordPress containers với kết nối database
- Cài đặt WP-CLI

**Cách chạy:**
```bash
./setup_wp_environment.sh
```

### `setup_wordpress_sites.sh` - Setup WordPress sites
**Chức năng:**
- Cài đặt WordPress hoàn chỉnh cho cả 2 sites
- Tạo admin users
- Tạo sample content
- Tạo uploads folders

**Cách chạy:**
```bash
./setup_wordpress_sites.sh
```

## 📊 Kết quả mong đợi

### Sau khi chạy `setup_wp_environment.sh`:
```
🚀 Setting up WordPress environment...
📡 Creating Docker network...
Network wpnet already exists
🗄️ Creating source database container (wp-site6-db)...
[Container ID]
🗄️ Creating target database container (wp-sitetest-db)...
[Container ID]
⏳ Waiting for databases to start...
🌐 Creating source WordPress container (wp-site16)...
[Container ID]
🌐 Creating target WordPress container (wp-sitetest)...
[Container ID]
⏳ Waiting for WordPress to start...
🔧 Installing WP-CLI in target container...
✅ WordPress environment setup complete!
```

### Sau khi chạy `setup_wordpress_sites.sh`:
```
🚀 Setting up WordPress sites...
🔧 Installing WP-CLI in source container...
🔧 Installing WP-CLI in target container...
⏳ Waiting for WordPress to fully initialize...
🌐 Setting up source WordPress site...
Success: WordPress installed successfully.
🌐 Setting up target WordPress site...
Success: WordPress installed successfully.
📁 Creating uploads folders...
📝 Creating sample content...
Success: Created post 4.
Success: Created post 4.
✅ WordPress sites setup complete!
```

### Sau khi chạy `clone_tool_ver2.sh`:
```
🔄 Step 1: Dumping database from wp-site6-db...
✅ Dumped successfully to wp-temp.sql
🧹 Step 2: Replacing prefix and domain in dump...
✅ Replaced prefix (ffm_ ➝ jtest_) and domain (fulfillmentmmoha.com ➝ thedesignertotes.xyz)
❌ Step 3: Dropping old tables in target DB...
✅ Old tables dropped
📥 Step 4: Importing updated dump into wordpress_site_test...
👜 Step 5: Copying uploads folder...
✅ Copied uploads from wp-site16 to wp-sitetest
🔧 Step 6: Running WP-CLI search-replace for domain...
✅ Domain replaced using WP-CLI (serialize-safe)
🧹 Cleaning up...
✅ Removed wp-temp.sql
🎉 Done! wordpress_site_test is now a full clone of wordpress_site_6 with uploads and domain replaced.
```

## 🛠️ Troubleshooting

### Lỗi thường gặp:

1. **Container không tồn tại:**
   ```bash
   docker ps -a
   # Kiểm tra containers đang chạy
   ```

2. **Lỗi kết nối database:**
   ```bash
   docker logs wp-site6-db
   # Kiểm tra logs của database container
   ```

3. **Lỗi WP-CLI:**
   ```bash
   docker exec wp-sitetest wp --version --allow-root
   # Test WP-CLI trong container
   ```

### Cleanup:
```bash
# Dừng và xóa tất cả containers
docker stop $(docker ps -q) && docker rm $(docker ps -aq)

# Xóa network
docker network rm wpnet
```

## 📝 Lưu ý

- Scripts được thiết kế cho macOS/Linux
- Đảm bảo Docker đang chạy trước khi thực thi
- Các file tạm thời sẽ được tự động xóa sau khi hoàn thành
- Backup dữ liệu quan trọng trước khi chạy clone

## 🤝 Đóng góp

Nếu bạn muốn thêm tính năng hoặc sửa lỗi, vui lòng tạo issue hoặc pull request.

## 📄 License

MIT License - Xem file LICENSE để biết thêm chi tiết.