FROM ubuntu:22.04

# Установка зависимостей
RUN apt-get update && apt-get install -y \
    curl unzip git openjdk-17-jdk-headless lib32stdc++6 lib32z1 libglu1-mesa \
    wget zip python3.11 python3.11-venv python3.11-dev python3-pip build-essential bash \
    libssl-dev libffi-dev zlib1g-dev && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y wget gpg
RUN wget -qO- https://dl-ssl.google.com/linux/linux_signing_key.pub | gpg --dearmor > /usr/share/keyrings/dart.gpg
RUN sh -c 'echo "deb [signed-by=/usr/share/keyrings/dart.gpg] https://storage.googleapis.com/download.dartlang.org/linux/debian stable main" > /etc/apt/sources.list.d/dart_stable.list'
RUN apt-get update && apt-get install -y dart
ENV PATH="$PATH:/usr/lib/dart/bin"

ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV PATH="$JAVA_HOME/bin:$PATH"

# Создание пользователя flutter
RUN useradd -m -s /bin/bash flutter
USER flutter
WORKDIR /workspace

# Переменные окружения
ENV FLUTTER_HOME=/home/flutter/flutter
ENV PATH="$FLUTTER_HOME/bin:$PATH"
ENV ANDROID_SDK_ROOT=/home/flutter/android-sdk
ENV PATH="$ANDROID_SDK_ROOT/cmdline-tools/cmdline-tools/bin:$ANDROID_SDK_ROOT/platform-tools:$PATH"

ENV PATH="/home/flutter/.local/bin:$PATH"

ENV TMPDIR=/tmp
ENV USE_COPY_LINKS=1

# Установка Flutter из tar (копировать заранее)
#ARG FLUTTER_TAR=flutter_3.29.2.tar.xz
RUN mkdir -p $FLUTTER_HOME
#COPY docker-data/$FLUTTER_TAR /tmp/$FLUTTER_TAR
#RUN tar -xJf /tmp/$FLUTTER_TAR -C /home/flutter/ && mv /home/flutter/flutter /home/flutter/flutter-3.29.2 && ln -s \
#    /home/flutter/flutter-3.29.2 $FLUTTER_HOME

# Android SDK
#RUN mkdir -p $ANDROID_SDK_ROOT/cmdline-tools
#RUN curl -L https://dl.google.com/android/repository/commandlinetools-linux-9477386_latest.zip -o /tmp/cmdline-tools \
#    .zip && \
#    unzip /tmp/cmdline-tools.zip -d $ANDROID_SDK_ROOT/cmdline-tools && rm /tmp/cmdline-tools.zip

RUN yes | sdkmanager --licenses || true

# Python + Flet
RUN python3 -m pip install --upgrade pip setuptools wheel
RUN python3 -m pip install flet pyinstaller==6.15.0


# Копирование проекта
COPY --chown=flutter:flutter . /workspace

# Проверка Flutter
#RUN flutter doctor -v


CMD ["flet", "build", "apk", "--flutter", "/home/flutter/flutter/bin/flutter"]
