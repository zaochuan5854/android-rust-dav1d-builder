FROM mcr.microsoft.com/devcontainers/rust:dev-bookworm

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    curl unzip python3 python3-pip cmake meson ninja-build nasm clang pkg-config git build-essential \
    && rm -rf /var/lib/apt/lists/*

ARG NDK_VERSION="r27d"
ENV ANDROID_NDK_ROOT="/opt/android-ndk"
RUN curl -fL https://dl.google.com/android/repository/android-ndk-${NDK_VERSION}-linux.zip -o /tmp/ndk.zip \
    && unzip /tmp/ndk.zip -d /opt \
    && mv /opt/android-ndk-${NDK_VERSION} ${ANDROID_NDK_ROOT} \
    && rm /tmp/ndk.zip

ARG ANDROID_API="24"
ARG DAV1D_VERSION="1.5.2"

RUN cat <<'EOF' > /tmp/build_dav1d.sh
#!/bin/bash
set -e
NDK_PATH=$1
API_LEVEL=$2
DAV1D_VER=$3

build_arch() {
    ARCH=$1
    COMPILER_PREFIX=$2
    CPU_FAMILY=$3

    CROSS_FILE="/opt/cross_${ARCH}.txt"

    cat <<CROSS > $CROSS_FILE
[binaries]
c = '${NDK_PATH}/toolchains/llvm/prebuilt/linux-x86_64/bin/${COMPILER_PREFIX}${API_LEVEL}-clang'
cpp = '${NDK_PATH}/toolchains/llvm/prebuilt/linux-x86_64/bin/${COMPILER_PREFIX}${API_LEVEL}-clang++'
ar = '${NDK_PATH}/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ar'
strip = '${NDK_PATH}/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip'
pkgconfig = 'pkg-config'

[host_machine]
system = 'android'
cpu_family = '${CPU_FAMILY}'
cpu = '${CPU_FAMILY}'
endian = 'little'
CROSS

    cd /tmp/dav1d
    rm -rf builddir_${ARCH}
    meson setup builddir_${ARCH} --cross-file $CROSS_FILE --buildtype release --default-library static --prefix /opt/dav1d_${ARCH} --libdir lib
    ninja -C builddir_${ARCH} install
}

git clone --branch ${DAV1D_VER} --depth 1 https://code.videolan.org/videolan/dav1d.git /tmp/dav1d
cd /tmp/dav1d

build_arch "x86_64" "x86_64-linux-android" "x86_64"
build_arch "aarch64" "aarch64-linux-android" "aarch64"

rm -rf /tmp/dav1d /tmp/build_dav1d.sh
EOF

RUN chmod +x /tmp/build_dav1d.sh && /tmp/build_dav1d.sh ${ANDROID_NDK_ROOT} ${ANDROID_API} ${DAV1D_VERSION}

ENV PKG_CONFIG_PATH_x86_64_linux_android="/opt/dav1d_x86_64/lib/pkgconfig"
ENV PKG_CONFIG_PATH_aarch64_linux_android="/opt/dav1d_aarch64/lib/pkgconfig"
ENV PKG_CONFIG_ALLOW_CROSS="1"

RUN cargo install cargo-ndk
RUN rustup target add aarch64-linux-android x86_64-linux-android

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /app
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
