# Facial Filter App: Real-Time Facial Filters Using Classical Digital Image Processing

**Muhammad Waqas**  
Department of Computer Science  
BSCS 6th Semester  
University of Mianwali

---

## Abstract

Digital Image Processing (DIP) forms the foundation of modern visual computing, enabling manipulation of pixel intensities, spatial neighbourhoods, and temporal sequences to achieve meaningful transformations. With the widespread use of smartphone cameras, there is a strong demand for educational and practical applications that demonstrate classical DIP techniques in an interactive, real-time environment—without relying on black-box machine learning models.

In this project, an Android-based mobile application named **Facial Filter App** is developed using the Flutter framework. The application applies seven classical DIP filters to facial images and live camera feeds: negative (invert), brightness adjustment, sketch effect, background blur, noise reduction, regional masking, and temporal ghosting (motion trail). Each filter is mapped explicitly to syllabus concepts such as point processing, linear transformation, spatial filtering, kernel convolution, smoothing, region masking, and histogram analysis.

The system architecture consists of three primary modules: a **Gallery Editor** with multi-filter stacking and before/after comparison, a **Live Camera** module that processes camera frames through an image stream pipeline, and a **Ghosting Mode** for temporal frame averaging. Processed images can be saved directly to the device photo gallery. Experimental testing on a Samsung Galaxy A07 (Android 16) demonstrates that the application successfully applies filters with interactive parameter sliders, real-time preview at acceptable frame rates, and correct orientation handling for front and rear cameras.

**Keywords:** Digital Image Processing, Flutter, Mobile Application, Point Processing, Spatial Filtering, Histogram Analysis, Real-Time Camera.

---

## 1 INTRODUCTION

Smartphone photography and video communication have become central to daily life. Behind every filter effect lies a set of image processing operations—some as simple as inverting pixel values, others involving multi-step spatial pipelines or convolution with kernels. Understanding these operations is essential for computer science students studying Digital Image Processing in the 6th semester of the BSCS programme.

Commercial filter applications often hide their algorithms behind proprietary or AI-based pipelines. While deep learning can produce impressive results, it obscures the underlying mathematics that students must master: intensity transformations, convolution, masking, histograms, and temporal averaging. There is therefore a need for an **academic, transparent, and interactive** mobile application where every filter is implemented from first principles and linked to a specific DIP concept.

This project presents **Facial Filter App**, a Flutter-based Android application designed for the Semester 6 DIP course. The application targets facial images (from gallery or live camera) and allows users to:

- Apply and combine multiple classical filters in a sequential pipeline.
- Adjust parameters (brightness offset, blur radius, kernel size, mask region, frame count) via sliders.
- Visualise luminance histograms before and after processing.
- Compare original and filtered results using a draggable before/after split view.
- Capture and save filtered photos to the device gallery.

The main contributions of this project are:

- Development of a modular **filter engine** where each filter implements a common `DipFilter` interface with an academic description string.
- Implementation of **seven DIP filters** covering point, linear, spatial, temporal, and masking operations—without ML or AI segmentation.
- A **live camera pipeline** that converts YUV camera frames to RGB, orients them using sensor metadata, and applies filters via an image stream without blocking the native preview.
- Integration of **histogram overlay**, **developer mode** (customisable grayscale weights), and **gallery export** for complete demonstration during viva and evaluation.

---

## 2 METHODOLOGY AND SYSTEM ARCHITECTURE

### 2.1 System Architecture

Facial Filter App follows a **modular client-side architecture**. All image processing occurs on the device; no cloud server is required. The high-level data flow is illustrated below.

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────┐
│ Input Source│────▶│  Pre-processing  │────▶│  Filter Engine  │
│ (Gallery /  │     │  (Resize, YUV→   │     │  (FilterRegistry│
│  Camera)    │     │   RGB, Orient)   │     │   + DipFilter)  │
└─────────────┘     └──────────────────┘     └────────┬────────┘
                                                      │
                      ┌──────────────────┐            │
                      │  Output / Export │◀───────────┘
                      │  (Preview, PNG,  │
                      │   Gallery Save)  │
                      └──────────────────┘
