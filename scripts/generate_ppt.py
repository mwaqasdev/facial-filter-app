"""Generate Facial Filter App presentation (.pptx)."""

from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.util import Inches, Pt

# Brand colours
PURPLE = RGBColor(0x7C, 0x4D, 0xFF)
DARK = RGBColor(0x1A, 0x1A, 0x24)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
GRAY = RGBColor(0xAA, 0xAA, 0xAA)
LIGHT = RGBColor(0xF5, 0xF5, 0xFA)

OUTPUT = Path(__file__).resolve().parents[1] / "docs" / "Facial_Filter_App_Presentation.pptx"
DESKTOP = Path.home() / "Desktop" / "Facial Filter App Presentation.pptx"


def set_slide_bg(slide, color: RGBColor) -> None:
    fill = slide.background.fill
    fill.solid()
    fill.fore_color.rgb = color


def add_title_slide(prs: Presentation) -> None:
    slide = prs.slides.add_slide(prs.slide_layouts[6])  # blank
    set_slide_bg(slide, DARK)

    title = slide.shapes.add_textbox(Inches(0.6), Inches(1.8), Inches(8.8), Inches(1.2))
    tf = title.text_frame
    p = tf.paragraphs[0]
    p.text = "FACIAL FILTER APP"
    p.font.size = Pt(44)
    p.font.bold = True
    p.font.color.rgb = WHITE
    p.alignment = PP_ALIGN.CENTER

    sub = slide.shapes.add_textbox(Inches(0.6), Inches(3.0), Inches(8.8), Inches(0.8))
    sp = sub.text_frame.paragraphs[0]
    sp.text = "Real-Time Facial Filters Using Classical Digital Image Processing"
    sp.font.size = Pt(20)
    sp.font.color.rgb = PURPLE
    sp.alignment = PP_ALIGN.CENTER

    info = slide.shapes.add_textbox(Inches(0.6), Inches(4.5), Inches(8.8), Inches(2.0))
    itf = info.text_frame
    lines = [
        "Semester 6 — Digital Image Processing Project",
        "[Your Name]  |  Roll No: [BCS-F23-XXX]",
        "BSCS 6th (Regular)",
        "Supervised By: Sir Shahzeb Iqbal",
        "Department of Computer Science — University of Mianwali",
    ]
    for i, line in enumerate(lines):
        para = itf.paragraphs[0] if i == 0 else itf.add_paragraph()
        para.text = line
        para.font.size = Pt(16)
        para.font.color.rgb = GRAY
        para.alignment = PP_ALIGN.CENTER


def add_section_slide(prs: Presentation, title: str, subtitle: str = "") -> None:
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_slide_bg(slide, PURPLE)

    box = slide.shapes.add_textbox(Inches(0.8), Inches(2.5), Inches(8.4), Inches(1.5))
    tf = box.text_frame
    p = tf.paragraphs[0]
    p.text = title
    p.font.size = Pt(40)
    p.font.bold = True
    p.font.color.rgb = WHITE
    p.alignment = PP_ALIGN.CENTER

    if subtitle:
        box2 = slide.shapes.add_textbox(Inches(0.8), Inches(4.0), Inches(8.4), Inches(0.8))
        s = box2.text_frame.paragraphs[0]
        s.text = subtitle
        s.font.size = Pt(18)
        s.font.color.rgb = LIGHT
        s.alignment = PP_ALIGN.CENTER


def add_content_slide(
    prs: Presentation,
    title: str,
    bullets: list[str],
    sub_bullets: dict[int, list[str]] | None = None,
) -> None:
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_slide_bg(slide, LIGHT)

    # Title bar
    bar = slide.shapes.add_shape(
        1, Inches(0), Inches(0), Inches(10), Inches(1.1)  # rectangle
    )
    bar.fill.solid()
    bar.fill.fore_color.rgb = DARK
    bar.line.fill.background()

    tb = slide.shapes.add_textbox(Inches(0.5), Inches(0.2), Inches(9), Inches(0.8))
    tp = tb.text_frame.paragraphs[0]
    tp.text = title
    tp.font.size = Pt(28)
    tp.font.bold = True
    tp.font.color.rgb = WHITE

    body = slide.shapes.add_textbox(Inches(0.6), Inches(1.4), Inches(8.8), Inches(5.5))
    tf = body.text_frame
    tf.word_wrap = True

    sub_bullets = sub_bullets or {}
    for i, bullet in enumerate(bullets):
        para = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        para.text = bullet
        para.font.size = Pt(20)
        para.font.color.rgb = DARK
        para.space_after = Pt(10)
        para.level = 0

        for sub in sub_bullets.get(i, []):
            sp = tf.add_paragraph()
            sp.text = sub
            sp.font.size = Pt(16)
            sp.font.color.rgb = RGBColor(0x55, 0x55, 0x66)
            sp.level = 1
            sp.space_after = Pt(4)


