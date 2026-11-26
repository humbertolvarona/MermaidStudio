import Foundation

struct MermaidTemplate: Identifiable, Hashable {
    let id: String
    let name: String
    let category: String
    let icon: String
    let code: String
}

struct MermaidSnippet: Identifiable, Hashable {
    var id: String { title }
    let title: String
    let code: String
}

struct DiagramElement: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let template: String
}

enum MermaidLibrary {
    static let defaultCode = """
flowchart TD
    A([Process Start]) --> B{Valid data?}
    B -- Yes --> C[Process Diagram]
    B -- No --> D[Show Error]
    D --> A
    C --> E[(Database)]
    C --> F{{Export Figure}}
    F --> G[PNG / TIFF / JPEG]
    F --> H[Copy to Clipboard]

    style A fill:#4f46e5,stroke:#312e81,color:#ffffff
    style F fill:#059669,stroke:#064e3b,color:#ffffff
"""

    static let templates: [MermaidTemplate] = [
        MermaidTemplate(
            id: "flowchart",
            name: "Flowchart",
            category: "Architecture & Processes",
            icon: "arrow.triangle.branch",
            code: defaultCode
        ),
        MermaidTemplate(
            id: "sequence",
            name: "Sequence Diagram",
            category: "Interactions",
            icon: "arrow.left.arrow.right",
            code: """
sequenceDiagram
    autonumber
    actor User
    participant Client as macOS App
    participant Engine as Mermaid Engine
    participant Disk as File System

    User->>Client: Edit Mermaid code
    activate Client
    Client->>Engine: Render in real time
    activate Engine
    Engine-->>Client: Return vector SVG
    deactivate Engine
    Client-->>User: Show preview

    User->>Client: Export (600 DPI)
    Client->>Engine: Rasterize at high resolution
    Engine-->>Client: PNG / TIFF / JPEG
    Client->>Disk: Save file
    deactivate Client
"""
        ),
        MermaidTemplate(
            id: "class",
            name: "Class Diagram",
            category: "Software",
            icon: "square.stack.3d.up",
            code: """
classDiagram
    class DiagramDocument {
        +String code
        +URL? fileURL
        +MermaidTheme theme
        +save()
        +exportImage(format, dpi)
    }
    class MermaidRenderer {
        +render(code) SVG
        +rasterize(dpi) Data
    }
    class ImageExporter {
        <<utility>>
        +encode(pngData, format, dpi) Data
        +copyToClipboard(pngData, dpi)
    }

    DiagramDocument --> MermaidRenderer : uses
    DiagramDocument ..> ImageExporter : delegates
"""
        ),
        MermaidTemplate(
            id: "state",
            name: "State Diagram",
            category: "Behavior",
            icon: "circle.dotted.circle",
            code: """
stateDiagram-v2
    [*] --> Idle
    Idle --> Editing : Write code
    Editing --> Rendering : Debounce 200ms
    Rendering --> Valid : Valid syntax
    Rendering --> SyntaxError : Parse error
    SyntaxError --> Editing : Fix code
    Valid --> Exporting : Export / Copy
    Exporting --> Valid : Completed
"""
        ),
        MermaidTemplate(
            id: "er",
            name: "Entity-Relationship (ER)",
            category: "Data",
            icon: "tablecells",
            code: """
erDiagram
    PROJECT ||--o{ DIAGRAM : contains
    DIAGRAM ||--|{ VERSION : history
    USER ||--o{ PROJECT : manages
    DIAGRAM {
        uuid id PK
        string title
        string mermaid_code
        datetime updated_at
    }
    VERSION {
        int number PK
        string format
        int dpi
    }
"""
        ),
        MermaidTemplate(
            id: "gantt",
            name: "Gantt Chart",
            category: "Planning",
            icon: "chart.bar.xaxis",
            code: """
gantt
    title Product Launch Plan
    dateFormat  YYYY-MM-DD
    section Design
    UX Research            :done,    des1, 2026-01-01, 2026-01-10
    UI Prototype           :active,  des2, 2026-01-08, 12d
    section Development
    Rendering Engine       :         dev1, after des2, 15d
    High-DPI Export        :         dev2, after dev1, 8d
    section Quality
    Testing & macOS Signing :        qa1,  after dev2, 5d
"""
        ),
        MermaidTemplate(
            id: "mindmap",
            name: "Mind Map",
            category: "Ideation",
            icon: "brain.head.profile",
            code: """
mindmap
  root((MermaidStudio))
    Editor Pro
      Syntax Highlighting
      Line Numbers
      Real Time
    Export
      Transparent PNG
      Publication TIFF
      High-Quality JPEG
      300 to 750 DPI
    Clipboard
      Instant Copy
      SVG and Bitmap
"""
        ),
        MermaidTemplate(
            id: "gitgraph",
            name: "Git Graph",
            category: "Software",
            icon: "point.3.connected.trianglepath.dotted",
            code: """
gitGraph
    commit id: "init"
    branch feature/editor
    checkout feature/editor
    commit id: "syntax-highlight"
    commit id: "live-preview"
    checkout main
    merge feature/editor tag: "v1.0"
    branch feature/export-750dpi
    commit id: "tiff-png-jpeg"
    checkout main
    merge feature/export-750dpi tag: "v1.1"
"""
        ),
        MermaidTemplate(
            id: "pie",
            name: "Pie Chart",
            category: "Analytics",
            icon: "chart.pie",
            code: """
pie showData
    title Export Format Distribution
    "PNG (300-600 DPI)" : 48
    "TIFF (Publication)" : 27
    "JPEG (Presentations)" : 15
    "Vector SVG" : 10
"""
        ),
        MermaidTemplate(
            id: "timeline",
            name: "Timeline",
            category: "Planning",
            icon: "calendar.day.timeline.left",
            code: """
timeline
    title Architecture Evolution
    2024 : Initial Monolith : SQL Database
    2025 : Microservices : API Gateway : Distributed Cache
    2026 : Edge Computing : Generative AI : Full Observability
"""
        ),
        MermaidTemplate(
            id: "journey",
            name: "User Journey",
            category: "UX & Product",
            icon: "figure.walk",
            code: """
journey
    title Researcher Workflow
    section Creation
      Open MermaidStudio: 5: User
      Write diagram: 5: User
      Adjust theme and style: 4: User
    section Publication
      Export TIFF at 600 DPI: 5: User
      Insert into LaTeX article: 5: User
"""
        ),
        MermaidTemplate(
            id: "quadrant",
            name: "Quadrant Chart",
            category: "Analytics",
            icon: "square.grid.2x2",
            code: """
quadrantChart
    title Feature Prioritization
    x-axis Low Effort --> High Effort
    y-axis Low Impact --> High Impact
    quadrant-1 Plan
    quadrant-2 Do Now
    quadrant-3 Delegate / Defer
    quadrant-4 Quick Wins
    Real Time: [0.25, 0.90]
    750 DPI Export: [0.40, 0.85]
    Hand-Drawn Mode: [0.20, 0.65]
    Cloud Sync: [0.85, 0.70]
"""
        ),
        MermaidTemplate(
            id: "c4",
            name: "C4 Architecture",
            category: "Architecture & Processes",
            icon: "building.columns",
            code: """
C4Context
    title System Context Diagram
    Person(user, "User", "Designer or Engineer")
    System(app, "MermaidStudio", "Native macOS app for editing and export")
    System_Ext(clipboard, "macOS Clipboard", "Quick transfer to Keynote/Word")
    System_Ext(fs, "File System", ".mermaid.txt files and HD figures")

    Rel(user, app, "Edits in real time")
    Rel(app, clipboard, "Copies PNG/TIFF")
    Rel(app, fs, "Saves diagrams and figures")
"""
        ),
        MermaidTemplate(
            id: "xychart",
            name: "XY Chart",
            category: "Analytics",
            icon: "chart.xyaxis.line",
            code: """
xychart-beta
    title "Performance by Resolution (DPI)"
    x-axis [300, 400, 500, 600, 750]
    y-axis "Relative Sharpness" 0 --> 100
    bar [65, 76, 85, 93, 100]
    line [65, 76, 85, 93, 100]
"""
        ),
        MermaidTemplate(
            id: "sankey",
            name: "Sankey Diagram",
            category: "Data",
            icon: "wind",
            code: """
sankey-beta
    Mermaid Code,Render SVG,100
    Render SVG,Preview,40
    Render SVG,PNG / TIFF,35
    Render SVG,JPEG,15
    Render SVG,Clipboard,10
"""
        )
    ]

