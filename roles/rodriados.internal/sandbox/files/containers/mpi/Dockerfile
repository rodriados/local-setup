FROM nvidia/cuda:12.9.2-devel-ubuntu24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update
RUN apt-get install -y --no-install-recommends build-essential ca-certificates curl libnuma-dev pkg-config

ARG BUILDJOBS

COPY --chmod=755 scripts/install-mpi.sh /tmp/mpi/scripts/install-mpi.sh
COPY --from=versionfile /ucx /openmpi /tmp/mpi/versionfile/
RUN /tmp/mpi/scripts/install-mpi.sh

FROM nvidia/cuda:12.9.2-runtime-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update
RUN apt-get install -y --no-install-recommends gcc g++ libc6-dev libnuma1 make

COPY --from=builder /opt/ucx /opt/ucx
COPY --from=builder /opt/openmpi /opt/openmpi
COPY --from=builder /usr/local/cuda/include/ /usr/local/cuda/include/

COPY --chmod=644 files/openmpi.sh /etc/profile.d/openmpi.sh
COPY --chmod=644 files/openmpi.conf /etc/ld.so.conf.d/openmpi.conf
RUN ldconfig

COPY --chmod=755 scripts/link-cuda.sh /tmp/mpi/scripts/link-cuda.sh
RUN /tmp/mpi/scripts/link-cuda.sh

RUN echo '[ -f /etc/profile.d/openmpi.sh ] && . /etc/profile.d/openmpi.sh' >> /etc/bash.bashrc

ENV PATH="/opt/openmpi/bin:/opt/ucx/bin:${PATH}"
ENV LD_LIBRARY_PATH="/opt/openmpi/lib:/opt/ucx/lib:${LD_LIBRARY_PATH:-}"
