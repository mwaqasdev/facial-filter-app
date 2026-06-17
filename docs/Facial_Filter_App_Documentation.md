# FACIAL FILTER APP

## Real-Time Facial Filters Using Classical Digital Image Processing

### Project Documentation

---

**Submitted By:**  
**Muhammad Waqas**
**Roll No:** BCS-F23-E42  
**Class:** BSCS 6th (Self)  
**Supervised By:** Sir Shahzeb Iqbal  
**Department:** Computer Science  
**University of Mianwali**

---

# Chapter 1 — INTRODUCTION

## 1.1 Introduction

Digital Image Processing (DIP) refers to the use of computer algorithms to manipulate digital images at the pixel level — altering intensities, applying neighbourhood operations, analysing statistical distributions, and combining frames over time. In academic computer science curricula, DIP is typically taught in the 6th semester of the BSCS programme, covering foundational topics such as point processing, linear transformations, spatial filtering, convolution, histogram analysis, and temporal averaging.

Traditional learning of these concepts is often limited to MATLAB or Python scripts run on static images in a desktop environment. Students rarely experience how classical DIP operations behave interactively on a mobile device with a live camera feed. Meanwhile, commercial filter applications (Snapchat, Instagram, TikTok) use proprietary or AI-based pipelines that hide the underlying mathematics from the user.

**Facial Filter App** is a Flutter-based Android mobile application developed as a Semester 6 DIP project. It applies **seven classical image processing filters** to facial photographs and live camera feeds — with no machine learning, no neural networks, and no cloud dependency. Every filter is implemented from first principles in Dart, mapped explicitly to a syllabus DIP concept, and exposed through interactive sliders, histogram visualisation, and a before/after comparison view.

The application is designed to serve as both a **functional demo tool** for viva presentation and an **educational reference** where each filter's formula is documented in code and can be explained line-by-line to examiners.

## 1.2 Project Overview

Facial Filter App combines classical pixel-level image processing with a modern Flutter mobile interface to deliver real-time facial filter effects with full academic transparency. The system features:

- **Seven DIP Filters:** Negative (Invert), Brightness, Sketch, Blur Background, Noise Reduction, Regional Mask, and Ghosting (Motion Trail)
- **Gallery Editor Module** with multi-filter stacking, parameter sliders, histogram overlay, before/after split view, and developer mode
- **Live Camera Module** for real-time single-filter preview using camera image stream processing
- **Ghosting Mode** for temporal frame averaging and motion trail effects
- **Histogram Analysis** with 256-bin luminance distribution overlay
- **Developer Mode** exposing grayscale weights (R, G, B coefficients) and kernel parameters
- **Gallery Export** saving processed PNG images directly to the device photo gallery

## 1.3 Problem Statement

Students studying Digital Image Processing need practical tools that demonstrate syllabus concepts interactively. Existing solutions fall into two categories, both inadequate for academic DIP education:

1. **Desktop scripting tools (MATLAB, OpenCV-Python):** Powerful but not mobile-native, lack live camera integration, and do not provide an intuitive UI for non-programmers or viva demonstrations.

2. **Commercial mobile filter apps:** Provide impressive visual effects but use black-box AI/ML pipelines (face segmentation, style transfer) that cannot be mapped to classical DIP syllabus topics such as point processing or box convolution.

Furthermore, implementing live camera filters on Android devices presents engineering challenges — YUV colour space conversion, sensor orientation correction, preview aspect ratio preservation, and real-time performance on mid-range hardware — that are themselves valuable learning outcomes for a DIP project.

Facial Filter App directly addresses these limitations by implementing all filters as transparent, classical algorithms on-device, with interactive controls and academic documentation built into the codebase.

## 1.4 Objectives

1. To design and implement a cross-platform mobile application using Flutter for applying classical DIP filters to facial images.
2. To implement **point processing** (negative/invert filter) using the transformation \( s = 255 - r \) per RGB channel.
3. To implement **linear intensity transformation** (brightness filter) using \( s = r + \beta \) with user-adjustable offset β.
4. To implement a **spatial filtering pipeline** (sketch filter) using grayscale conversion, inversion, Gaussian blur, and color dodge blending.
5. To implement **kernel convolution** (blur background) with elliptical region masking to simulate portrait-mode depth effects without AI segmentation.
6. To implement **smoothing/denoising** using a box filter (mean convolution) with configurable kernel size.
7. To implement **region masking** for selective application of transforms inside or outside an elliptical region of interest.
8. To implement **temporal averaging** (ghosting filter) by maintaining a frame buffer and computing per-pixel mean across N consecutive camera frames.
9. To provide **histogram analysis** with real-time 256-bin luminance overlay for before/after comparison.
10. To deliver a **live camera pipeline** that processes YUV420 camera frames in real time without blocking the native preview.

