#!/bin/bash
set -e

show_help() {
    echo "Usage: entrypoint.sh [OPTIONS]"
    echo ""
    echo "Build Rust library for Android using cargo-ndk. You can specify one or both targets (ARM64 and x86_64)."
    echo ""
    echo "Options:"
    echo "  --arm                 for aarch64-linux-android (ARM64)"
    echo "  --x86                 for x86_64-linux-android (x86_64)"
    echo "  -h, --help            show this help message and exit"
    echo ""
    echo "Example:"
    echo "  entrypoint.sh --arm --x86 --ndkversion r27d"
}

TARGETS=""

while [[ "$#" -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        --arm) 
            TARGETS="$TARGETS -t aarch64-linux-android"
            shift 
            ;;
        --x86) 
            TARGETS="$TARGETS -t x86_64-linux-android"
            shift 
            ;;
        *) 
            echo "Error: Unknown parameter passed: $1"
            echo "Try 'entrypoint.sh --help' for more information."
            exit 1 
            ;;
    esac
done


if [ -z "$TARGETS" ]; then
    echo "Error: No targets specified. Please specify either --arm or --x86."
    echo "Try 'entrypoint.sh --help' for more information."
    exit 1
fi

echo "🚀 Build started: Targets -> $TARGETS"

cargo ndk $TARGETS -o ../android/app/src/main/jniLibs build --release
