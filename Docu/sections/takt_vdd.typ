// =============================================================================
// Abschnitt: Taktfrequenz und Speisespannung
// Daten:  Docu/measurements/clock/Messungen_Clock.xlsx
// Plots:  python Docu/plots/plot_clock.py  ->  Docu/img/clock_*.svg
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

// Codeblöcke (nur in diesem Abschnitt)
#show raw.where(block: true): set text(size: 8.5pt)
#show raw.where(block: true): set block(fill: luma(246), inset: 7pt, radius: 2pt, width: 100%)

= Taktfrequenz und Speisespannung

== Ziel und Vorgehen

Untersucht wird, wie Taktfrequenz und Speisespannung die Energie pro Rechenaufgabe beeinflussen.
Die Leistungsaufnahme eines Mikocontrollers kann mit folgender Gleichung beschrieben werden:
$
P = C V^2 f + V I_"leak"
$

Als Last dient ein Selection Sort über 15 Elemente mit fester Iterationszahl (LPC804: 258, tinyK22: 7980), kalibriert auf rund 100~ms beim höchsten Takt. Ein GPIO-Trigger umschliesst ausschliesslich die Rechenarbeit; die anschliessende Pause (Busy-Wait) wird separat mit invertiertem Trigger erfasst. Gemessen wird mit dem MCU-Link Pro (LinkServer, 50~kS/s). Dauer, Strom und Energie werden pro Trigger-Fenster aus den Rohdaten bestimmt, mit der gemessenen Spannung $U$ gilt $E_"Job" = U dot I dot t_"Job"$. Die Streuung zwischen den Fenstern ist klein, daher wird jede Konfiguration einmal gemessen.	@vorlesungsfolien

== LPC804

Die Taktvarianten werden in `main.c` nach `BOARD_InitBootClocks()` gesetzt; pro Messung ist genau eine Zeile aktiv (@lst-clk-lpc804). 15, 12 und 9~MHz entstehen durch Umstellen des FRO (intern halbiert), die tieferen Takte über den Core-Teiler bei 15~MHz. `SystemCoreClock` wird nachgeführt, da die McuLib-Delays darauf basieren.

#figure(
```c
BOARD_InitBootClocks();                      // 15 MHz (FRO 30 MHz / 2)
CLOCK_SetFroOscFreq(kCLOCK_FroOscOut24M);    // 12 MHz
CLOCK_SetFroOscFreq(kCLOCK_FroOscOut18M);    //  9 MHz
CLOCK_SetCoreSysClkDiv(2U);                  // 7.5 MHz
CLOCK_SetCoreSysClkDiv(4U);                  // 3.75 MHz
CLOCK_SetCoreSysClkDiv(10U);                 // 1.5 MHz
SystemCoreClock = CLOCK_GetCoreSysClkFreq();
```,
  caption: [LPC804: Taktkonfiguration in `main.c`.],
) <lst-clk-lpc804>

#figure(
  tbl(
    columns: 7,
    align: (right, left, right, right, right, right, right),
    [*f [MHz]*], [*Erzeugung*], [*U [V]*], [*$t_"Job"$ [ms]*], [*I [mA]*], [*P [mW]*], [*$E_"Job"$ [mJ]*],
    [15],   [FRO 30~MHz / 2],       [3.29], [99.9],  [1.84], [6.05], [0.60],
    [12],   [FRO 24~MHz / 2],       [3.29], [124.8], [1.54], [5.06], [0.63],
    [9],    [FRO 18~MHz / 2],       [3.29], [166.3], [1.24], [4.08], [0.68],
    [7.5],  [15~MHz, Core-Teiler 2],  [3.29], [199.8], [1.21], [3.99], [0.80],
    [3.75], [15~MHz, Core-Teiler 4],  [3.29], [399.5], [0.89], [2.93], [1.17],
    [1.5],  [15~MHz, Core-Teiler 10], [3.29], [998.9], [0.70], [2.30], [2.29],
    [15],   [FRO 30~MHz / 2],       [1.77], [99.9],  [1.59], [2.81], [0.28],
    [7.5],  [15~MHz, Core-Teiler 2],  [1.77], [199.7], [0.98], [1.74], [0.35],
    [1.5],  [15~MHz, Core-Teiler 10], [1.77], [998.7], [0.48], [0.85], [0.85],
  ),
  caption: [LPC804: Messwerte pro Job bei 3.29~V und 1.77~V.],
) <tab-clk-lpc804>

