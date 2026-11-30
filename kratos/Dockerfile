FROM oryd/kratos:v26.2.0 AS source

FROM alpine:3.20
RUN apk add --no-cache ca-certificates gettext
COPY --from=source /usr/bin/kratos /usr/bin/kratos
COPY kratos.railway.yml /etc/config/kratos/kratos.yml.template
COPY identity.schema.json /etc/config/kratos/identity.schema.json
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

EXPOSE 4433 4434

ENTRYPOINT ["/docker-entrypoint.sh"]
