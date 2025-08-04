FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Install required packages
RUN apt-get update -o Acquire::Retries=5 && \
    apt-get install -y --no-install-recommends \
        build-essential \
        clang \
        flex \
        g++ \
        gawk \
        gcc-multilib \
        gettext \
        git \
        libncurses5-dev \
        libssl-dev \
        python3 \
        python3-dev \
        python3-venv \
        python3-pip \
        rsync \
        unzip \
        zlib1g-dev \
        file \
        wget \
        ccache \
        xsltproc \
        swig \
        libelf-dev \
        ca-certificates \
        curl \
        sudo \
        vim && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# 2. Tạo user non-root
RUN useradd -ms /bin/bash builder && \
    echo "builder ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers

USER builder
WORKDIR /home/builder

# 3. Clone OpenWRT
RUN git clone --depth=1 --branch v23.05.3 https://github.com/openwrt/openwrt.git

WORKDIR /home/builder/openwrt

# 5. Bỏ các feed có thể lỗi (luci, telephony, routing, video)
RUN sed -i '/telephony/d' feeds.conf.default && \
    sed -i '/routing/d' feeds.conf.default && \
    sed -i '/video/d' feeds.conf.default && \
    sed -i '/luci/d' feeds.conf.default

# 4. Copy custom package check_python
COPY --chown=builder:builder check_python/ /home/builder/openwrt/package/check_python/

# 6. Cập nhật & cài feed
RUN /home/builder/openwrt/scripts/feeds update -a && /home/builder/openwrt/scripts/feeds install -a

# 7. Cấu hình tự động cho BeagleBone Black và bật gói
COPY --chown=builder:builder .config /home/builder/openwrt/.config 
COPY --chown=builder:builder custom_package /home/builder/openwrt/package/custom_package
COPY --chown=builder:builder check_python.c /home/builder/custom_package/check_python/src/check_python.c

RUN cd /home/builder/openwrt && \
    make defconfig && make -j1 V=s