## 1.5 Scope

The scope of this project covers the design, development, and testing of an Android mobile application built with Flutter. The application handles all image processing locally on the device with no cloud server, no database, and no internet dependency for core filter operations. Cloud connectivity is not required at any stage.

**In scope:**
- Gallery image import and multi-filter editing
- Live camera filter preview (single filter at a time)
- Ghosting/motion trail camera mode
- Parameter sliders, histogram, before/after view, developer mode
- Save filtered images to device photo gallery
- Share filtered images via system share sheet

**Out of scope:**
- AI/ML-based face detection or semantic segmentation
- Video recording with filters
- User accounts, cloud sync, or social features
- iOS deployment (architecture supports it; primary testing on Android)

---

# Chapter 2 — LITERATURE SURVEY

## 2.1 Introduction

A wide range of related work exists in the fields of digital image processing, mobile camera pipelines, and cross-platform application development. This chapter reviews the key technologies, algorithms, and research areas that form the foundation of Facial Filter App.

## 2.2 Digital Image Processing Fundamentals

Digital Image Processing, as formalised by Gonzalez and Woods [1], defines the core operations used in this project:

- **Point Processing:** Output pixel value depends only on the input pixel at the same coordinate (e.g., negative transform, brightness offset).
- **Spatial Filtering:** Output depends on a neighbourhood of pixels; implemented via convolution with a kernel (e.g., box filter, Gaussian blur).
- **Histogram Processing:** Statistical analysis of intensity distribution across 256 luminance levels.
- **Temporal Processing:** Operations across multiple frames in a sequence (e.g., frame averaging for noise reduction or motion effects).

Facial Filter App implements each of these categories as a distinct, documented filter module.

## 2.3 Point Processing and Intensity Transformations

The simplest DIP operations modify individual pixel values. The **negative (invert) transform** is defined as:

\[
s = 255 - r
\]

applied independently to each RGB channel. The **brightness adjustment** is a linear transformation:

\[
s = \text{clamp}(r + \beta,\ 0,\ 255)
\]

where β is a user-controlled integer offset. These operations are O(n) in the number of pixels and execute in real time even on mid-range mobile hardware [1].

## 2.4 Spatial Filtering and Convolution

Spatial filters compute each output pixel as a function of its neighbourhood. The **box filter** (mean filter) replaces each pixel with the average of a k×k window:

\[
s(x,y) = \frac{1}{k^2} \sum_{i=-a}^{a} \sum_{j=-a}^{a} r(x+i,\ y+j)
\]

where \( a = \lfloor k/2 \rfloor \). The **Gaussian blur** applies a weighted kernel based on the Gaussian function, producing smoother results than a box filter [1]. Facial Filter App uses the Dart `image` package's built-in Gaussian blur for sketch and background blur filters.

## 2.5 Color Dodge Blending for Sketch Effect

The sketch filter pipeline follows a well-known multi-step spatial processing chain used in non-photorealistic rendering [2]:

1. Convert to grayscale using luminance weights: \( \text{Gray} = 0.299R + 0.587G + 0.114B \)
2. Invert the grayscale image
3. Apply Gaussian blur to the inverted image
4. Apply **color dodge** blending: \( \text{out} = \frac{\text{base} \times 255}{255 - \text{blend}} \)

This produces a pencil-sketch appearance without any machine learning.

## 2.6 Region Masking and Elliptical ROI

Region of Interest (ROI) masking restricts processing to a defined area. Facial Filter App uses an **elliptical mask** centred on the face region:

\[
\frac{(x - c_x)^2}{r_x^2} + \frac{(y - c_y)^2}{r_y^2} \leq 1
\]

Pixels inside the ellipse retain the original value; pixels outside receive the filtered value (blur background), or vice versa (regional mask with invert option). This simulates portrait-mode depth-of-field using classical masking rather than AI depth estimation.

## 2.7 Temporal Frame Averaging

Temporal filtering operates across a sequence of frames. **Frame averaging** computes the mean RGB value at each pixel coordinate across N consecutive frames:

\[
\bar{R}(x,y) = \frac{1}{N} \sum_{i=1}^{N} R_i(x,y)
\]

When the subject moves between frames, the averaged result produces a **ghosting/motion trail** effect — a direct demonstration of temporal low-pass filtering taught in the DIP syllabus [1].

## 2.8 Flutter Framework

