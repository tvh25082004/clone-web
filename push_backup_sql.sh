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

echo "🧹 Step 2: Replacing prefix and domain in dump..."
sed -i "s/\`${SOURCE_PREFIX}/\`${TARGET_PREFIX}/g" $OUTPUT_FILE
sed -i "s/${SOURCE_PREFIX}/${TARGET_PREFIX}/g" $OUTPUT_FILE
sed -i "s|${SOURCE_DOMAIN}|${TARGET_DOMAIN}|g" $OUTPUT_FILE
echo "✅ Replaced prefix ($SOURCE_PREFIX ➝ $TARGET_PREFIX) and domain ($SOURCE_DOMAIN ➝ $TARGET_DOMAIN)"

echo "❌ Step 3: Dropping old tables in target DB..."
TABLES=$(docker exec -i $TARGET_DB_CONTAINER \
  mariadb -u$TARGET_DB_USER -p$TARGET_DB_PASS -Nse "SHOW TABLES LIKE '${TARGET_PREFIX}%';" $TARGET_DB_NAME)

for TABLE in $TABLES; do
  echo "  - Dropping $TABLE"
  docker exec -i $TARGET_DB_CONTAINER \
    mariadb -u$TARGET_DB_USER -p$TARGET_DB_PASS -e "DROP TABLE IF EXISTS \`$TABLE\`;" $TARGET_DB_NAME
done
echo "✅ Old tables dropped"

echo "📥 Step 4: Importing updated dump into $TARGET_DB_NAME..."
docker run --rm -i --network $DOCKER_NETWORK mysql:8 \
  sh -c "exec mysql -h$TARGET_DB_CONTAINER -u$TARGET_DB_USER -p$TARGET_DB_PASS $TARGET_DB_NAME" < $OUTPUT_FILE

if [ $? -ne 0 ]; then
  echo "❌ Import failed"
  rm -f $OUTPUT_FILE
  exit 1
fi

echo "🧹 Cleaning up..."
rm -f $OUTPUT_FILE && echo "✅ Removed $OUTPUT_FILE"

echo "🎉 Done! $TARGET_DB_NAME is now a clone of $SOURCE_DB_NAME with updated prefix and domain"
