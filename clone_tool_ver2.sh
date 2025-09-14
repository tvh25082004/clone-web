#!/bin/bash

# Source site - Real WordPress site
SOURCE_DB_CONTAINER="wp-real-source-db"
SOURCE_WEB_CONTAINER="wp-real-source"
SOURCE_DB_NAME="wordpress_real_source"
SOURCE_DB_USER="wordpress"
SOURCE_DB_PASS="wordpress"

# Target site - Clone target
TARGET_DB_CONTAINER="wp-real-target-db"
TARGET_WEB_CONTAINER="wp-real-target"
TARGET_DB_NAME="wordpress_real_target"
TARGET_DB_USER="wordpress"
TARGET_DB_PASS="wordpress"

# Prefix
SOURCE_PREFIX="wp_"
TARGET_PREFIX="real_"

# Domain - Sử dụng domain thật để test
SOURCE_DOMAIN="mycompany.com"
TARGET_DOMAIN="mycompany-staging.com"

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

echo "🧹 Step 2: Replacing prefix and domain in dump..."
sed "s/\`${SOURCE_PREFIX}/\`${TARGET_PREFIX}/g" $OUTPUT_FILE > temp_file && mv temp_file $OUTPUT_FILE
sed "s/${SOURCE_PREFIX}/${TARGET_PREFIX}/g" $OUTPUT_FILE > temp_file && mv temp_file $OUTPUT_FILE
sed "s|${SOURCE_DOMAIN}|${TARGET_DOMAIN}|g" $OUTPUT_FILE > temp_file && mv temp_file $OUTPUT_FILE
echo "✅ Replaced prefix ($SOURCE_PREFIX ➝ $TARGET_PREFIX) and domain ($SOURCE_DOMAIN ➝ $TARGET_DOMAIN)"

echo "❌ Step 3: Dropping old tables in target DB..."
TABLES=$(docker exec -i $TARGET_DB_CONTAINER \
  mysql -u$TARGET_DB_USER -p$TARGET_DB_PASS -Nse "SHOW TABLES LIKE '${TARGET_PREFIX}%';" $TARGET_DB_NAME)

for TABLE in $TABLES; do
  echo "  - Dropping $TABLE"
  docker exec -i $TARGET_DB_CONTAINER \
    mysql -u$TARGET_DB_USER -p$TARGET_DB_PASS -e "DROP TABLE IF EXISTS \`$TABLE\`;" $TARGET_DB_NAME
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

echo "👜 Step 5: Copying uploads folder..."
docker exec $SOURCE_WEB_CONTAINER tar -C /var/www/html/wp-content -cf - uploads | \
  docker exec -i $TARGET_WEB_CONTAINER tar -C /var/www/html/wp-content -xf -

echo "✅ Copied uploads from $SOURCE_WEB_CONTAINER to $TARGET_WEB_CONTAINER"

echo "🔧 Step 6: Running WP-CLI search-replace for domain..."
docker exec -i $TARGET_WEB_CONTAINER wp search-replace "https://${SOURCE_DOMAIN}" "https://${TARGET_DOMAIN}" \
  --skip-columns=guid --precise --recurse-objects --all-tables --allow-root

echo "✅ Domain replaced using WP-CLI (serialize-safe)"

echo "🧹 Cleaning up..."
rm -f $OUTPUT_FILE && echo "✅ Removed $OUTPUT_FILE"

echo "🎉 Done! $TARGET_DB_NAME is now a full clone of $SOURCE_DB_NAME with uploads and domain replaced."

