FROM httpd:2.4

RUN sed -i \
      -e 's/^#LoadModule proxy_module/LoadModule proxy_module/' \
      -e 's/^#LoadModule proxy_fcgi_module/LoadModule proxy_fcgi_module/' \
      /usr/local/apache2/conf/httpd.conf \
    && echo "Include conf/extra/php-proxy.conf" >> /usr/local/apache2/conf/httpd.conf

COPY php-proxy.conf /usr/local/apache2/conf/extra/php-proxy.conf

COPY web/ /usr/local/apache2/htdocs/
