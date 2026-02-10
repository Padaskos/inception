#!/bin/sh

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Start MariaDB temporarily
service mariadb start

# Init DB only on first run
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
	mysql <<EOF
CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
FLUSH PRIVILEGES;
EOF
fi

# Stop temp daemon cleanly
mysqladmin shutdown

# Start MariaDB in foreground (PID 1)
exec mysqld --user=mysql

