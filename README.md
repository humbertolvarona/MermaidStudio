# Native macOS Professional Editor for Real-Time Mermaid Diagrams and Schemas with High-Resolution Scientific Figure Export

**MermaidStudio** is a native macOS application (`.app`) built with Swift, SwiftUI, AppKit, and WebKit for creating, editing, interactively styling, and exporting Mermaid diagrams in real time. It runs 100% offline, saves source schemas in `.mermaid.txt` format, copies rendered figures directly to the clipboard, and exports publication-grade figures in **PNG**, **TIFF**, **JPEG**, and **SVG** at exact resolutions of **300, 400, 500, 600, and 750 DPI**.

---

## Table of Contents

- [Key Features](#key-features)
- [Supported Diagram Types](#supported-diagram-types)
- [High-Resolution Export and DPI Metadata](#high-resolution-export-and-dpi-metadata)
- [Keyboard Shortcuts](#keyboard-shortcuts)
- [Project Architecture and Structure](#project-architecture-and-structure)
- [System Requirements](#system-requirements)
- [Building and Packaging (.app)](#building-and-packaging-app)
- [License](#license)
- [Author](#author)

---

## Key Features

### 1. Native Code Editor and Real-Time Live Preview
- **Live rendering**: automatic diagram updates as you type (with smart debouncing) or on-demand manual rendering (`⌘R`).
- **Workspace modes**: Split View, Code Editor only, or Preview only.
- **Native `NSTextView` code editor**: multi-level undo/redo, native Find & Replace bar (`⌘F`), space-based indentation, auto-indent, adjustable font size (`10`–`24 pt`), and editor appearance selector (**System Automatic**, **Light**, **Dark**).
- **Syntax diagnostics**: live status indicator in the bottom bar and a detailed error banner showing the exact line number when Mermaid reports a syntax error.

### 2. Interactive Canvas and Graphical Manipulation
- **Smooth navigation**: pan by dragging with the mouse or trackpad, and zoom continuously via scroll wheel/pinch, floating controls, or keyboard shortcuts (`⌘+`, `⌘-`, `⌘0`, `⌘9`).
- **Inspector Element Palette**: insert nodes, shapes, and connectors directly into flowcharts without identifier collisions.
- **Visual canvas editing**: select and reposition diagram elements and connectors interactively on the preview canvas.
- **Configurable background**: Transparent (with optional checkerboard grid), White, Dark, or Custom color via the native `ColorPicker`.

### 3. Advanced Diagram Styling
- **Themes**: built-in Mermaid stock themes (`default`, `neutral`, `dark`, `forest`, `base`) plus custom themes driven by `themeVariables`.
- **Stroke style (*Look*)**: `Classic` and `Hand-Drawn` (`handDrawn`).
- **Flowchart curves**: `Basis`, `Linear`, `Cardinal`, `StepAfter`, `StepBefore`, and `MonotoneX`.
- **Typography, borders, and connectors**: customizable font family, line dash pattern (`stroke-dasharray`), stroke width, and arrowhead styles.
- **Templates and snippets**: 15 ready-to-use diagram templates and quick-insert code snippets (`subgraph`, notes, `alt/else` blocks, `style`, `classDef`, comments).

### 4. `.mermaid.txt` Document Management
- Native Save (`⌘S`) and Save As (`⇧⌘S`) defaulting to the `.mermaid.txt` extension.
- Open (`⌘O`), drag-and-drop file loading, and Finder document association for `.mermaid.txt`, `.mmd`, and `.mermaid` files.
- Automatic unsaved-changes confirmation when opening a new document or closing the application.

### 5. Instant Clipboard Copy
- Copy the rendered diagram directly to the macOS clipboard (`⇧⌘C` or via the DPI submenu) in both **PNG** and **TIFF** formats simultaneously, ensuring seamless pasting into Keynote, Pages, Microsoft Word, Preview, Slack, and graphics editors.
- Option to copy raw **SVG** vector code directly to the clipboard.

---

## Supported Diagram Types

MermaidStudio bundles `mermaid.min.js` v11 locally inside the `.app` bundle for 100% offline operation and supports:

- Flowcharts (`flowchart` / `graph`)
- Sequence Diagrams (`sequenceDiagram`)
- Class Diagrams (`classDiagram`)
- State Diagrams (`stateDiagram-v2`)
- Entity-Relationship Diagrams (`erDiagram`)
- Gantt Charts (`gantt`)
- Mindmaps (`mindmap`)
- Git Graphs (`gitGraph`)
- Pie Charts (`pie`)
- Timelines (`timeline`)
- User Journeys (`journey`)
- Quadrant Charts (`quadrantChart`)
- C4 Architecture Diagrams (`C4Context`)
- XY Charts (`xychart-beta`)
- Sankey Diagrams (`sankey-beta`)

---

## High-Resolution Export and DPI Metadata

The `ImageExporter` module uses `WebKit` to rasterize the SVG at full target scale (`dpi / 96.0`) including the configured margin, and `ImageIO` (`CGImageDestination`) to encode the output file with embedded physical DPI metadata:

| Format | Extension | Transparency | Compression / Metadata Details | DPI Options |
| :--- | :--- | :--- | :--- | :--- |
| **PNG** | `.png` | Yes | Lossless + `pHYs` chunk (pixels per meter) | 300, 400, 500, 600, 750 DPI |
| **TIFF** | `.tiff` | Yes | Lossless LZW compression + `XResolution`/`YResolution` | 300, 400, 500, 600, 750 DPI |
| **JPEG** | `.jpg` | No (solid background) | Adjustable quality (50%–100%) + JFIF DPI density | 300, 400, 500, 600, 750 DPI |
| **SVG** | `.svg` | Yes | Pure vector output with configured margin | Infinite scale |

---

## Keyboard Shortcuts

| Shortcut | Action |
| :--- | :--- |
| `⌘N` | New Diagram |
| `⌘O` | Open File (`.mermaid.txt`, `.mmd`, `.mermaid`) |
| `⌘S` | Save Diagram |
| `⇧⌘S` | Save As (`.mermaid.txt`) |
| `⇧⌘E` | Open Export Figure Dialog (PNG / TIFF / JPEG / SVG) |
| `⇧⌘C` | Copy Figure to Clipboard (300 DPI default) |
| `⌘R` | Render Diagram Now |
| `⌘F` | Find and Replace in Editor |
| `⌘+` | Zoom In |
| `⌘-` | Zoom Out |
| `⌘0` | Actual Size (100%) |
| `⌘9` | Fit Diagram to Window |

---

## Project Architecture and Structure

```text
mermaidEditor/
├── Package.swift
├── build.sh
├── LICENSE
├── README.md
├── Resources/
│   ├── AppIcon.icns
│   ├── Info.plist
│   ├── mermaid.min.js
│   └── mermaid_host.html
└── Sources/
    └── MermaidStudio/
        ├── MermaidStudioApp.swift
        ├── Models/
        │   ├── DiagramDocument.swift
        │   ├── ExportSettings.swift
        │   └── MermaidTemplates.swift
        └── Views/
            ├── ContentView.swift
            ├── ExportSheet.swift
            ├── InspectorView.swift
            ├── MermaidWebView.swift
            └── PlainCodeEditorView.swift
```

---

## System Requirements

- **Operating System**: macOS 14.0 (Sonoma) or later.
- **To build from source**:
  - Xcode 15+ / Swift 5.9+ (with `AppKit`, `SwiftUI`, `WebKit`, `ImageIO`, and `UniformTypeIdentifiers`).
  - `codesign` tool included with Xcode Command Line Tools.

---

## Building and Packaging (.app)

To compile in release mode, assemble the `MermaidStudio.app` bundle, and apply an ad-hoc code signature:

```bash
chmod +x build.sh
./build.sh
```

Once built, launch the application with:

```bash
open MermaidStudio.app
```

---

## License

This project is licensed under the **Apache License, Version 2.0**. See the [LICENSE](LICENSE) file for details.

---

## Author

**HL Varona**
