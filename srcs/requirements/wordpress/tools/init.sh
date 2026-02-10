#!/bin/sh

# Make PHP-FPM listen on TCP and allow env vars
sed -i 's|^listen = .*|listen = 9000|' /etc/php/7.4/fpm/pool.d/www.conf
sed -i 's/^;clear_env = no/clear_env = no/' /etc/php/7.4/fpm/pool.d/www.conf

# Install WordPress only once
if [ ! -f /var/www/html/wp-config.php ]; then
    #echo "Downloading WordPress..."
    curl -o /tmp/wordpress.tar.gz https://wordpress.org/latest.tar.gz

    #echo "Extracting WordPress..."
    tar -xzf /tmp/wordpress.tar.gz -C /tmp

    #echo "Installing WordPress files..."
    rm -rf /var/www/html/*
    cp -r /tmp/wordpress/. /var/www/html/

    rm -rf /tmp/wordpress /tmp/wordpress.tar.gz

    #echo "Creating wp-config.php..."
	cat <<EOF > /var/www/html/wp-config.php
	<?php
	define('DB_NAME', '${WP_DB_NAME}');
	define('DB_USER', '${WP_DB_USER}');
	define('DB_PASSWORD', '${WP_DB_PASSWORD}');
	define('DB_HOST', '${WP_DB_HOST}:3306');

	\$table_prefix = 'wp_';

	define('WP_DEBUG', false);

	if (!defined('ABSPATH')) {
	    define('ABSPATH', __DIR__ . '/');
	}

	require_once ABSPATH . 'wp-settings.php';
EOF


    chown -R www-data:www-data /var/www/html
fi

mkdir -p /run/php
exec php-fpm7.4 -F

