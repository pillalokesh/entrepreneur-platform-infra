FROM jenkins/inbound-agent:trixie-jdk21

ARG TERRAFORM_VERSION=1.17.3
ARG WRANGLER_VERSION=4.171.0

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip \
    && curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && curl -fsSLo /tmp/terraform.zip "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" \
    && unzip /tmp/terraform.zip -d /usr/local/bin \
    && rm /tmp/terraform.zip \
    && npm install --global "wrangler@${WRANGLER_VERSION}" \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
USER jenkins
