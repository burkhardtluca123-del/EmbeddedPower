// =============================================================================
// Abschnitt: Eliminierung des Busy-Waits
// Daten:  
// Plots:  
// =============================================================================

#let tbl(..args) = table(
  stroke: 0.5pt + luma(200),
  fill: (x, y) => if y == 0 { luma(240) } else { none },
  ..args,
)

// Zwei LinkServer-GUI-Screenshots nebeneinander mit (a)/(b)-Beschriftung
#let gui(a, b, la, lb) = grid(
  columns: 2, column-gutter: 8pt, row-gutter: 4pt,
  image(a, width: 100%), image(b, width: 100%),
  text(9pt)[(a) #la], text(9pt)[(b) #lb],
)

// Codeblöcke
#show raw.where(block: true): set text(size: 8.5pt)
#show raw.where(block: true): set block(fill: luma(246), inset: 7pt, radius: 2pt, width: 100%)

= Eliminierung des Busy-Waits

== Problemstellung Busy-Wait

== Bare-Metal Energiesparmodi

=== LPC804: Sleep, Deep-Sleep & Self-Wake-up Timer (WKT)

=== tinyK22: WAIT, STOP und Very Low Power Stop (VLPS)

== FreeRTOS Integration & Tickless Idle

== Messergebnisse und Vergleich der Pausen-Modi