#figure(
  image("../img/clock_lpc804.svg", width: 100%),
  placement: auto,
  caption: [LPC804: (a) Stromaufnahme bei 3.3~V für FRO-Umstellung und Core-Teiler, (b) Energie pro Job bei 3.3~V und 1.8~V (nominal; gemessen 3.29~V bzw. 1.77~V).],
) <fig-clk-lpc804>

#figure(
  gui("../img/gui_lpc804_15MHz.png", "../img/gui_lpc804_1_5MHz.png", [15~MHz], [1.5~MHz]),
  placement: auto,
  caption: [LinkServer-GUI, LPC804 bei 3.3~V: je ein Job (markiertes Trigger-Fenster). Linie: Mittelwert, Band: Min/Max; y-Achse automatisch skaliert. Statuszeile: (a) 1.84~mA, 167~nWh = 0.60~mJ, (b) 0.70~mA, 634~nWh = 2.28~mJ.],
) <fig-gui-lpc804>

- *Takt:* Die Energie pro Job sinkt mit steigendem Takt, von 2.29~mJ bei 1.5~MHz auf 0.60~mJ bei 15~MHz (Faktor 3.8, @fig-gui-lpc804). Bei zehnfachem Takt steigt der Strom nur von 0.70 auf 1.84~mA, die Laufzeit sinkt dagegen proportional. Der frequenzunabhängige Grundstrom wirkt bei tiefem Takt entsprechend länger.
- *Art der Taktreduktion:* 7.5~MHz über den Core-Teiler benötigt mit 1.21~mA praktisch gleich viel Strom wie 9~MHz über die FRO-Umstellung (1.24~mA), da der FRO beim Teiler weiterhin mit 30~MHz läuft (@fig-clk-lpc804 a).
- *Speisespannung:* Bei 1.77~V statt 3.29~V sinkt die Leistung bei unveränderter Laufzeit auf 46~% (15~MHz), 44~% (7.5~MHz) bzw. 37~% (1.5~MHz). Das liegt zwischen rein quadratischem (29~%) und linearem Verhalten (54~%). Die Energie pro Job halbiert sich damit etwa.

== tinyK22

Beim tinyK22 ersetzt je eine Konfigurationsfunktion des SDK den Aufruf `BOARD_InitBootClocks()` (@lst-clk-tinyk22). `CLOCK_SetOutDiv` setzt die Teiler für Core, Bus, FlexBus und Flash (Registerwert = Teiler − 1); `SystemCoreClock` wird wie beim LPC804 nachgeführt.

#figure(
```c
BOARD_BootClockHSRUN();                           // 120 MHz
BOARD_BootClockRUN();                             //  80 MHz
BOARD_BootClockRUN(); CLOCK_SetOutDiv(1,1,3,3);   //  40 MHz
BOARD_BootClockRUN(); CLOCK_SetOutDiv(3,3,3,3);   //  20 MHz
BOARD_BootClockVLPR();                            //   4 MHz
SystemCoreClock = CLOCK_GetCoreSysClkFreq();
```,
  caption: [tinyK22: Taktkonfiguration in `main.c`.],
) <lst-clk-tinyk22>

#figure(
  tbl(
    columns: 7,
    align: (right, left, right, right, right, right, right),
    [*f [MHz]*], [*Modus*], [*U [V]*], [*$t_"Job"$ [ms]*], [*I [mA]*], [*P [mW]*], [*$E_"Job"$ [mJ]*],
    [120], [HSRUN, PLL 120 MHz], [3.22], [100.6],  [31.98], [103.0], [10.36],
    [80],  [RUN, PLL 80 MHz],    [3.25], [150.9],  [20.50], [66.6],  [10.06],
    [40],  [RUN, 80~MHz / 2],    [3.27], [301.8],  [13.72], [44.9],  [13.54],
    [20],  [RUN, 80~MHz / 4],    [3.27], [603.5],  [9.54],  [31.2],  [18.83],
    [4],   [VLPR, IRC 4 MHz],    [3.29], [3051.3], [1.86],  [6.1],   [18.68],
  ),
  caption: [tinyK22: Messwerte pro Job.],
) <tab-clk-tinyk22>

