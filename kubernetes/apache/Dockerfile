FROM docker2-apache:latest
COPY php-proxy.conf /usr/local/apache2/conf/extra/php-proxy.conf
COPY web/ /usr/local/apache2/htdocs/
RUN chmod -R a+rX /usr/local/apache2/htdocs