Flutter is Google's open-source UI toolkit for building natively compiled applications from a single Dart codebase [3]. Key advantages for this project:

- **Widget-based UI:** Material Design components for sliders, bottom sheets, and navigation
- **Platform channels:** Access to native camera APIs via the `camera` plugin
- **Isolates:** Background thread processing via `compute()` for heavy filter stacks without blocking the UI
- **Hot reload:** Rapid development iteration during filter tuning

## 2.9 Camera Pipeline on Android (CameraX / YUV420)

Modern Android devices deliver camera frames in **YUV420** colour format via CameraX. Processing these frames requires:

1. **YUV → RGB conversion** using the BT.601 colour space equations
2. **Rotation correction** using `sensorOrientation` metadata (typically 270° for front cameras on Samsung devices)
3. **Horizontal mirroring** for front-facing camera preview parity

The Flutter `camera` plugin abstracts CameraX on Android and provides `CameraImage` objects with separate Y, U, and V planes for manual conversion [4].

## 2.10 Histogram Analysis

A **luminance histogram** counts the number of pixels at each intensity level (0–255). For a grayscale representation:

\[
L = 0.299R + 0.587G + 0.114B
\]

Facial Filter App computes a 256-bin histogram in real time and renders it as an overlay widget, allowing students to observe how filters such as sketch or brightness shift the intensity distribution — a core DIP learning objective [1].

---

# Chapter 3 — ANALYSIS & REQUIREMENT SPECIFICATION

## 3.1 Purpose

The purpose of this chapter is to outline the functional and non-functional requirements of the Facial Filter App. These requirements define what the system must do and under what constraints it must operate, providing a clear specification for design and implementation.

## 3.2 Scope

Facial Filter App is an Android mobile application (Flutter cross-platform) that provides classical digital image processing filters for facial images. All processing occurs on-device. No user accounts, cloud storage, or internet connectivity is required for core functionality.

## 3.3 Functional Requirements

The following modules define the core functional behaviour of Facial Filter App:

### Module 1: Gallery Editor

- The system shall allow users to import images from the device gallery via `image_picker`.
- The system shall display the imported image in a filter editor with real-time preview.
- The system shall allow users to add multiple filters to a sequential **filter stack**.
- The system shall allow users to enable/disable, reorder, and remove filters from the stack.
- The system shall provide parameter sliders for each filter (brightness offset, blur radius, kernel size, mask geometry).
- The system shall display a 256-bin luminance histogram overlay on the filtered image.
- The system shall provide a draggable before/after split view for visual comparison.
- The system shall expose developer mode for adjusting grayscale weights (R, G, B coefficients).
- The system shall save the filtered image to the device photo gallery as PNG.
- The system shall share the filtered image via the system share sheet.

### Module 2: Live Camera

- The system shall access the device front/rear camera with user permission.
- The system shall display a native-quality camera preview with correct aspect ratio (no stretching).
- The system shall allow users to select one filter at a time for real-time preview.
- The system shall process camera frames via the image stream (YUV420 → RGB → filter → display).
- The system shall orient processed frames using `sensorOrientation` and mirror front-camera output.
- The system shall provide an Adjust panel with parameter sliders for the active filter.
- The system shall display an FPS counter showing filter processing throughput.
- The system shall allow users to capture and save the current filtered frame to the gallery.
- The system shall allow users to flip between front and rear cameras.

### Module 3: Ghosting Mode

- The system shall capture continuous camera frames into a temporal buffer of size N.
- The system shall compute the per-pixel RGB mean across all buffered frames.
- The system shall allow users to adjust N (frame count) from 3 to 15 via a slider.
- The system shall display the averaged result in real time with an FPS counter.
- The system shall show a buffer progress indicator until N frames are accumulated.
- The system shall display a histogram overlay on the averaged output.
- The system shall allow users to save the current ghosting frame to the gallery.

### Module 4: Filter Engine

- The system shall implement seven filters, each as an independent class implementing `DipFilter`.
- The system shall register all filters in a central `FilterRegistry` for lookup by ID.
- The system shall run heavy filter stacks in a background isolate using `compute()`.
- The system shall clamp all pixel values to the valid range [0, 255] after each transformation.
- The system shall enforce odd kernel sizes for symmetric convolution operations.

### Module 5: Export & Gallery Save

- The system shall request gallery/Photos permission before saving.
- The system shall save PNG-encoded images to a dedicated **"Facial Filter App"** album.
- The system shall display a confirmation snackbar after successful save.
- The system shall display an error message if permission is denied.

## 3.4 Non-Functional Requirements

