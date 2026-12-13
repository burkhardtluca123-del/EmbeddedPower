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
  lang: "de",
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
    [*Submission Date:*], [13/12/2026]
  )
]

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

== Messgerät
Als Messgerät dient der MCU-Link Pro. Der MCU-Link Pro vereint gleich 3 Geräte: Eine Debugg-Probe, ein Strommessgerät und ein LPC804 Mikocontroller zur Peripherieemulation. @mcuLinkPro

Der Messbereich für die integrierte Strommessung kann zwischen 200nA bis 50mA oder 10uA bis 350 mA umgeschalten werden. 
Da beide Testgeräte einen tiefen Stromverbrauch haben, reicht der Bereich bis 50mA aus. 
Die Auflösung ist 200nA im Messbereich von 200nA bis 400nA, danach 5uA im Messbereich bis 50mA mit einer Genauigkeit von 1%.

Ist der MCU-Link Pro mit dem Host-PC verbunden kann mit dem Befehl `Linkserver mesure gui` die Strommessung im GUI-Betrieb gestartet werden.
Beim Start wird die Konfigurationsseite wie folgt angezeigt: 
#figure(
  image("img/GUI.png", width: 70%),
  caption: [GUI der Strommessung]
) <fig-gui>
#pagebreak()

== Die DUT's "Device under Test"
#grid(
  columns: (1fr, 1fr),
  gutter: 1em,

  [=== LPC804
  Der LPC804 ist direkt auf dem MCU-Link Pro integriert. Um den LPC804 messen und programmieren zu können, müssen die Verbindungen wie in nachfolgender Abbildung ersichtlich, erstellt werden. Das Fachbandkabel ist dabei die SWD-Verbindung, der rote Draht die Verbindung von Stromversorgung zur Strommessung und der gelbe Draht die Verbindung von Strommessung zum Stromanschluss des LPC's. Der schwarze Draht wird nicht benötigt, da intern die Masseverbindung bereits gegeben ist. Für die Versorung des LPC's mit 1.8V muss ledeglich der rote Draht auf der linken Seite auf "1.8V" umgesteckt werden. 
  #figure(
    image("img/LPC804.jpg", width: 100%),
    caption: [Messaufbau für den LPC804]
  ) <fig-lpc804>
  ],[
  === tinyK22
  Der tinyK22 wird über einen seperate USB-Anschluss programmiert. (Im Bild das rote Kabel). 
  Die Speisung wird über den roten Draht bei 3.3 V abgegriffen und über den Stromsensor und dem gelben Draht an den tinyK22 auf Pin 41 weitergeleitet. Zusätzlich wird Masse auf Pin 40 angeschlossen.
  *Wichtig:* Damit die Messung korrekt ist, muss sichergestellt sein, dass die Speisung über die Programmierverbindung getrennt ist und der tinyK22 ausschliesslich über den MCU-Link Pro gespiesen wird.
  #figure(
    image("img/tinyK22.jpg", width:100%),
    caption: [Messaufbau für den tinyK22]
  ) <fig-k22>
  ],
)
#pagebreak()
// ===========================================================================
// Abschnitt mit der Taktfrequenz und Speisespannung
// Finden der optimalen parameter
#include "sections/takt_vdd.typ"

// Optimierung des Busy-Waits mit sleep modes
#include "sections/sleep_modes.typ"

// ===========================================================================

= Reflexion

#pagebreak()

// =============================================================================
// BACK MATTER: GLOSSARY, LISTS & BIBLIOGRAPHY
// =============================================================================

// List of Figures (Image Table)
#outline(
  title: [Abbildungsverzeichnis],
  target: figure.where(kind: image)
)

#v(2em)

// List of Tables
#outline(
  title: [Tabellenverzeichnis],
  target: figure.where(kind: table)
)

#pagebreak()

// Bibliography / Citations
#bibliography("refrences.bib", style: "ieee")