# Motel & Market 3D

A combined Godot 4 management prototype with motel, supermarket, bank, and fuel-station systems.

## Included systems

- First-person 3D movement and mouse look
- Motel room check-in, checkout, occupancy, and cleaning
- Supermarket checkout, stock purchasing, and customer sales
- Bank deposits and withdrawals
- Fuel sales and fuel tanker restocking
- Reputation, cash, time, day, and local save progression
- Browser-friendly `E` action and on-screen interaction controls

## Android

The project includes touch movement, touch camera look, a mobile interaction button, landscape orientation, and Android export settings.

Build a debug APK:

```bash
mkdir -p build/android
tools/Godot_v4.3-stable_linux.x86_64 --headless --export-debug "Android" build/android/motel-market.apk
```

## Run

```bash
tools/Godot_v4.3-stable_linux.x86_64 --editor
```

## Web export

```bash
mkdir -p build/web
tools/Godot_v4.3-stable_linux.x86_64 --headless --export-release "Web" build/web/index.html
python3 -m http.server 8080 -d build/web
```
