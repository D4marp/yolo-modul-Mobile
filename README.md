# YOLO Human Detector — Mobile (Flutter)

## Menjalankan di Emulator / Device

1. Salin env:
   ```bash
   cp .env.example .env
   # Edit WS_URL sesuai IP backend
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Jalankan:
   ```bash
   flutter run
   ```

## Build APK via Docker

```bash
docker build \
  --build-arg WS_URL=ws://192.168.1.10:8000/ws/detect \
  --output type=local,dest=./output \
  .
# APK tersedia di ./output/human-detector.apk
```

## Catatan ENV

| Skenario         | WS_URL                                  |
|------------------|-----------------------------------------|
| Android emulator | ws://10.0.2.2:8000/ws/detect            |
| iOS simulator    | ws://localhost:8000/ws/detect           |
| Device fisik     | ws://192.168.1.X:8000/ws/detect         |
