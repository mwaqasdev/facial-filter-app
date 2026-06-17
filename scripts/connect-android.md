# Connect Samsung Galaxy A07

## On your phone (one-time setup)

1. **Settings → About phone → Software information**
2. Tap **Build number** 7 times → enter PIN → Developer mode enabled
3. **Settings → Developer options** (under System or bottom of Settings)
4. Turn on **USB debugging**
5. Optional: turn on **Install via USB** (if shown on Samsung)

## Connect to PC

1. Use a **data-capable USB cable** (not charge-only)
2. Plug phone into PC
3. On phone, when prompted **"Allow USB debugging?"** → tap **Allow** → check **Always allow from this computer**

## Verify on PC

```powershell
adb devices
```

You should see something like:
```
R58N....    device
```

## Install & run app

```powershell
cd C:\CodeLab\dev-projects\project-dip
adb install -r build\app\outputs\flutter-apk\app-debug.apk
flutter run
```

If `adb devices` shows **unauthorized**, unplug, revoke USB debugging authorizations on phone (Developer options), replug, and Allow again.

If no device appears, install [Samsung USB Driver](https://developer.samsung.com/android-usb-driver).
