#!/bin/bash

set -e

DB_HOST="13.42.152.118"
DB_PORT="5432"
DB_NAME="testdb"
DB_USER="admin"
DB_PASS="admin123"

HDFS_DIR="/tmp/tfl_project_hadoop"

TABLES=(
"dim_networks_full_load"
"dim_lines_full_load"
"dim_stations_full_load"
"fact_station_lines_full_load"
"dim_date_full_load"
"fact_passenger_entry_exit_full_load"
)

hdfs dfs -mkdir -p ${HDFS_DIR}

for TABLE in "${TABLES[@]}"
do

echo "====================================="
echo "Importing ${TABLE}"
echo "====================================="

sqoop import \
--connect jdbc:postgresql://${DB_HOST}:${DB_PORT}/${DB_NAME} \
--username ${DB_USER} \
--password ${DB_PASS} \
--query "SELECT * FROM aparna.${TABLE} WHERE \$CONDITIONS" \
--target-dir ${HDFS_DIR}/${TABLE} \
--delete-target-dir \
--as-parquetfile \
-m 1

echo "${TABLE} imported successfully."

done

echo "====================================="
echo "All imports completed successfully."
echo "====================================="

hdfs dfs -ls ${HDFS_DIR}
