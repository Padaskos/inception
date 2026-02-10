FROM debian:bullseye

RUN apt-get update && apt-get install -y \
    php php-fpm php-mysql curl mariadb-client \
    && rm -rf /var/lib/apt/lists/*

COPY tools/init.sh /init.sh
RUN chmod +x /init.sh

EXPOSE 9000

ENTRYPOINT ["/init.sh"]

