# Local replacement for the GitHub Actions runner (Actions has no quota): ubuntu-22.04 amd64 + JDK 17.
FROM --platform=linux/amd64 ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      sudo git curl wget ca-certificates unzip zip xz-utils file build-essential autoconf automake libtool pkg-config \
      ninja-build nasm python3 python3-pip python3-setuptools cmake openjdk-17-jdk-headless gperf && \
    pip3 install meson==1.2.3 jsonschema jinja2 && rm -rf /var/lib/apt/lists/*
WORKDIR /src/buildscripts