```

**Figure 1:** Flowchart of the Facial Filter App processing pipeline.

The processing pipeline consists of the following stages:

1. **Input acquisition:** Images are loaded from the gallery via `image_picker`, or frames are captured from the device camera using the Flutter `camera` plugin with YUV420 format.
2. **Pre-processing:** Large images are downscaled (max 1280 px longest side for editor; 360 px for live preview). Camera stream frames are converted from YUV to RGB, rotated according to `sensorOrientation`, and mirrored for the front camera.
3. **Filter application:** The selected filter(s) are applied pixel-by-pixel or neighbourhood-by-neighbourhood through the `FilterRegistry`.
4. **Post-processing and display:** Results are rendered on screen; heavy filter stacks run in a background isolate (`compute`) to keep the UI responsive.
5. **Export:** Final images are encoded as PNG and saved to the **Facial Filter App** album in the phone gallery using the Gal library.

### 2.2 Application Modules

The application employs three functional modules accessible from the home screen.

**Gallery Editor Module**

Users import a photograph from the gallery. The editor supports:

- **Filter stack:** Multiple filters applied sequentially (e.g., Brightness → Sketch → Blur Background).
- **Parameter sliders:** Per-filter adjustable parameters with live preview.
- **Histogram overlay:** 256-bin luminance histogram computed using configurable grayscale weights (default: 0.299R + 0.587G + 0.114B).
- **Before/After view:** Draggable split slider comparing source and filtered image.
- **Developer mode:** Exposes grayscale coefficients, kernel sizes, and mask geometry for academic demonstration.
- **Save and Share:** Export to gallery or system share sheet.

**Live Camera Module**

Users apply a single filter in real time while the camera is active:

- Native camera preview preserves correct aspect ratio using `FittedBox` and `BoxFit.cover`.
- When a filter is selected, frames are read from the **image stream** (not repeated `takePicture` calls, which would stutter the preview).
- Fast filters (Invert, Brightness, Denoise, Mask) run synchronously; heavy filters (Sketch, Blur) run in a background isolate.
- An **Adjust** panel provides parameter sliders; FPS counter shows processing throughput.

**Ghosting Mode Module**

Dedicated screen for **temporal averaging**:

- Maintains a buffer of the last *N* camera frames (default N = 6, adjustable 3–15).
- Each pixel is replaced by the mean RGB value across the buffer, producing a motion trail / ghost effect.
- Demonstrates temporal filtering as taught in the DIP syllabus.

**Figure 2:** Live Camera screen with Invert filter applied (insert screenshot here).

**Figure 3:** Gallery Editor with filter stack, histogram, and before/after split (insert screenshot here).

### 2.3 DIP Filter Implementation

Each filter is implemented as a class implementing the `DipFilter` abstract interface. Table 1 summarises the filters, their DIP classification, and the core formula or operation.

**Table 1: DIP Filters and Their Mathematical Basis**

| Filter | DIP Concept | Formula / Operation | Key Parameter |
|--------|-------------|---------------------|---------------|
| Negative / Invert | Point processing | \( s = 255 - r \) for each RGB channel | None |
| Brightness | Linear transformation | \( s = r + \beta \), clamped to [0, 255] | Offset β (−100 to +100) |
| Sketch | Spatial filtering | Grayscale → invert → Gaussian blur → color dodge | Blur radius (1–20) |
| Blur Background | Kernel convolution + masking | Gaussian blur outside elliptical ROI | Blur radius, mask radii |
| Noise Reduction | Smoothing (low-pass) | Box filter / mean convolution | Kernel size (3–15) |
| Regional Mask | Region masking | Negative transform inside/outside ellipse | Mask centre, radii, invert flag |
| Ghosting | Temporal averaging | \( \bar{p} = \frac{1}{N}\sum_{i=1}^{N} p_i \) per pixel | Frame count N (3–15) |

**Negative Filter (Point Processing)**

For each pixel with red, green, and blue components \( r, g, b \):

\[
s_R = 255 - r,\quad s_G = 255 - g,\quad s_B = 255 - b
\]

**Brightness Filter (Linear Transformation)**

\[
s = \text{clamp}(r + \beta,\ 0,\ 255)
\]

where β is the user-controlled brightness offset.

**Sketch Filter (Spatial Pipeline)**

1. Convert to grayscale: \( \text{Gray} = 0.299R + 0.587G + 0.114B \)
2. Invert the grayscale image.
3. Apply Gaussian blur with radius σ.
4. Apply **color dodge** blending: \( \text{result} = \frac{\text{base} \times 255}{255 - \text{blur}} \)

**Blur Background (Convolution + Masking)**

The full image is convolved with a Gaussian kernel. An elliptical mask centred on the face region preserves the sharp subject while the background is replaced by blurred pixels:

\[
\frac{(x - c_x)^2}{r_x^2} + \frac{(y - c_y)^2}{r_y^2} \leq 1
\]

**Noise Reduction (Box Filter)**

Each output pixel is the mean of a *k × k* neighbourhood (odd kernel size enforced for symmetry).

**Ghosting (Temporal Averaging)**

For frame buffer \( F_1, F_2, \ldots, F_N \):

\[
\bar{R}(x,y) = \frac{1}{N}\sum_{i=1}^{N} R_i(x,y)
\]

(and similarly for G and B channels).

---

## 3 EXPERIMENTAL SETUP

The application was developed using **Flutter 3.44.2** (Dart SDK ≥ 3.2) and **Android Studio** with Gradle 9.1. The primary test device was a **Samsung Galaxy A07 (SM-A075F)** running **Android 16 (API 36)**.

**Table 2: Development and Test Environment**

| Component | Specification |
|-----------|---------------|
| Framework | Flutter 3.44.2 |
| Language | Dart 3.x |
| Image library | `image` 4.5.4 (pixel-level processing) |
| Camera plugin | `camera` 0.11.x (CameraX on Android) |
| Target platform | Android (arm64) |
| Camera resolution | Medium preset |
| Live preview processing width | 360 px (downscaled for performance) |
| Editor max image side | 1280 px |
| Live fast-filter interval | ~90 ms (~11 FPS) |
| Heavy-filter interval | ~200 ms (~5 FPS) |
| Gallery export | Gal library → "Facial Filter App" album |

**Permissions configured:** `CAMERA`, `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`.

Testing scenarios included:

1. Gallery import → multi-filter stack → save to gallery.
2. Live Camera → each filter individually → parameter adjustment → capture.
3. Ghosting Mode → varying frame count N with slow head/hand movement.
4. Front/rear camera flip with active filter.
5. Histogram visualisation before and after sketch filter (luminance redistribution).

---

## 4 RESULTS AND DISCUSSION

### 4.1 Filter Accuracy and Visual Quality

All seven filters produce visually correct results consistent with their mathematical definitions. The **negative filter** inverts colours instantly in live mode. The **brightness slider** darkens or brightens the image linearly; extreme β values demonstrate clipping at 0 and 255. The **sketch filter** produces a pencil-drawing appearance through the grayscale–invert–blur–color-dodge pipeline. **Background blur** with an elliptical mask simulates portrait-mode depth effect using classical convolution rather than AI segmentation—an important distinction for academic integrity.

The **histogram overlay** clearly shows redistribution of luminance bins after sketch conversion (concentration toward mid-tones and edges). This provides a direct link between the filter mathematics and statistical image analysis taught in the course.

### 4.2 Live Camera Performance

Initial prototypes used repeated `takePicture()` calls for live filtering, which caused visible preview stutter and lag when the user moved the device. The final implementation uses the **camera image stream** with YUV-to-RGB conversion and `sensorOrientation`-based rotation. This eliminated preview freezing while maintaining filter updates at approximately 5–11 FPS depending on filter complexity.

Orientation handling was critical: incorrect rotation (e.g., fixed 90° instead of sensor-specific 270° on Samsung front camera) initially caused upside-down filtered output. Using `camera.sensorOrientation` resolved this issue.

### 4.3 Usability and Export

The **Adjust** bottom sheet provides interactive sliders for filter parameters. A `StatefulBuilder` ensures slider thumbs move synchronously with value changes. Saved images appear in the Samsung Gallery under the **Facial Filter App** album after the user grants Photos access.

**Figure 4:** Ghosting mode showing temporal motion trail with N = 6 frames (insert screenshot here).

**Figure 5:** Histogram overlay on filtered image in Editor mode (insert screenshot here).

### 4.4 Limitations

- Background blur uses a **fixed elliptical mask** rather than automatic face detection; the user must rely on default mask geometry centred on the face region.
- Heavy filter stacks on large gallery images may take several seconds; preview downscaling mitigates this.
- Live camera throughput is lower than native 30 FPS camera preview because each frame undergoes full DIP processing on the CPU.

---

## 5 CONCLUSION

In this study, a mobile-based **Facial Filter App** was successfully designed, implemented, and tested as a Semester 6 Digital Image Processing project. By implementing classical techniques—including point processing, linear transformations, spatial filtering, kernel convolution, region masking, temporal averaging, and histogram analysis—the application provides an interactive platform for understanding DIP concepts on real facial imagery.

The modular architecture (`DipFilter` interface, `FilterRegistry`, separate Editor/Live/Ghosting modules) ensures maintainability and clear mapping between code and syllabus topics. Experimental results on a Samsung Galaxy A07 confirm that filters apply correctly in both static (gallery) and dynamic (live camera) scenarios, with acceptable performance after optimising the camera pipeline.

Future enhancements may include RGB channel histograms, a median filter for salt-and-pepper noise, user-drawn custom masks, and automated report generation with embedded filter formulas. Ultimately, Facial Filter App demonstrates that **classical Digital Image Processing** remains highly relevant for building transparent, educational, and practical mobile imaging applications without dependence on machine learning black boxes.

---

## ACKNOWLEDGEMENT

I would like to express my gratitude to my university faculty and peers for their continuous support and guidance throughout the development of this 6th-semester Digital Image Processing project.

---

## References

[1] R. C. Gonzalez and R. E. Woods, *Digital Image Processing*, 4th ed. Pearson, 2018.

[2] Flutter Team, "Flutter Documentation — Camera Plugin," Google. [Online]. Available: https://docs.flutter.dev/cookbook/plugins/picture-using-camera

[3] Google Developers, "YUV Image Formats for Camera Analysis," Android CameraX Documentation. [Online]. Available: https://developer.android.com/media/camera/camerax/analyze

[4] Dart Team, "Dart Isolates — compute function," Dart Documentation. [Online]. Available: https://api.flutter.dev/flutter/foundation/compute.html

[5] `image` package documentation, "Pixel-level image manipulation in Dart." [Online]. Available: https://pub.dev/packages/image

---

## Appendix A: Project File Structure

```
lib/
├── main.dart, app.dart
├── models/          filter_type.dart, filter_params.dart, filter_stack_item.dart
├── services/
│   ├── image_processor.dart      # All DIP filters + FilterRegistry
│   ├── filter_pipeline.dart      # Async filter stack processing
│   ├── histogram_service.dart    # 256-bin luminance histogram
│   ├── export_service.dart       # Gallery save (Gal) + share
│   ├── camera_image_utils.dart   # YUV conversion, orientation, preview layout
│   └── live_camera_processor.dart
├── screens/
│   ├── home_screen.dart
│   ├── editor_screen.dart
│   ├── live_camera_screen.dart
│   └── ghosting_camera_screen.dart
└── widgets/         filter_controls.dart, histogram_overlay.dart, before_after_view.dart
```

## Appendix B: Instructions for Final Submission

1. Replace **[Your Name]** on the title page with your full name and roll number.
2. Insert **screenshots** at Figure 2–5 positions (Live Camera, Editor, Ghosting, Histogram).
3. Export this document to PDF (Word: File → Save As → PDF, or use the LaTeX version in `Facial_Filter_App_Report.tex`).
4. Include the APK file (`app-release.apk`) and source code zip as required by your department.
