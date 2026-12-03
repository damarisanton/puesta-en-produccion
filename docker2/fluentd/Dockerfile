FROM fluent/fluentd:v1.16-debian-1
USER root
RUN gem install elasticsearch -v 8.13.0 --no-document \
    && gem install fluent-plugin-elasticsearch --no-document \
    && (gem uninstall elasticsearch elasticsearch-api -v ">= 9" -a -I -x || true)
USER fluent
COPY fluent.conf /fluentd/etc/fluent.conf