### Hardware Specification

| Component | Specification |
|-----------|---------------|
| Processor | Octa-Core 1.8 GHz or higher |
| RAM | 3 GB minimum (4 GB recommended) |
| Storage | 80 MB free space for app installation |
| Camera | Front and/or rear camera (minimum 5 MP) |
| Display | 5.0 inch, 720 × 1600 resolution or higher |
| Operating System | Android 8.0 (API 26) or above |

### Software Specification

| Software | Version / Details |
|----------|-------------------|
| Flutter SDK | Version 3.44.2 or higher |
| Dart SDK | Version 3.2.0 or higher |
| IDE | Android Studio / VS Code / Cursor |
| Image Processing | Dart `image` package 4.5.4 |
| Camera | Flutter `camera` plugin 0.11.x (CameraX) |
| Gallery Export | `gal` package 2.3.x |
| Image Import | `image_picker` 1.1.x |
| Share | `share_plus` 10.1.x |
| Permissions | `permission_handler` 11.4.x |
| Development OS | Windows 10 / macOS 12+ / Linux Ubuntu 20.04+ |

---

# Chapter 4 — DESIGN OF THE PROJECT

## 4.1 Technology Stack

Facial Filter App is built using a mobile-first technology stack designed for on-device image processing, real-time camera integration, and a responsive Material Design user interface.

### Frontend Framework

- **Flutter (Dart):** Cross-platform mobile UI framework for Android (primary target).
- **Material Design 3:** Dark theme with purple accent, gradient overlays, bottom sheets, and chip-based filter selection.

### Image Processing Engine

- **Dart `image` package (v4.5.4):** Core pixel-level manipulation — encode/decode PNG/JPEG, grayscale conversion, Gaussian blur, copy/rotate/flip, resize, crop.
- **Custom DIP filters:** Seven filter classes implementing the `DipFilter` abstract interface, registered in `FilterRegistry`.
- **Background isolates:** Heavy processing offloaded via Flutter's `compute()` to prevent UI jank.

### Camera & Live Processing

- **Flutter `camera` plugin:** CameraX-backed camera access on Android; YUV420 image stream for live frame processing.
- **Custom YUV → RGB converter:** Manual plane-by-plane conversion handling NV21 (2-plane) and YUV420 (3-plane) formats.
- **Orientation utilities:** `sensorOrientation`-based rotation and front-camera horizontal mirroring.

### Storage & Export

- **Gal library:** Saves PNG images directly to the device photo gallery in a named album.
- **path_provider:** Temporary directory for share-sheet file staging.
- **share_plus:** Native OS share intent for sending images to WhatsApp, email, etc.

### Third-Party Packages

| Package | Purpose |
|---------|---------|
| `image` | Pixel-level image processing |
| `camera` | Live camera access and image stream |
| `image_picker` | Gallery photo import |
| `gal` | Save to device photo gallery |
| `share_plus` | System share sheet |
| `permission_handler` | Camera and gallery permission management |
| `path_provider` | Temporary file paths for sharing |

## 4.2 System Architecture

Facial Filter App utilises a **modular, on-device architecture**. All image processing occurs locally; no server or cloud is involved. The architecture consists of four primary layers:

| Layer | Responsibility |
|-------|----------------|
| **Presentation Layer** | Flutter UI screens (Home, Editor, Live Camera, Ghosting), widgets (sliders, histogram, before/after), Material Design components |
| **Business Logic Layer** | Filter pipeline orchestration, parameter merging, YUV conversion, orientation correction, FPS tracking |
| **Processing Layer** | `FilterRegistry`, individual `DipFilter` implementations, histogram computation, temporal frame averaging |
| **Device Layer** | Camera hardware (CameraX), gallery storage (MediaStore via Gal), file system (temp/share) |

### High-Level Data Flow

```
Input (Gallery Image / Camera YUV Frame)
        │
        ▼
Pre-processing (Resize, YUV→RGB, Rotate, Mirror, Crop)
        │
        ▼
Filter Engine (FilterRegistry → DipFilter.apply())
        │
        ▼
Post-processing (Histogram, UI Image conversion)
        │
        ▼
Output (Screen Preview / Gallery PNG / Share Sheet)
```

## 4.3 Data Models

Facial Filter App does not use a persistent database. All state is held in memory during a session. The core data models are:

### 4.3.1 FilterParams