#figure(
  image("../img/clock_tinyk22.svg", width: 100%),
  placement: auto,
  caption: [tinyK22: (a) Stromaufnahme, (b) Energie pro Job, jeweils mit Betriebsmodus.],
) <fig-clk-tinyk22>

#figure(
  gui("../img/gui_tinyk22_80MHz.png", "../img/gui_tinyk22_4MHz.png", [80~MHz (RUN)], [4~MHz (VLPR)]),
  placement: auto,
  caption: [LinkServer-GUI, tinyK22: je ein Job (markiertes Trigger-Fenster). Linie: Mittelwert, Band: Min/Max; y-Achse automatisch skaliert. Statuszeile: (a) 20.53~mA, 2.79~µWh = 10.04~mJ, (b) 1.86~mA, 5.18~µWh = 18.65~mJ.],
) <fig-gui-tinyk22>

- *Optimum bei 80~MHz:* Die Energie pro Job ist bei 80~MHz minimal (10.06~mJ). HSRUN liegt 3~% höher, da der Strom bei 50~% mehr Takt um 56~% steigt.
- *Teiler:* Bei 40~MHz sinkt der Strom nur um 33~% (20.50 auf 13.72~mA), da die PLL weiterhin mit 80~MHz läuft. Die Energie pro Job steigt dadurch um 35~% (40~MHz) bzw. 87~% (20~MHz).
- *VLPR:* Der Strom sinkt auf 1.86~mA (–91~% gegenüber 80~MHz), die Energie pro Job liegt mit 18.68~mJ jedoch 86~% über dem Optimum (@fig-gui-tinyk22).

== Vergleich und Energie pro Periode

Pro Periode folgt auf jeden Job eine Pause mit Busy-Wait (LPC804: 5.9–6.1~s, tinyK22: 3.5~s). @tab-clk-period stellt jeweils den effizientesten und den tiefsten Takt gegenüber.

#figure(
  tbl(
    columns: 6,
    align: (left, right, right, right, right, right),
    [*MCU*], [*f [MHz]*], [*$E_"Job"$ [mJ]*], [*$E_"Pause"$ [mJ]*], [*$E_"Periode"$ [mJ]*], [*Anteil Job*],
    [LPC804],  [15],  [0.60],  [33.52],  [34.13],  [1.8 %],
    [LPC804],  [1.5], [2.29],  [14.62],  [16.91],  [13.6 %],
    [tinyK22], [80],  [10.06], [231.36], [241.41], [4.2 %],
    [tinyK22], [4],   [18.68], [21.07],  [39.75],  [47.0 %],
  ),
  caption: [Energie pro Periode (Job + Pause mit Busy-Wait) bei 3.3~V.],
) <tab-clk-period>

Beide MCUs zeigen dasselbe Muster: Pro Job ist der höchste effiziente Takt optimal (LPC804: 15~MHz, tinyK22: 80~MHz). Über die ganze Periode dominiert jedoch die Pause mit 96–98~% der Energie. Mit Busy-Wait ist deshalb der tiefste Takt pro Periode günstiger (LPC804: –50~%, tinyK22: –84~%), was jedoch nur die Wartezeit optimiert. Den grössten Hebel bietet die Kombination aus Job beim effizientesten Takt und Pause im Sleep-Modus.

== Hinweise zur Messung

- Der LPC804 wird durch ein festes `-O0` in `CMakeLists.txt` unoptimiert gebaut, der tinyK22 mit `-Os`. Absolute Werte sind daher nur innerhalb einer MCU vergleichbar, eine Anpassung des Optimierungslevels wurde nicht vorgenommen.
- Die Busy-Wait-Delays beim LPC804 sind nicht kalibriert (Pause 5.9~s statt 3.5~s). Für die Periodenwerte wurde die gemessene Dauer verwendet.
#pagebreak()
