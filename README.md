# Android Rust dav1d Builder

This project provides a Docker-based build environment for cross-compiling Rust libraries for Android, including dav1d (AV1 decoder) as a static library for use in Rust projects.

## Overview

This tool uses a Docker container integrating Android NDK and dav1d to build Rust libraries for ARM64 and x86_64 architectures. The built libraries can be used as JNI libraries in Android apps.

## Prerequisites

- Docker installed
- Rust installed on the host machine (optional, available in container)

## Installation and Setup

1. Clone or download this repository.

2. Run the build script to create the Docker image:

   ```bash
   ./build.sh
   ```

   ### Build Options

   - `--ndk <ver>`: Android NDK version to use (default: r27d)
   - `--api <level>`: Android API level to target (default: 24)
   - `--dav1d <ver>`: dav1d version to use (default: 1.5.2)

   Example:
   ```bash
   ./build.sh --ndk r27d --api 24 --dav1d 1.5.2
   ```

## Usage

### 1. Project Preparation

Add dav1d as a dependency in your project's `Cargo.toml`:

```toml
[dependencies]
dav1d-sys = "0.x.x"
```

### 2. Build Execution

Launch the Docker container to build. Bind mount the root directory of your project to `/app`:

```bash
docker run -v $(pwd):/app avis-native-dev --arm --x86
```

#### Options

- `--arm`: Build for aarch64-linux-android (ARM64) target
- `--x86`: Build for x86_64-linux-android (x86_64) target

You can specify both targets to build for multiple architectures.

### 3. Output

Built libraries are output to the `android/app/src/main/jniLibs/` directory:
- `arm64-v8a/`: ARM64
- `x86_64/`: x86_64

## Project Structure

- `build.sh`: Docker image build script
- `Dockerfile`: Dockerfile for build environment (Rust dev container + Android NDK + dav1d)
- `entrypoint.sh`: Build execution script inside container

## Technical Details

- **Base Image**: Microsoft's Rust Dev Container (dev-bookworm)
- **Cross-compilation Tool**: cargo-ndk
- **Decoder**: dav1d (AV1 decoder)
- **Supported Architectures**: ARM64, x86_64
- **Library Format**: Dynamic library (.so)

## Troubleshooting

- If Docker image build fails: Check NDK and dav1d versions.
- Build errors: Ensure Rust project dependencies are correctly configured.

## Contributing

Please report bugs or request features via GitHub Issues. Pull requests are welcome.

## Related Projects

- [dav1d](https://code.videolan.org/videolan/dav1d) - AV1 decoder
- [cargo-ndk](https://github.com/bbqsrc/cargo-ndk) - Rust Android cross-compilation tool