| Field | Type | Default | Description |
|-------|------|---------|-------------|
| brightness | int | 0 | Brightness offset β (−100 to +100) |
| kernelSize | int | 5 | General kernel size (odd values) |
| blurRadius | int | 12 | Gaussian blur radius for background blur |
| noiseStrength | int | 3 | Box filter kernel size for denoising |
| grayR | double | 0.299 | Red channel weight for luminance |
| grayG | double | 0.587 | Green channel weight for luminance |
| grayB | double | 0.114 | Blue channel weight for luminance |
| sketchBlur | int | 8 | Gaussian blur radius for sketch pipeline |
| maskCenterX | double | 0.5 | Elliptical mask centre X (normalised) |
| maskCenterY | double | 0.45 | Elliptical mask centre Y (normalised) |
| maskRadiusX | double | 0.35 | Elliptical mask horizontal radius |
| maskRadiusY | double | 0.45 | Elliptical mask vertical radius |
| invertMask | bool | false | Invert inside/outside mask region |
| ghostFrameCount | int | 5 | Number of frames for temporal averaging |

### 4.3.2 FilterStackItem

| Field | Type | Description |
|-------|------|-------------|
| id | FilterId (enum) | Which filter to apply |
| params | FilterParams | Per-filter parameter overrides |
| enabled | bool | Whether this stack entry is active |
| label | String | Display name for the stack UI |

### 4.3.3 FilterId (Enum)

| ID | Label | DIP Concept |
|----|-------|-------------|
| negative | Negative / Invert | Point Processing |
| brightness | Brightness | Linear Transformation |
| ghosting | Ghosting / Motion | Temporal Averaging |
| sketch | Sketch | Spatial Filtering |
| blurBackground | Blur Background | Kernel Convolution |
| noiseReduction | Noise Reduction | Smoothing / Denoising |
| masking | Regional Mask | Region Masking |

## 4.4 Project Directory Structure

```
project-dip/
├── lib/
│   ├── main.dart                      # Application entry point
│   ├── app.dart                       # Theme, MaterialApp configuration
│   ├── models/
│   │   ├── filter_type.dart           # FilterId enum + DipConcept mapping
│   │   ├── filter_params.dart         # Tunable parameter model
│   │   └── filter_stack_item.dart     # Filter stack entry model
│   ├── services/
│   │   ├── image_processor.dart       # All 7 DipFilter implementations
│   │   ├── filter_pipeline.dart       # Sequential stack processing
│   │   ├── histogram_service.dart     # 256-bin luminance histogram
│   │   ├── export_service.dart        # Gallery save + share
│   │   ├── camera_image_utils.dart    # YUV conversion, orientation, preview
│   │   ├── live_camera_processor.dart # Live filter processing
│   │   └── camera_frame_processor.dart# Ghosting temporal averaging
│   ├── screens/
│   │   ├── home_screen.dart           # Main navigation hub
│   │   ├── editor_screen.dart         # Gallery filter editor
│   │   ├── live_camera_screen.dart    # Real-time camera filters
│   │   └── ghosting_camera_screen.dart# Motion trail mode
│   └── widgets/
│       ├── filter_controls.dart       # Filter selector + parameter sliders
│       ├── histogram_overlay.dart     # Histogram visualisation widget
│       └── before_after_view.dart     # Draggable split comparison
├── android/                           # Android native configuration
├── test/                              # Unit and widget tests
└── pubspec.yaml                       # Dependencies
```

---

# Chapter 5 — IMPLEMENTATION

## 5.1 Implementation Overview

Facial Filter App is implemented using Flutter (Dart) with all image processing performed by the Dart `image` package and custom filter classes. The application follows a **screen-based modular architecture** where each major feature (Editor, Live Camera, Ghosting) is an independent screen with dedicated service classes for processing logic.

## 5.2 Flow 1 — Gallery Editor Pipeline

This represents the complete user journey when editing a photo from the gallery:

**Step 1: Image Import**

The user taps the Gallery card on the home screen. The `image_picker` package opens the device gallery. The selected image is decoded into an `img.Image` object and normalised (downscaled to max 1280 px longest side) for responsive preview.

**Step 2: Filter Stack Construction**

The user adds filters from a popup menu (e.g., Brightness → Sketch → Blur Background). Each filter is appended to the stack as a `FilterStackItem` with default parameters. Filters can be toggled on/off, selected for parameter editing, or removed.

**Step 3: Parameter Adjustment**

The user selects a filter in the stack and adjusts sliders (brightness offset, blur radius, mask size). Each slider change triggers a debounced re-processing of the entire stack.

**Step 4: Filter Pipeline Execution**

The `FilterPipeline.applyAsync()` method runs in a background isolate:

1. Clone the source image
2. For each enabled filter in the stack (in order):
   - Merge filter-specific params with developer-mode global params
   - Call `FilterRegistry.get(id).apply(image, params)`
3. Return the processed image to the UI thread

**Step 5: Visualisation**

- The filtered image is displayed in the editor preview
- Optional histogram overlay shows 256-bin luminance distribution
- Optional before/after split view allows dragging a divider to compare original vs filtered

**Step 6: Export**

The user taps Save. The `ExportService` encodes the image as PNG, requests gallery permission, and saves to the **"Facial Filter App"** album via the Gal library.

## 5.3 Flow 2 — Live Camera Filter Pipeline

**Step 1: Camera Initialisation**

The `CameraController` is created with `ResolutionPreset.medium`, `ImageFormatGroup.yuv420`, and no audio. The native `CameraPreview` widget displays the live feed with correct aspect ratio via `FittedBox` + `BoxFit.cover`.

**Step 2: Filter Selection**

The user taps a filter chip (e.g., Invert, Bright, Sketch). The app starts the camera image stream and begins periodic frame processing.

**Step 3: Frame Processing (every ~90–200 ms)**

1. Read latest `CameraImage` from stream
2. Convert YUV420 → RGB (`CameraImageUtils.convert`)
3. Rotate using `camera.sensorOrientation`; mirror if front camera
4. Resize to 360 px width; crop to preview aspect ratio
5. Apply selected filter (sync for fast filters; isolate for heavy filters)
6. Convert filtered image to `ui.Image` via RGBA pixel buffer
7. Display as `RawImage` overlay replacing the native preview

**Step 4: Parameter Adjustment**

The user opens the Adjust bottom sheet. Sliders update `FilterParams` via `StatefulBuilder` (ensuring slider thumb moves synchronously). Each change triggers immediate re-processing.

**Step 5: Capture**

The user taps the shutter button. The current filtered frame (or a fresh `takePicture` if no filter active) is saved to the gallery as PNG.

## 5.4 Flow 3 — Ghosting / Temporal Averaging Pipeline

**Step 1: Camera Stream**

Ghosting mode starts the camera at `ResolutionPreset.low` with a 125 ms processing timer (~8 FPS).

**Step 2: Frame Buffer Accumulation**

Each incoming YUV frame is converted to RGB, oriented, and resized to 480 px width. The frame is pushed into a circular buffer of maximum size N (user-adjustable, default 6).

**Step 3: Temporal Averaging**

Once at least one frame is buffered, the `GhostFrameProcessor` computes the per-pixel mean RGB across all buffered frames:

\[
\bar{R}(x,y) = \frac{1}{N} \sum_{i=1}^{N} R_i(x,y)
\]

**Step 4: Display**

The averaged image is converted to a `ui.Image` and displayed via `RawImage`. A progress indicator shows "Building motion buffer… X/N frames" until the buffer is full.

**Step 5: Save**

The user taps the save icon to export the current ghosting frame to the gallery.

## 5.5 Filter Implementation Details

### 5.5.1 Negative Filter (Point Processing)

```
For each pixel (r, g, b):
    r = 255 - r
    g = 255 - g
    b = 255 - b
```

### 5.5.2 Brightness Filter (Linear Transformation)

```
For each pixel (r, g, b):
    r = clamp(r + β, 0, 255)
    g = clamp(g + β, 0, 255)
    b = clamp(b + β, 0, 255)
```

### 5.5.3 Sketch Filter (Spatial Pipeline)

```
1. gray = 0.299R + 0.587G + 0.114B        (per pixel)
2. inverted = 255 - gray                   (per pixel)
3. blurred = GaussianBlur(inverted, σ)     (spatial)
4. output = ColorDodge(gray, blurred)      (per pixel)
   where ColorDodge(base, blend) = base × 255 / (255 - blend)
```

### 5.5.4 Blur Background (Convolution + Masking)

```
1. blurred = GaussianBlur(input, radius)
2. For each pixel (x, y):
       if NOT inside ellipse(cx, cy, rx, ry):
           output(x, y) = blurred(x, y)
       else:
           output(x, y) = input(x, y)
```

### 5.5.5 Noise Reduction (Box Filter)

```
For each pixel (x, y):
    output(x, y) = mean of k×k neighbourhood centred at (x, y)
```

### 5.5.6 Regional Mask (Masking)

```
For each pixel (x, y):
    if inside/outside ellipse (based on invertMask flag):
        output(x, y) = 255 - input(x, y)    (negative transform)
    else:
        output(x, y) = input(x, y)
```

## 5.6 Installation Guide

