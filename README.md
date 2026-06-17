# Facial Filter App

Semester 6 **Digital Image Processing (DIP)** project — a Flutter Android app that applies classical image filters with interactive controls, histogram visualization, and academic clarity.

## Quick Start

**Prerequisites installed on this machine:**
- Flutter 3.44.2 at `%USERPROFILE%\flutter`
- Android SDK 36 at `%LOCALAPPDATA%\Android\Sdk`
- Java JDK 17

**One-time setup (adds Flutter/Android to your user PATH):**

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
```

**Run the app:**

```powershell
cd C:\CodeLab\dev-projects\project-dip
flutter pub get

# Web (fastest — works now)
flutter run -d chrome

# Android phone (enable USB debugging, connect via USB)
flutter run

# Install pre-built debug APK
adb install build\app\outputs\flutter-apk\app-debug.apk
```

**Debug APK (already built):** `build\app\outputs\flutter-apk\app-debug.apk`

> **Windows note:** Enable **Developer Mode** (`Settings → Privacy & security → For developers`) so Flutter can create plugin symlinks for Android builds.

## Features

| Feature | DIP Concept | Implementation |
|---------|-------------|----------------|
| Negative / Invert | Point processing | `s = 255 - r` per channel |
| Brightness slider | Linear transformation | `s = r + β` |
| Ghosting / Motion blur | Temporal averaging | Average last N camera frames |
| Sketch | Spatial pipeline | Grayscale → invert → Gaussian blur → color dodge |
| Blur background | Kernel convolution + masking | Gaussian blur outside elliptical mask |
| Noise reduction | Smoothing / low-pass | Box filter (mean convolution) |
| Regional mask | Masking | Apply transform inside/outside ellipse |
| Histogram overlay | Histogram analysis | 256-bin luminance distribution |
| Developer mode | Parameter tuning | Grayscale weights, kernel size, mask center |
| Filter stack | Sequential pipeline | Multiple filters applied in order |
| Before/After | Visual comparison | Draggable split view |
| Save & Share | Export | PNG to app documents + system share sheet |

## Project Structure

```
lib/
├── main.dart                 # Entry point
├── app.dart                  # Theme & MaterialApp
├── models/                   # FilterId, FilterParams, FilterStackItem
├── services/
│   ├── image_processor.dart  # All DIP filters + FilterRegistry
│   ├── histogram_service.dart
│   └── export_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── editor_screen.dart    # Filter stack + sliders + export
│   └── ghosting_camera_screen.dart
└── widgets/                  # Histogram, before/after, controls
```

## Demo Flow (Viva / Presentation)

1. **Home** → pick gallery photo of a face.
2. **Filter stack** → add Brightness (+20) → Sketch → Blur Background.
3. Toggle **histogram** — explain luminance distribution shift after sketch.
4. Enable **Before/After** — drag split slider.
5. Open **Developer mode** — adjust grayscale weights (0.299, 0.587, 0.114).
6. **Save & Share** filtered output.
7. **Ghosting mode** — move hand/head slowly; increase frame count N to show motion trail.

## Performance Notes

- Preview images are downscaled to max 1280px longest side.
- Filter processing runs in a **background isolate** (`compute`) to keep UI responsive.
- FPS counter shows processing latency (not camera native FPS).
- For faster preview: reduce blur radius or stack depth.

## Academic Alignment (50 Marks)

- Every filter maps to a syllabus topic (point, linear, spatial, temporal, histogram).
- No ML/AI segmentation — background blur uses **elliptical mask** (explain as manual ROI).
- Code is modular: each filter implements `DipFilter` with a `description` string for documentation.

## Next Steps (Optional Enhancements)

- Custom drawable mask (finger paint region)
- Median filter for salt-and-pepper noise
- RGB channel histograms (separate R/G/B plots)
- Report PDF auto-export with filter formulas

## Dependencies

- `image` — pixel-level processing
- `image_picker` — gallery/camera import
- `camera` — live ghosting mode
- `share_plus` / `path_provider` — export