def add_two_column_slide(
    prs: Presentation,
    title: str,
    left_title: str,
    left_items: list[str],
    right_title: str,
    right_items: list[str],
) -> None:
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_slide_bg(slide, LIGHT)

    bar = slide.shapes.add_shape(1, Inches(0), Inches(0), Inches(10), Inches(1.1))
    bar.fill.solid()
    bar.fill.fore_color.rgb = DARK
    bar.line.fill.background()

    tb = slide.shapes.add_textbox(Inches(0.5), Inches(0.2), Inches(9), Inches(0.8))
    tb.text_frame.paragraphs[0].text = title
    tb.text_frame.paragraphs[0].font.size = Pt(28)
    tb.text_frame.paragraphs[0].font.bold = True
    tb.text_frame.paragraphs[0].font.color.rgb = WHITE

    for col, (col_title, items, x) in enumerate(
        [(left_title, left_items, 0.5), (right_title, right_items, 5.0)]
    ):
        ct = slide.shapes.add_textbox(Inches(x), Inches(1.3), Inches(4.3), Inches(0.5))
        cp = ct.text_frame.paragraphs[0]
        cp.text = col_title
        cp.font.size = Pt(22)
        cp.font.bold = True
        cp.font.color.rgb = PURPLE

        body = slide.shapes.add_textbox(Inches(x), Inches(1.9), Inches(4.3), Inches(4.8))
        tf = body.text_frame
        tf.word_wrap = True
        for j, item in enumerate(items):
            para = tf.paragraphs[0] if j == 0 else tf.add_paragraph()
            para.text = f"• {item}"
            para.font.size = Pt(17)
            para.font.color.rgb = DARK
            para.space_after = Pt(8)


def add_table_slide(prs: Presentation, title: str, headers: list[str], rows: list[list[str]]) -> None:
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_slide_bg(slide, LIGHT)

    bar = slide.shapes.add_shape(1, Inches(0), Inches(0), Inches(10), Inches(1.1))
    bar.fill.solid()
    bar.fill.fore_color.rgb = DARK
    bar.line.fill.background()

    tb = slide.shapes.add_textbox(Inches(0.5), Inches(0.2), Inches(9), Inches(0.8))
    tb.text_frame.paragraphs[0].text = title
    tb.text_frame.paragraphs[0].font.size = Pt(26)
    tb.text_frame.paragraphs[0].font.bold = True
    tb.text_frame.paragraphs[0].font.color.rgb = WHITE

    cols, row_count = len(headers), len(rows) + 1
    table_shape = slide.shapes.add_table(row_count, cols, Inches(0.4), Inches(1.35), Inches(9.2), Inches(0.55 * row_count))
    table = table_shape.table

    for c, h in enumerate(headers):
        cell = table.cell(0, c)
        cell.text = h
        cell.fill.solid()
        cell.fill.fore_color.rgb = PURPLE
        for p in cell.text_frame.paragraphs:
            p.font.bold = True
            p.font.size = Pt(13)
            p.font.color.rgb = WHITE
            p.alignment = PP_ALIGN.CENTER

    for r, row in enumerate(rows, start=1):
        for c, val in enumerate(row):
            cell = table.cell(r, c)
            cell.text = val
            if r % 2 == 0:
                cell.fill.solid()
                cell.fill.fore_color.rgb = RGBColor(0xEE, 0xEE, 0xF8)
            for p in cell.text_frame.paragraphs:
                p.font.size = Pt(12)
                p.font.color.rgb = DARK


def add_image_placeholder_slide(prs: Presentation, title: str, caption: str) -> None:
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_slide_bg(slide, LIGHT)

    bar = slide.shapes.add_shape(1, Inches(0), Inches(0), Inches(10), Inches(1.1))
    bar.fill.solid()
    bar.fill.fore_color.rgb = DARK
    bar.line.fill.background()

    tb = slide.shapes.add_textbox(Inches(0.5), Inches(0.2), Inches(9), Inches(0.8))
    tb.text_frame.paragraphs[0].text = title
    tb.text_frame.paragraphs[0].font.size = Pt(26)
    tb.text_frame.paragraphs[0].font.bold = True
    tb.text_frame.paragraphs[0].font.color.rgb = WHITE

    ph = slide.shapes.add_shape(1, Inches(1.2), Inches(1.5), Inches(7.6), Inches(4.2))
    ph.fill.solid()
    ph.fill.fore_color.rgb = RGBColor(0xDD, 0xDD, 0xE8)
    ph.line.color.rgb = PURPLE

    pt = slide.shapes.add_textbox(Inches(1.2), Inches(3.0), Inches(7.6), Inches(1.0))
    pp = pt.text_frame.paragraphs[0]
    pp.text = "[ Insert screenshot here ]"
    pp.font.size = Pt(22)
    pp.font.color.rgb = GRAY
    pp.alignment = PP_ALIGN.CENTER

    cap = slide.shapes.add_textbox(Inches(0.6), Inches(5.9), Inches(8.8), Inches(0.6))
    cp = cap.text_frame.paragraphs[0]
    cp.text = caption
    cp.font.size = Pt(14)
    cp.font.color.rgb = GRAY
    cp.alignment = PP_ALIGN.CENTER