The following steps enable any developer to set up and run Facial Filter App locally:

### Prerequisites

- Flutter SDK Version 3.44.2 or higher
- Dart SDK Version 3.2.0 or higher
- Android Studio, VS Code, or Cursor with Flutter & Dart extensions
- Android SDK (API 26+) with platform tools (`adb`)
- A physical Android device is strongly recommended for camera testing

### Step 1: Navigate to Project Directory

```
cd C:\CodeLab\dev-projects\project-dip
```

### Step 2: Install Dependencies

```
flutter pub get
```

### Step 3: Connect Android Device

Enable USB Debugging on the phone. Verify connection:

```
flutter devices
```

### Step 4: Build and Run

```
flutter run
```

For a release APK (sharing via WhatsApp):

```
flutter build apk --release
```

Output: `build\app\outputs\flutter-apk\app-release.apk`

### Step 5: Run Tests

```
flutter test
```

---

# Chapter 6 — API & THIRD-PARTY INTEGRATION DETAILS

## 6.1 Flutter Camera Plugin

| Property | Details |
|----------|---------|
| Type | Flutter Plugin (Platform Channel → CameraX on Android) |
| Function | Live camera preview and YUV420 image stream |
| Data Flow | Provides `CameraImage` with Y, U, V planes; `previewSize` and `sensorOrientation` metadata |
| Network Requirement | Fully offline |
| Package | `camera` ^0.11.1 |

## 6.2 Dart Image Package

| Property | Details |
|----------|---------|
| Type | Pure Dart library |
| Function | Pixel-level image manipulation — encode/decode, blur, rotate, resize, crop |
| Data Flow | Operates on `img.Image` objects (width × height × channels byte buffer) |
| Network Requirement | Fully offline |
| Package | `image` ^4.5.4 |

## 6.3 Gal (Gallery Save)

| Property | Details |
|----------|---------|
| Type | Flutter Plugin (MediaStore on Android) |
| Function | Save PNG/JPEG images to device photo gallery |
| Data Flow | Receives PNG bytes → writes to "Facial Filter App" album |
| Permission | Requires Photos/Gallery access (requested on first save) |
| Package | `gal` ^2.3.1 |

## 6.4 Image Picker

| Property | Details |
|----------|---------|
| Type | Flutter Plugin |
| Function | Import images from device gallery or camera roll |
| Data Flow | Returns `XFile` with image bytes for decoding |
| Network Requirement | Fully offline |
| Package | `image_picker` ^1.1.2 |

## 6.5 Share Plus

| Property | Details |
|----------|---------|
| Type | Flutter Plugin |
| Function | Share filtered images via native OS share sheet |
| Data Flow | Writes temp PNG → invokes Android share intent |
| Network Requirement | Offline (recipient app may need internet) |
| Package | `share_plus` ^10.1.4 |

## 6.6 Permission Handler

| Property | Details |
|----------|---------|
| Type | Flutter Plugin |
| Function | Request and check camera and gallery permissions |
| Permissions Used | CAMERA, READ_MEDIA_IMAGES, READ_MEDIA_VIDEO |
| Package | `permission_handler` ^11.4.0 |

---

# Chapter 7 — CONCLUSION

Facial Filter App successfully demonstrates the practical application of classical Digital Image Processing techniques in a modern mobile environment. By implementing seven syllabus-aligned filters — covering point processing, linear transformation, spatial filtering, kernel convolution, smoothing, region masking, and temporal averaging — the project provides an interactive platform where every algorithm is transparent, documented, and adjustable.

The modular architecture (`DipFilter` interface, `FilterRegistry`, separate Editor/Live/Ghosting modules) ensures that each DIP concept is isolated, testable, and explainable during viva presentation. The live camera pipeline, with its YUV conversion, sensor-orientation correction, and image-stream-based processing, addresses real-world mobile imaging engineering challenges beyond textbook exercises.

Key achievements of the project include:

- **Academic integrity:** No AI/ML black boxes — every filter maps to a named DIP concept with a documented formula.
- **Interactive learning:** Sliders, histograms, before/after views, and developer mode make abstract formulas tangible.
- **Real-time performance:** Live camera filters operate at 5–11 FPS on mid-range hardware (Samsung Galaxy A07) through optimised frame processing and background isolates.
- **Practical utility:** Gallery export, share functionality, and a polished Material Design UI make the app usable beyond the classroom.

Overall, Facial Filter App successfully bridges the gap between theoretical Digital Image Processing coursework and practical mobile application development, delivering a privacy-preserving, fully on-device imaging application suitable for academic evaluation and demonstration.

