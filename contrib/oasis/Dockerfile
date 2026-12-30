# Build the fork's source, including the frontend, rather than installing Fava from PyPI.
FROM python:3.13-alpine@sha256:2dafa4c95926379dcc636436837cce19e084c7c42cf65f141e011529febca06e AS builder
ARG FAVA_VERSION=1.30.12
RUN apk add --no-cache nodejs npm build-base bison flex libxml2-dev libxslt-dev
WORKDIR /src
COPY frontend/package*.json ./frontend/
RUN npm ci --prefix frontend
COPY . .
RUN SETUPTOOLS_SCM_PRETEND_VERSION_FOR_FAVA="$FAVA_VERSION" \
    python -m pip install --no-cache-dir --prefix=/install . \
    beancount==3.2.3 beancount_reds_plugins==0.4.0

FROM python:3.13-alpine@sha256:2dafa4c95926379dcc636436837cce19e084c7c42cf65f141e011529febca06e
RUN apk add --no-cache libgcc libstdc++ libxml2 libxslt
COPY --from=builder /install /usr/local
ENV FAVA_HOST=0.0.0.0
EXPOSE 5000
CMD ["fava"]
