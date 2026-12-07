# The build environment: every tool the Android build needs, at a fixed version.
# Android's build tools exist for Linux only on x86-64, so the image is built
# and run as linux/amd64 on every host. The base image brings Java 21 on
# Ubuntu 24.04; on a newer Ubuntu, tar fails where an ARM host emulates x86-64.
# The Android packages are the ones this Flutter version builds with; a build
# that misses one downloads it again on every run.
FROM eclipse-temurin:21-jdk-noble@sha256:43151467884a80872f6b3683c08969a8d07188ce3d0c357da52bb7e931c350c1

ARG FLUTTER_VERSION=3.50.2
ARG ANDROID_CMDLINE_TOOLS=13114758

RUN apt-get update \
    && apt-get install -y --no-install-recommends git unzip xz-utils zip \
    && rm -rf /var/lib/apt/lists/*

ENV ANDROID_HOME=/opt/android-sdk \
    FLUTTER_HOME=/opt/flutter \
    PUB_CACHE=/cache/pub \
    GRADLE_USER_HOME=/cache/gradle
ENV PATH=$FLUTTER_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

RUN curl -fsSL -o /tmp/tools.zip \
      https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMDLINE_TOOLS}_latest.zip \
    && mkdir -p $ANDROID_HOME/cmdline-tools \
    && unzip -q /tmp/tools.zip -d $ANDROID_HOME/cmdline-tools \
    && mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest \
    && rm /tmp/tools.zip \
    && yes | sdkmanager --licenses > /dev/null \
    && sdkmanager platform-tools "platforms;android-36" "build-tools;36.0.0" \
         "ndk;28.2.13676358" > /dev/null

RUN git clone --depth 1 --branch $FLUTTER_VERSION https://github.com/flutter/flutter.git $FLUTTER_HOME \
    && git config --system --add safe.directory '*'

# A step of its own, so a broken download does not repeat the clone.
RUN flutter config --no-analytics --no-cli-animations \
    && flutter precache --android

WORKDIR /work