    static let snippets: [MermaidSnippet] = [
        MermaidSnippet(title: "Subgraph", code: "\nsubgraph Title\n    direction TB\n    A1 --> A2\nend\n"),
        MermaidSnippet(title: "Sequence Note", code: "\nNote right of Participant: Note text\n"),
        MermaidSnippet(title: "Alt / Else Block", code: "\nalt Condition A\n    A->>B: Message 1\nelse Condition B\n    A->>B: Message 2\nend\n"),
        MermaidSnippet(title: "Node Style", code: "\nstyle NodeID fill:#2563eb,stroke:#1e40af,stroke-width:2px,color:#ffffff\n"),
        MermaidSnippet(title: "CSS Class (classDef)", code: "\nclassDef highlight fill:#fef08a,stroke:#ca8a04,stroke-width:2px,color:#1f2937;\nclass NodeA,NodeB highlight;\n"),
        MermaidSnippet(title: "Mermaid Comment", code: "\n%% Explanatory comment\n")
    ]

    static let elements: [DiagramElement] = [
        DiagramElement(id: "process", name: "Process", icon: "square",
                       template: "%ID%[Process]"),
        DiagramElement(id: "decision", name: "Decision", icon: "diamond",
                       template: "%ID%{Decision?}"),
        DiagramElement(id: "terminal", name: "Start / End", icon: "capsule",
                       template: "%ID%([Start / End])"),
        DiagramElement(id: "database", name: "Database", icon: "cylinder",
                       template: "%ID%[(Database)]"),
        DiagramElement(id: "subroutine", name: "Subroutine", icon: "curlybraces",
                       template: "%ID%[[Subroutine]]"),
        DiagramElement(id: "circle", name: "Circle", icon: "circle",
                       template: "%ID%((Circle))"),
        DiagramElement(id: "hexagon", name: "Hexagon", icon: "hexagon",
                       template: "%ID%{{Hexagon}}"),
        DiagramElement(id: "arrow", name: "Arrow", icon: "arrow.right",
                       template: "%FROM% --> %ID%[New Step]"),
        DiagramElement(id: "dashed-arrow", name: "Dashed Arrow", icon: "arrow.right.to.line",
                       template: "%FROM% -.-> %ID%[New Step]"),
        DiagramElement(id: "thick-arrow", name: "Thick Arrow", icon: "arrow.right.circle",
                       template: "%FROM% ==> %ID%[New Step]"),
        DiagramElement(id: "line", name: "Line", icon: "line.horizontal.3",
                       template: "%FROM% --- %ID%[New Step]")
    ]
}
