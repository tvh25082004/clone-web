# Source site
SOURCE_DB_CONTAINER="wp-site3-db"
SOURCE_DB_NAME="wordpress"
SOURCE_DB_USER="wordpress"
SOURCE_DB_PASS="wordpress"

# Target site
TARGET_DB_CONTAINER="wp-site7-db"
TARGET_DB_NAME="wordpress_site_7"
TARGET_DB_USER="wordpress"
TARGET_DB_PASS="wordpress"

# Prefix
SOURCE_PREFIX="fs_"
TARGET_PREFIX="lxb_"

# Domain
SOURCE_DOMAIN="thedesignertotes.com"
TARGET_DOMAIN="luxabag.com"

# Others
DOCKER_NETWORK="wpnet"
OUTPUT_FILE="wp-temp.sql"

echo "🔄 Step 1: Dumping database from $SOURCE_DB_CONTAINER..."
docker run --rm -i --network $DOCKER_NETWORK mysql:8 \
  sh -c "exec mysqldump --column-statistics=0 -h$SOURCE_DB_CONTAINER -u$SOURCE_DB_USER -p$SOURCE_DB_PASS $SOURCE_DB_NAME" > $OUTPUT_FILE

if [ $? -ne 0 ]; then
  echo "❌ Dump failed!"
  exit 1
fi
echo "✅ Dumped successfully to $OUTPUT_FILE"
