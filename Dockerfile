FROM ghcr.io/cirruslabs/flutter:stable AS builder
WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build apk --release \
    --dart-define=WS_URL=${WS_URL:-ws://10.0.2.2:8000/ws/detect}

FROM scratch AS export
COPY --from=builder \
  /app/build/app/outputs/flutter-apk/app-release.apk \
  /output/human-detector.apk
