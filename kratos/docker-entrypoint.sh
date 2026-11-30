#!/bin/sh
set -eu

envsubst < /etc/config/kratos/kratos.yml.template > /etc/config/kratos/kratos.yml

kratos -c /etc/config/kratos/kratos.yml migrate sql -e --yes
exec kratos -c /etc/config/kratos/kratos.yml serve
