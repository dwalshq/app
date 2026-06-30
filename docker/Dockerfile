# Base image for kdb-x (kdb+ 5.0)
#
# Build from myapp/docker/:
#   docker build -t kdb-base .
#
# Run with a base64-encoded license:
#   docker run --rm -e KDB_LICENSE_B64=$(base64 -w0 ~/.kx/kc.lic) kdb-base

FROM ubuntu:22.04

ENV QHOME=/opt/kdb
RUN mkdir -p ${QHOME}/mod

ENV PATH="${QHOME}:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends curl unzip ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Download q binary from KX portal
ARG KDB_VERSION=5.0.20260501
RUN curl -s --fail-with-body -D /dev/stderr -L \
         https://portal.dl.kx.com/assets/raw/kdb-x/kdb-x/${KDB_VERSION}/l64.zip \
         -o /tmp/l64.zip \
    && cd /tmp && unzip l64.zip \
    && mv l64/q ${QHOME}/q \
    && chmod +x ${QHOME}/q \
    && rm -rf /tmp/l64.zip /tmp/l64

# Install qmamba
ARG QMAMBA_VERSION=0.0.1-alpha
RUN curl -fsSL \
         https://github.com/KxSystems/qmamba/releases/download/${QMAMBA_VERSION}/qmamba-l64.zip \
         -o /tmp/qmamba.zip \
    && cd /tmp && unzip qmamba.zip \
    && cd qmamba && ./install.sh ${QHOME} \
    && cd /tmp && rm -rf qmamba.zip qmamba

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["q"]
