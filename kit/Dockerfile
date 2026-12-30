FROM ruby:4.0.10-alpine AS ruby
FROM python:3.14-alpine AS python
FROM mcr.microsoft.com/dotnet/runtime:11.0-alpine
COPY --from=python /usr/local /usr/local
COPY --from=python /usr/lib /tmp/pylib
RUN cp -an /tmp/pylib/. /usr/lib/ && rm -r /tmp/pylib
COPY --from=ruby /usr/local /usr/local
COPY --from=ruby /usr/lib /tmp/rlib
RUN cp -an /tmp/rlib/. /usr/lib/ && rm -r /tmp/rlib
RUN apk add --no-cache clang22 make gcc g++ musl-dev linux-headers xz patch tcl pkgconf procps-ng file yaml libstdc++ git openssl-dev libpq-dev mariadb-connector-c-dev snappy-dev
RUN cat /etc/alpine-release; uname -m; ruby -v; clang --version; ruby -ropenssl -ryaml -rzlib -e 'p 1'
