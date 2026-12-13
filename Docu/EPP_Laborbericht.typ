// =============================================================================
// PAIND THESIS TEMPLATE v2 (Typst)
// Formatted according to PAIND_Hauptdokument (HSLU Hochschule Luzern)
// =============================================================================

// Document & Page Setup
#set page(
  paper: "a4",
  margin: (top: 3cm, bottom: 2.5cm, left: 2.5cm, right: 2.5cm),
  header: context {
    // Hide header on the title page (page 1)
    if counter(page).get().first() > 1 {
      grid(
        columns: (1fr, auto),
        align: (left + horizon, right + horizon),
        text(9pt, fill: luma(100), font: "Liberation Sans", weight: "medium")[HSLU Hochschule Luzern],
        text(9pt, fill: luma(100), font: "Liberation Sans")[EPP - Laborbericht]
      )
      v(-0.5em)
      line(length: 100%, stroke: 0.5pt + luma(180))
    }
  },
  footer: context {
    if counter(page).get().first() > 1 {
      align(right, text(9pt, fill: luma(100))[#counter(page).get().first()])
    }
  }
)

#set text(
  font: "Liberation Serif",
  size: 11pt,
  lang: "en",
  region: "CH"
)

#set par(
  justify: true,
  leading: 0.65em,
  first-line-indent: 0pt
)

// Heading Formatting (Corrected block spacing arguments)
#set heading(numbering: "1.1.1")

#show heading: it => block(below: 1.0em, above: 1.2em)[
  #set text(font: "Liberation Sans", weight: "bold", fill: rgb("#000000"))
  #if it.level == 1 {
    v(0.5em)
    text(1.6em)[#it]
  } else if it.level == 2 {
    text(1.3em)[#it]
  } else if it.level == 3 {
    text(1.1em)[#it]
  } else {
    text(1.0em, style: "italic")[#it]
  }
]


// Codeblöcke einfärben
#show raw.where(block: true): set text(size: 8.5pt)
#show raw.where(block: true): set block(fill: luma(246), inset: 7pt, radius: 2pt, width: 100%)
// =============================================================================
// 1. TITLE PAGE
// =============================================================================

#align(top + left)[
  #grid(
    columns: (1fr, auto),
    align: (left, right),
    text(22pt, weight: "bold", font: "Liberation Sans")[HSLU],
    text(16pt, weight: "bold", font: "Liberation Sans")[Hochschule\ Luzern]
  )
]

#v(3cm)

#align(center)[
  #text(26pt, weight: "bold", font: "Liberation Sans")[EPP Laborbericht]
  
  #v(0.5em)
  #text(16pt, style: "italic", fill: luma(80))[Low-Power-Optimierungen auf LPC804 und tinyK22]
  
  #v(1.5em)
  #rect(width: 60%, stroke: 0.5pt + luma(150), inset: 8pt, radius: 2pt)[
    #text(12pt, weight: "bold")[Arbeitstyp: Semesterleistung]
  ]
]

#v(4cm)

#align(bottom + left)[
  #grid(
    columns: (auto, 1fr),
    row-gutter: 12pt,
    column-gutter: 15pt,
    [*Supervisor:*], [Prof. Erich Styger],
    [*Authors:*], [Christoph Messerli, Luca Burkhardt, Noah Listemann],
    [*Institution:*], [HSLU Hochschule Luzern],
    [*Submission Date:*], [18/12/2026]
  )
]

#pagebreak()

// =============================================================================
// 2. ABSTRACT
// =============================================================================

= Abstract
AWASDAWDdawdawd


#v(1em)
*Keywords:* Cylindrical Grid Detection, 6DoF Pose Estimation, OpenCV, Perspective Distortion, Adaptive Least Squares Matching.

#pagebreak()

// =============================================================================
// 3. TABLE OF CONTENTS
// =============================================================================

#outline(
  title: [Table of Contents],
  indent: 1.5em,
  depth: 3
)

#pagebreak()

// =============================================================================
// MAIN CONTENT SECTIONS
// =============================================================================

= Versuchsaufbau und Messmethode
Test for GitPushPUSHTEST

