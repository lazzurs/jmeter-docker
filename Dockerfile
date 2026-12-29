# syntax=docker/dockerfile:1
#
# Apache JMeter image, parameterized by JMETER_VERSION.
#
#   docker build --build-arg JMETER_VERSION=5.6.3 -t lazzurs/jmeter:5.6.3 .
#
FROM eclipse-temurin:25-jre

ARG JMETER_VERSION=5.6.3

LABEL org.opencontainers.image.title="Apache JMeter" \
      org.opencontainers.image.description="Docker image for running Apache JMeter load tests from the CLI" \
      org.opencontainers.image.authors="Rob Lazzurs <rob@lazzurs.org>" \
      org.opencontainers.image.source="https://github.com/lazzurs/jmeter-docker" \
      org.opencontainers.image.url="https://github.com/lazzurs/jmeter-docker" \
      org.opencontainers.image.documentation="https://jmeter.apache.org/" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.version="${JMETER_VERSION}"

# wget + CA certificates are needed to fetch the release archive over HTTPS
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates wget \
    && rm -rf /var/lib/apt/lists/*

# Dedicated non-root user and a writable working directory for test files
RUN useradd --create-home --shell /bin/bash jmeter \
    && mkdir -p /opt /work \
    && chown -R jmeter:jmeter /opt /work

ENV JMETER_VERSION=${JMETER_VERSION}
ENV JMETER_HOME=/opt/apache-jmeter-${JMETER_VERSION}
ENV PATH=${JMETER_HOME}/bin:${PATH}

USER jmeter
WORKDIR /work

# Download the release from the Apache archive, verify its SHA-512 checksum,
# unpack it into /opt and smoke-test the installation.
RUN set -eux; \
    cd /tmp; \
    wget -q "https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-${JMETER_VERSION}.tgz"; \
    wget -q "https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-${JMETER_VERSION}.tgz.sha512"; \
    sha512sum -c "apache-jmeter-${JMETER_VERSION}.tgz.sha512"; \
    tar -xzf "apache-jmeter-${JMETER_VERSION}.tgz" -C /opt; \
    rm -f "apache-jmeter-${JMETER_VERSION}.tgz" "apache-jmeter-${JMETER_VERSION}.tgz.sha512" jmeter.log; \
    jmeter --version

CMD ["jmeter"]