def build() -> Path:
    prs = Presentation()
    prs.slide_width = Inches(10)
    prs.slide_height = Inches(7.5)

    add_title_slide(prs)

    add_content_slide(
        prs,
        "Project Overview",
        [
            "Flutter Android app for Semester 6 Digital Image Processing",
            "7 classical DIP filters — no AI / ML black boxes",
            "Gallery Editor with multi-filter stack",
            "Live Camera with real-time filter preview",
            "Ghosting Mode with temporal frame averaging",
            "Histogram analysis, developer mode, gallery export",
        ],
    )

    add_content_slide(
        prs,
        "Problem Statement",
        [
            "MATLAB/OpenCV demos are desktop-only — not mobile or interactive",
            "Commercial filter apps hide algorithms behind AI pipelines",
            "Students need transparent, syllabus-aligned filter demonstrations",
            "Live camera DIP on Android requires YUV conversion & orientation handling",
        ],
        {3: ["YUV420 → RGB, sensor rotation, aspect-ratio preservation"]},
    )

    add_content_slide(
        prs,
        "Objectives",
        [
            "Build a Flutter mobile app applying classical DIP to facial images",
            "Implement point, linear, spatial, convolution, masking & temporal filters",
            "Provide interactive sliders and real-time live camera preview",
            "Visualise luminance histograms before and after filtering",
            "Save processed images to the device photo gallery",
        ],
    )

    add_section_slide(prs, "System Design", "Architecture & Technology")

    add_two_column_slide(
        prs,
        "Technology Stack",
        "Core",
        [
            "Flutter 3.44 + Dart 3.x",
            "Material Design 3 (dark theme)",
            "image package — pixel processing",
            "camera plugin — CameraX / YUV420",
        ],
        "Utilities",
        [
            "gal — gallery save",
            "image_picker — import photos",
            "share_plus — share sheet",
            "compute() — background isolates",
        ],
    )

    add_content_slide(
        prs,
        "System Architecture",
        [
            "Presentation Layer — Screens & widgets (Home, Editor, Live, Ghosting)",
            "Business Logic — Pipeline, YUV convert, orientation, FPS",
            "Processing Layer — FilterRegistry + 7 DipFilter classes",
            "Device Layer — Camera hardware, MediaStore gallery, file system",
        ],
        {
            0: ["Input → Pre-process → Filter Engine → Display / Gallery"],
        },
    )

    add_section_slide(prs, "DIP Filters", "7 Classical Algorithms")

    add_table_slide(
        prs,
        "Filter Summary",
        ["Filter", "DIP Concept", "Formula / Operation"],
        [
            ["Negative / Invert", "Point Processing", "s = 255 − r"],
            ["Brightness", "Linear Transform", "s = r + β"],
            ["Sketch", "Spatial Filtering", "Gray → Invert → Blur → Color Dodge"],
            ["Blur Background", "Convolution + Mask", "Gaussian blur outside ellipse"],
            ["Noise Reduction", "Smoothing", "Box filter (mean convolution)"],
            ["Regional Mask", "Masking", "Transform inside/outside ROI"],
            ["Ghosting", "Temporal Avg.", "p̄ = (1/N) Σ pᵢ"],
        ],
    )

    add_two_column_slide(
        prs,
        "Filter Details (1/2)",
        "Point & Linear",
        [
            "Negative: invert every RGB channel",
            "Brightness: add offset β (−100 to +100)",
            "Instant on live camera (~11 FPS)",
        ],
        "Spatial — Sketch",
        [
            "Luminance: 0.299R + 0.587G + 0.114B",
            "Invert grayscale image",
            "Gaussian blur → Color dodge blend",
            "Pencil-drawing appearance",
        ],
    )

    add_two_column_slide(
        prs,
        "Filter Details (2/2)",
        "Convolution & Masking",
        [
            "Blur BG: Gaussian blur outside face ellipse",
            "Simulates portrait mode without AI",
            "Mask: negative transform in ROI only",
        ],
        "Temporal & Smoothing",
        [
            "Ghosting: average last N camera frames",
            "Motion trail when subject moves",
            "Denoise: k×k box filter smoothing",
        ],
    )

    add_section_slide(prs, "Application Modules", "Three Main Screens")

    add_content_slide(
        prs,
        "Module 1 — Gallery Editor",
        [
            "Import photo from gallery",
            "Build a sequential filter stack (multiple filters)",
            "Parameter sliders per filter",
            "Histogram overlay (256-bin luminance)",
            "Before/After draggable split view",
            "Developer mode — grayscale weights R, G, B",
            "Save PNG to gallery & share",
        ],
    )

    add_image_placeholder_slide(
        prs,
        "Gallery Editor",
        "Screenshot: filter stack + histogram + before/after view",
    )

    add_content_slide(
        prs,
        "Module 2 — Live Camera",
        [
            "Native-quality camera preview (correct aspect ratio)",
            "Select one filter at a time for real-time preview",
            "Image stream processing — YUV → RGB → filter",
            "sensorOrientation rotation + front-camera mirror",
            "Adjust panel with live parameter sliders",
            "FPS counter & shutter capture to gallery",
        ],
    )

    add_image_placeholder_slide(
        prs,
        "Live Camera",
        "Screenshot: live filter applied (e.g. Invert) with filter chips",
    )

    add_content_slide(
        prs,
        "Module 3 — Ghosting Mode",
        [
            "Temporal frame averaging over N frames (3–15)",
            "Hold still → sharp image; move slowly → motion trail",
            "Buffer progress indicator until N frames collected",
            "Histogram overlay on averaged output",
            "Demonstrates temporal low-pass filtering",
        ],
    )

    add_image_placeholder_slide(
        prs,
        "Ghosting Mode",
        "Screenshot: motion trail effect with frame count slider",
    )

    add_section_slide(prs, "Implementation", "Processing Pipelines")

    add_content_slide(
        prs,
        "Live Camera Pipeline",
        [
            "1. CameraImage stream (YUV420 format)",
            "2. YUV → RGB conversion (NV21 / 3-plane)",
            "3. Rotate via sensorOrientation; mirror front cam",
            "4. Resize to 360 px; crop to preview aspect",
            "5. Apply DipFilter (sync or isolate)",
            "6. Display as RawImage overlay (~5–11 FPS)",
        ],
    )

    add_content_slide(
        prs,
        "Testing & Results",
        [
            "Test device: Samsung Galaxy A07 (Android 16)",
            "All 7 filters produce correct visual output",
            "Live camera: smooth preview after image-stream fix",
            "Orientation corrected using sensorOrientation (270°)",
            "Gallery save to “Facial Filter App” album",
            "Unit tests: 3/3 passing (filters + widget)",
        ],
    )

    add_content_slide(
        prs,
        "Future Enhancements",
        [
            "Custom finger-drawn mask regions",
            "Median filter for salt-and-pepper noise",
            "Separate R, G, B channel histograms",
            "Sobel / Canny edge detection filters",
            "FFT-based frequency domain filters",
            "Filtered video recording (MP4 export)",
        ],
    )

    add_content_slide(
        prs,
        "Conclusion",
        [
            "Classical DIP filters implemented transparently on mobile",
            "Every filter maps to a syllabus concept with documented formula",
            "Interactive sliders, histograms & live camera for viva demo",
            "Fully on-device — no cloud, no AI, no internet required",
            "Bridges theory (Gonzalez & Woods) with practical Flutter development",
        ],
    )

    # Thank you slide
    slide = prs.slides.add_slide(prs.slide_layouts[6])
    set_slide_bg(slide, DARK)
    ty = slide.shapes.add_textbox(Inches(0.6), Inches(2.8), Inches(8.8), Inches(1.5))
    tp = ty.text_frame.paragraphs[0]
    tp.text = "Thank You"
    tp.font.size = Pt(48)
    tp.font.bold = True
    tp.font.color.rgb = WHITE
    tp.alignment = PP_ALIGN.CENTER

    qq = slide.shapes.add_textbox(Inches(0.6), Inches(4.2), Inches(8.8), Inches(0.8))
    qp = qq.text_frame.paragraphs[0]
    qp.text = "Questions & Discussion"
    qp.font.size = Pt(24)
    qp.font.color.rgb = PURPLE
    qp.alignment = PP_ALIGN.CENTER

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    prs.save(str(OUTPUT))
    import shutil
    shutil.copy2(OUTPUT, DESKTOP)
    return OUTPUT


if __name__ == "__main__":
    path = build()
    print(f"Created: {path}")
    print(f"Copied: {DESKTOP}")