// Abschnitt mit der Taktfrequenz und Speisespannung
// Finden der optimalen parameter
#include "sections/takt_vdd.typ"

// Optimierung des Busy-Waits mit sleep modes
#include "sections/sleep_modes.typ"



= Summary / Final Word
Concluding summary of project achievements and final performance benchmarks.

#pagebreak()

// =============================================================================
// BACK MATTER: GLOSSARY, LISTS & BIBLIOGRAPHY
// =============================================================================

= Glossary
#table(
  columns: (1fr, 3fr),
  align: (left, left),
  stroke: 0.5pt + luma(200),
  fill: (x, y) => if y == 0 { luma(240) } else { none },
  [*Term*], [*Description*],
  [PnP], [XXX],
  [ALSM], [XXX],
  [ROI], [XXX],
  [HSLU], [XXX]
)

#v(2em)

// List of Figures (Image Table)
#outline(
  title: [List of Figures],
  target: figure.where(kind: image)
)

#v(2em)

// List of Tables
#outline(
  title: [List of Tables],
  target: figure.where(kind: table)
)

#pagebreak()

// Bibliography / Citations
= Bibliography

#block(inset: 10pt, fill: luma(245), radius: 4pt)[
  #text(9pt, style: "italic")[
    *Note:* To link a `.bib` file in Typst, place `references.bib` in the same folder and use `#bibliography("references.bib", style: "ieee")`. Below is an example reference list.
  ]
]

+ Berveglieri, A., & Tommaselli, A. M. G. (2018). Reconstruction of Cylindrical Surfaces Using Digital Image Correlation. *Sensors*, 18(12), 4183.
+ Li, X., Shi, Z., Guo, D., & He, S. (2013). Reconstruct Algorithm of 2D Barcode for Reading the QR Code on Cylindrical Surface. *Xiamen University*.
+ Zappar Ltd. (2020). *ZapBox: 6DoF Mixed Reality Kit Architecture and Passive Controller Tracking*.

#pagebreak()

// Appendix & Declaration
= Appendix
Additional experimental raw data, code snippets (`CylinderPosePacket.cs`, `detect_cylindrical_grid.py`), and camera calibration parameters.

#v(2em)

= Declaration on Oath

I hereby declare under oath that I have written this thesis independently and without unauthorized assistance, and that I have used no other sources or aids than those indicated.

#v(4cm)

#grid(
  columns: (1fr, 1fr),
  align: (left, left),
  [Lucerne, #datetime.today().display("[day].[month].[year]")\ #line(length: 80%, stroke: 0.5pt)\ Place & Date],
  [#line(length: 80%, stroke: 0.5pt)\ Signature]
)

#pagebreak()

// =============================================================================
// TYPST USAGE GUIDE & FORMATTING EXAMPLES (Remove before final submission)
// =============================================================================

#block(fill: rgb("#f0f7ff"), stroke: 1pt + rgb("#0066cc"), inset: 12pt, radius: 4pt)[
  #text(12pt, weight: "bold", fill: rgb("#0066cc"))[Typst Formatting & Syntax Guide]
  
  This section demonstrates how to format headings, citations, math formulas, figures, and tables in Typst for your thesis.
]

== Headings & Structure
Use `=` for Level 1 headings, `==` for Level 2, `===` for Level 3.

```typst
= Heading 1
== Heading 2
=== Heading 3
```

== Figures & Image Tables
Embed figures and reference them dynamically using `@fig-label`:

```typst
#figure(
  image("path/to/image.png", width: 80%),
  caption: [Cylindrical grid detection with fitted ellipses and generator lines.]
) <fig-cylgrid>

As shown in @fig-cylgrid, horizontal ellipses are fitted in green...
```

== Mathematical Equations
In-line math uses `$x^2 + y^2 = r^2$`, and block math uses centered dollar signs:

$
P(x, y) = b_1 + b_2 x + b_3 y + b_4 x^2
$

== Code Blocks
Use triple backticks with syntax highlighting:

```python
import cv2
import numpy as np

def detect_grid(frame):
    gray = cv2.cvtColor(frame, cv2.COLOR_BGR2GRAY)
    return gray
```