---

# Chapter 8 — FUTURE ENHANCEMENT

While the current version of Facial Filter App delivers a comprehensive set of classical DIP filters, the architecture is designed to scale. The following enhancements are planned for future iterations:

## 8.1 Custom Drawable Mask

Replace the fixed elliptical mask with a finger-paint interface allowing users to draw custom regions of interest directly on the image. This would enable precise background blur around irregular shapes and demonstrate advanced region-based processing.

## 8.2 Median Filter for Salt-and-Pepper Noise

Implement a median filter as an alternative denoising option, specifically effective against impulse (salt-and-pepper) noise. This would complement the existing box filter and allow side-by-side comparison of mean vs median smoothing techniques.

## 8.3 RGB Channel Histograms

Extend the histogram module to display separate R, G, and B channel distributions alongside the luminance histogram. This would provide deeper insight into how colour-specific filters affect individual channels.

## 8.4 Video Filter Recording

Extend the live camera pipeline to record filtered video (not just still captures) by encoding processed frames into an MP4 stream using a video encoding library such as `ffmpeg_kit_flutter`.

## 8.5 Edge Detection Filters

Add Sobel and Canny edge detection filters as additional spatial filtering demonstrations, directly mapping to edge detection topics in the DIP syllabus.

## 8.6 Frequency Domain Filters

Implement FFT-based low-pass and high-pass filters to demonstrate frequency domain processing — a advanced topic that would differentiate the project in academic evaluation.

## 8.7 iOS Deployment

Build and test the application on iOS devices, adapting the YUV conversion and gallery save paths for AVFoundation and PhotoKit APIs.

---

# REFERENCES

[1] R. C. Gonzalez and R. E. Woods, *Digital Image Processing*, 4th ed. Pearson, 2018.

[2] J. Wang et al., "Image-based rendering of intersecting surfaces for interactive composition," *ACM Transactions on Graphics*, 2000. (Color dodge blending in non-photorealistic rendering pipelines).

[3] Google, "Flutter — Build apps for any screen," Flutter Documentation, 2026. [Online]. Available: https://flutter.dev/

[4] Google, "Camera plugin for Flutter," Flutter Packages, 2026. [Online]. Available: https://pub.dev/packages/camera

[5] Dart Foundation, "The image package: Image processing library for Dart," Pub.dev, 2026. [Online]. Available: https://pub.dev/packages/image

[6] Google, "CameraX Architecture and Image Analysis," Android Developers, 2026. [Online]. Available: https://developer.android.com/media/camera/camerax

[7] BT.601 Standard, "Colour Space Conversion (YUV to RGB)," ITU-R Recommendation, 2011.

[8] Gal Library, "Save images/videos to gallery for Flutter," Pub.dev, 2026. [Online]. Available: https://pub.dev/packages/gal

---

# APPENDIX A — SCREENSHOT PLACEHOLDERS

Insert the following screenshots before final submission:

| Figure | Description | Screen |
|--------|-------------|--------|
| Figure 1 | Home screen with four navigation cards | Home Screen |
| Figure 2 | Gallery editor with filter stack and histogram | Editor Screen |
| Figure 3 | Before/After split view comparison | Editor Screen |
| Figure 4 | Live Camera with Invert filter applied | Live Camera |
| Figure 5 | Live Camera Adjust panel with sliders | Live Camera |
| Figure 6 | Ghosting mode with motion trail | Ghosting Mode |
| Figure 7 | Developer mode with grayscale weights | Editor Screen |
| Figure 8 | Saved image in Samsung Gallery app | Device Gallery |

---

# APPENDIX B — VIVA DEMONSTRATION SCRIPT

Recommended demonstration flow for project evaluation (5–10 minutes):

1. **Home Screen** — Explain the four modules and project tagline.
2. **Gallery Editor** — Import a face photo. Add Brightness (+30) → Sketch → Blur Background.
3. **Histogram** — Toggle histogram overlay. Explain luminance shift after sketch.
4. **Before/After** — Drag split slider to compare original vs filtered.
5. **Developer Mode** — Show grayscale weights (0.299, 0.587, 0.114). Explain luminance formula.
6. **Live Camera** — Apply Invert filter in real time. Show FPS counter. Adjust brightness slider.
7. **Ghosting Mode** — Move hand slowly. Increase frame count N. Explain temporal averaging formula.
8. **Save** — Capture and save to gallery. Show image in Samsung Gallery app.
9. **Code Walkthrough** — Open `image_processor.dart`. Show `NegativeFilter.apply()` — point processing formula in code.

---

*End of Document*
