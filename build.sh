#!/bin/bash

NDK_VER="r27d"
ANDROID_API="24"
DAV1D_VER="1.5.2"

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --ndk)   NDK_VER="$2";   shift 2 ;;
        --api)   ANDROID_API="$2"; shift 2 ;;
        --dav1d) DAV1D_VER="$2";   shift 2 ;;
        -h|--help)
            echo "Usage: ./build.sh [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --ndk <ver>    Android NDK version to use (default: r27d)"
            echo "  --dav1d <ver>  dav1d version to use (default: 1.5.2)"
            echo "  --api <level>  Android API level to use (default: 24)"
            exit 0 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

# --- 実行 ---
docker build \
    --build-arg NDK_VERSION="${NDK_VER}" \
    --build-arg ANDROID_API="${ANDROID_API}" \
    --build-arg DAV1D_VERSION="${DAV1D_VER}" \
    -t avis-native-dev .
