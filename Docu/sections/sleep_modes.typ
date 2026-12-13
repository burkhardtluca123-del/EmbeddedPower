// =============================================================================
// Abschnitt: Eliminierung des Busy-Waits (Sleep-Modi)
// Daten:  Docu/measurements/lowpower/Messungen_LowPower.xlsx
// Plots:  python Docu/plots/plot_lowpower.py  ->  Docu/img/lowpower_*.svg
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

= Eliminierung des Busy-Waits (Sleep-Modi)

== Ziel und Vorgehen

In den vorangegangenen Untersuchungen zur aktiven Optimierung wurde gezeigt, dass für die Ausführung einer Rechenaufgabe (*Job*) das Prinzip *„Race to Sleep“* bei der höchsten effizienten Taktfrequenz (15~MHz beim LPC804) am energieeffizientesten ist. Dennoch verdeutlichte die Betrachtung der Gesamtperiode, dass die anschliessende Pause bei aktiver Warteschleife (`McuWait_WaitOSms`) für 96~\% bis 98~\% der gesamten Energie verantwortlich ist, da der Prozessor mit ca. 1.80~mA auf vollem Takt weiterläuft.

In diesem Abschnitt liegt der Fokus deshalb auf der **Passiven Optimierung**: Der Ruhestrom während der Pausenzeit ($t_"Pause" approx 1.0$ s) soll durch den gezielten Einsatz der integrierten Schlafmodi des Microcontrollers minimiert werden. Da die Recheneffizienz des Arbeitsjobs bereits optimiert wurde, steht hier nicht mehr die Rechenenergie pro Aufgabe im Vordergrund, sondern die **maximale Absenkung des Pausenstroms ($I_"Pause"$) und der mittleren Stromaufnahme ($I_"avg"$)**.

Zur deterministischen Steuerung der Pausendauer wird der **Self-Wake-up Timer (WKT)** genutzt, welcher vom ultra-stromsparmässigen 1-MHz-Low-Power-Oszillator (LPOsc) getaktet wird. Vor den Messungen wurde das künstliche Verzögerungsglied `McuWait_WaitOSms(500)` aus `workerJob()` entfernt, sodass der GPIO-Trigger-Impuls ausschliesslich die reine Ausführungszeit des Selection-Sorts umschliesst und die Pausenphase exakt erfasst wird.

== LPC804

=== Code-Implementierung und Modus-Wahl

Auf dem LPC804 werden die verschiedenen Energiesparmodi über das Modul `LowPower.c` / `LowPower.h` angesteuert. In der Hauptschleife der Anwendung (`application.c`) wird die aktive Warteschleife durch den Aufruf `LP_EnterLowPowerMode()` ersetzt (@lst-lp-lpc804-app).

#figure(
```c
/* In LowPower.h: Auswahl des gewünschten Modus */
#define LP_LOW_POWER_MODE   LP_MODE_POWER_DOWN // LP_MODE_SLEEP, LP_MODE_DEEP_SLEEP, LP_MODE_POWER_DOWN

/* In application.c: Ersetzen von Busy-Wait durch Schlafmodus */
static void bareMetal(void) {
  for(;;) {
    workerJob();
    LP_EnterLowPowerMode(); /* Versetzt MCU für 1.0 s in den Schlafmodus */
  }
}
```,
  caption: [LPC804: Einbindung des Schlafmodus in der Hauptschleife (`application.c`).],
) <lst-lp-lpc804-app>

Vor dem Eintritt in den Schlafzustand führt `LP_PreEnterLowPower()` eine automatische Software-Optimierung durch: Der Hauptoszillator (FRO) wird von 30~MHz auf 18~MHz (9~MHz CPU-Takt) heruntergeschaltet (@lst-lp-lpc804-pre). Dadurch schwingen die weiterlaufenden Taktbäume im einfachen Sleep-Modus langsamer, was den Ruhestrom zusätzlich senkt. Nach dem Aufwachen stellt `LP_RestoreAfterWakeup()` (`BOARD_InitBootClocks()`) unmittelbar wieder den vollen 15-MHz-Takt für den nächsten Rechenjob her.

#figure(
```c
void LP_PreEnterLowPower(void) {
  LP_ConfigureWakeUpSource();

  /* FRO vor dem Schlafen auf 18 MHz (9 MHz CPU) drosseln */
  POWER_DisablePD(kPDRUNCFG_PD_FRO_OUT);
  POWER_DisablePD(kPDRUNCFG_PD_FRO);
  CLOCK_SetMainClkSrc(kCLOCK_MainClkSrcFro);
  CLOCK_SetFroOscFreq(kCLOCK_FroOscOut18M);
}
```,
  caption: [LPC804: Automatisches Heruntertakten des Oszillators vor dem Schlafzustand (`LowPower.c`).],
) <lst-lp-lpc804-pre>

=== Messergebnisse und vergleichende Analyse

Die Messung erfolgte mit dem MCU-Link Pro bei $U = 3.29$ V mit einer eingestellten Pausendauer von $t_"Pause" = 1.0$ s. In @tab-lp-lpc804 sind die gemessenen Ströme und die prozentuale Reduktion gegenüber der Referenzmessung (Busy-Wait) zusammengefasst.

#figure(
  tbl(
    columns: 7,
    align: (left, right, right, right, right, right, right),
    [*Modus*], [*U [V]*], [*$t_"Pause"$ [s]*], [*$I_"Pause"$ [µA]*], [*$I_"avg"$ [µA]*], [*$P_"Pause"$ [mW]*], [*Reduktion $I_"Pause"$*],
    [Busy-Wait (Referenz)], [3.29], [1.0], [1800], [1820.00], [5.92], [Ref (0 %)],
    [Sleep (ARM WFI)],       [3.29], [1.0], [710],  [841.60],  [2.34], [–60.6 %],
    [Deep-Sleep],            [3.29], [1.0], [325],  [498.33],  [1.07], [–81.9 %],
    [Power-Down],            [3.29], [1.0], [220],  [410.78],  [0.72], [–87.8 %],
  ),
  caption: [LPC804: Gemessene Stromaufnahme und Leistung in der Pausenphase sowie Mittelwert über die gesamte Periode ($U = 3.29~V$).],
) <tab-lp-lpc804>

Die visuellen Signalverläufe aus dem LinkServer GUI (@fig-gui-lp-lpc804-1 und @fig-gui-lp-lpc804-2) verdeutlichen den drastischen Unterschied zwischen den einzelnen Betriebszuständen:

#figure(
  gui("../img/BusyMcuWait_1800uA.png", "../img/LP_MODE_SLEEP_710uA.png", [Busy-Wait (~1800~µA)], [Sleep Mode (~710~µA)]),
  placement: auto,
  caption: [LinkServer-GUI, LPC804 bei 3.3~V: (a) Busy-Wait mit nahezu unverändert hohem Ruhestrom, (b) Sleep-Modus per WFI.],
) <fig-gui-lp-lpc804-1>

#figure(
  gui("../img/LP_MODE_DEEP_SLEEP_325uA.png", "../img/LP_MODE_POWER_DOWN_220uA.png", [Deep-Sleep Mode (~325~µA)], [Power-Down Mode (~220~µA)]),
  placement: auto,
  caption: [LinkServer-GUI, LPC804 bei 3.3~V: (a) Deep-Sleep Mode, (b) Power-Down Mode mit minimaler Stromaufnahme.],
) <fig-gui-lp-lpc804-2>

- *Visueller Signalverlauf:* Während bei Busy-Wait (@fig-gui-lp-lpc804-1 a) kaum ein Unterschied zwischen Arbeits- und Pausenphase sichtbar ist, entstehen durch die Schlafmodi prägnante Rechteckimpulse. Der Rechen-Job sticht klar hervor, während der Strom in der Pause steil abfällt.
- *Sleep Mode (`LP_MODE_SLEEP`):* Durch die Ausführung des `WFI`-Befehls (*Wait For Interrupt*) wird der Takt zum CPU-Kern angehalten. Der Pausenstrom sinkt von 1800~µA auf **710~µA (–60.6 \%)**. Da der FRO-Oszillator und die Peripherie-Taktbäume im Hintergrund weiterlaufen, zahlt sich das Herunterschalten des FRO auf 18~MHz in `LP_PreEnterLowPower()` hier direkt aus.
- *Deep-Sleep Mode (`LP_MODE_DEEP_SLEEP`):* In diesem Modus schaltet die Hardware auch die internen Taktbäume des FRO sowie die analogen Funktionsblöcke (ADC, BOD) ab. Lediglich der LPOsc bleibt für den WKT-Timer aktiv. Der Pausenstrom fällt auf **325~µA (–81.9 \%)**.
- *Power-Down Mode (`LP_MODE_POWER_DOWN`):* Zusätzlich zur Deaktivierung der Taktbäume wird hier auch der interne Flash-Speicher stromlos geschaltet (bei vollem Erhalt der SRAM-Inhalte). Dies reduziert den Ruhestrom auf den Minimalwert von **220~µA (–87.8 \%)**.
- *Reduktion des Gesamtstroms:* Über die gesamte Periode (Job + 1~s Pause) sinkt der mittlere Strom $I_"avg"$ von **1.82~mA bei Busy-Wait auf 410.78~µA im Power-Down Mode**. Das entspricht einer Reduktion der durchschnittlichen Leistungsaufnahme um **77.4 \%**.


== tinyK22

=== Code-Implementierung und Modus-Wahl

Auf dem tinyK22 (NXP Kinetis MK22F51212, ARM Cortex-M4F) wird das Energiesparkonzept über das Modul `LowPower.c` / `LowPower.h` realisiert. Die Hauptschleife in `application.c` steuert dabei in Abhängigkeit des gewählten Modus (`LP_RUN_MODE`, `LP_WAIT_MODE`, `LP_STOP_MODE`) den Übergang in die Pausenphase (@lst-lp-tinyk22-app).

#figure(
```c
/* In LowPower.h: Auswahl des Kinetis-Schlafmodus */
#define LP_LOW_POWER_MODE   LP_STOP_MODE // LP_RUN_MODE, LP_WAIT_MODE, LP_STOP_MODE

/* In application.c: Hauptschleife im Bare-Metal-Betrieb */
static void bareMetal(void) {
  for(;;) {
    workerJob(); /* Ausführung des Selection-Sorts (~100 ms @ 120 MHz) */
#if (LP_LOW_POWER_MODE == LP_RUN_MODE)
    McuWait_WaitOSms(LP_WAIT_TIME_MS); /* Busy-Wait Referenz (1.0 s) */
#else
    LP_EnterLowPowerMode(); /* Versetzt MCU für 1.0 s in WAIT oder STOP */
#endif
  }
}
```,
  caption: [tinyK22: Einbindung der Schlafmodi in der Bare-Metal-Hauptschleife (`application.c`).],
) <lst-lp-tinyk22-app>

Zur präzisen Zeitsteuerung der Pausendauer ($t_"Pause" = 1.0$ s) dient der integrierte **Low-Power Timer 0 (LPTMR0)**. Dieser wird vom internen, stetig aktiven 1-kHz-Low-Power-Oszillator (LPOsc) getaktet, wodurch eine exakte Zeitmessung unabhängig vom Zustand des Hauptprozessors ermöglicht wird (@lst-lp-tinyk22-impl).

#figure(
```c
/* LowPower.c: LPTMR0-Initialisierung und Stop-Modus-Eintritt */
static volatile bool lptmrFired = false;

void LPTMR0_IRQHandler(void) {
  __asm volatile("dsb");
  LPTMR0->CSR |= LPTMR_CSR_TCF_MASK; /* Compare-Flag quittieren */
  lptmrFired = true;
}

#if LP_LOW_POWER_MODE==LP_STOP_MODE
void LP_EnterStopMode(void) {
  status_t status;
  LP_StartLptmr(); /* LPTMR0 auf 1000 ms starten (1 kHz LPO) */

  SMC_PreEnterStopModes();
  status = SMC_SetPowerModeStop(SMC, kSMC_PartialStop);
  SMC_PostExitStopModes();

  /* Nach dem Aufwachen aus dem STOP-Modus den 80-MHz-Systemtakt wiederherstellen */
  BOARD_BootClockRUN();

  while (!lptmrFired) {
    __asm volatile("dsb");
    __asm volatile("wfi");
    __asm volatile("isb");
  }
  LPTMR0->CSR = 0U; /* Timer deaktivieren */
}
#endif
```,
  caption: [tinyK22: LPTMR0-Steuerung und Wiederherstellung des Systemtaktes nach dem STOP-Modus (`LowPower.c`).],
) <lst-lp-tinyk22-impl>

Ein kritischer Aspekt beim Austritt aus dem `STOP`-Modus ist das Re-Initialisieren der Takterzeugung: Beim Eintritt in `SMC_SetPowerModeStop()` schaltet die Kinetis-Hardware den Phasenregelkreis (PLL) ab. Nach dem Aufwachen läuft der Prozessor zunächst auf dem langsameren internen Referenztakt. Durch den Aufruf von `BOARD_BootClockRUN()` unmittelbar nach `SMC_PostExitStopModes()` wird der High-Speed-Takt sofort wiederhergestellt.

=== Messergebnisse und vergleichende Analyse

Die Strommessungen am tinyK22 wurden mit dem MCU-Link Pro bei einer Versorgungsspannung von $U = 3.30$ V und einer Pausendauer von $t_"Pause" = 1.0$ s durchgeführt. Der Arbeitsjob (`workerJob()`) beansprucht bei 80~MHz Taktfrequenz $t_"Job" approx 100$ ms. In @tab-lp-tinyk22 sind die gemessenen Pausenströme, die resultierende mittlere Stromaufnahme $I_"avg"$ sowie die prozentuale Energieeinsparung zusammengefasst.

#figure(
  tbl(
    columns: 7,
    align: (left, right, right, right, right, right, right),
    [*Modus*], [*U [V]*], [*$t_"Pause"$ [s]*], [*$I_"Pause"$*], [*$I_"avg"$ [mA]*], [*$P_"Pause"$ [mW]*], [*Reduktion $I_"Pause"$*],
    [Busy-Wait (Referenz)], [3.30], [1.0], [23.00 mA], [23.00], [75.90], [Ref (0 %)],
    [Wait (ARM WFI)],        [3.30], [1.0], [11.00 mA], [12.09], [36.30], [–52.2 %],
    [Stop (Partial Stop)],   [3.30], [1.0], [440 µA],   [2.49],  [1.45],  [–98.1 %],
  ),
  caption: [tinyK22 (MK22): Gemessene Stromaufnahme und Leistung in der Pausenphase sowie Mittelwert über die gesamte Periode ($U = 3.30V$, $t_"Job" approx 100"ms"$).],
) <tab-lp-tinyk22>

Die Messergebnisse aus dem LinkServer GUI (@fig-gui-lp-tinyk22) belegen die Wirksamkeit der gestuften Energiesparmodi auf dem Kinetis MK22:

#figure(
  grid(
    columns: 3, column-gutter: 6pt, row-gutter: 4pt,
    image("../img/LP_RUN_MODE_TinyK_23mA.png", width: 100%),
    image("../img/LP_WAIT_MODE_tinyK_11mA.png", width: 100%),
    image("../img/LP_STOP_MODE_TinyK_440uA.png", width: 100%),
    text(8pt)[(a) Busy-Wait (~23~mA)],
    text(8pt)[(b) Wait Mode (~11~mA)],
    text(8pt)[(c) Stop Mode (~440~µA)],
  ),
  placement: auto,
  caption: [LinkServer-GUI, tinyK22 bei 3.3~V: (a) Busy-Wait mit durchgehend hoher Stromaufnahme, (b) Wait-Modus per WFI, (c) Partial-Stop-Modus mit minimalem Pausenstrom.],
) <fig-gui-lp-tinyk22>

- *Busy-Wait (`LP_RUN_MODE`):* In der aktiven Warteschleife verbleibt die gesamte MCU bei vollem 80-MHz-Takt. Die Stromaufnahme verharrt kontinuierlich auf **23.00~mA** ($P_"Pause" = 75.90$ mW), da die CPU-Pipeline ununterbrochen NOP-Operationen ausführt.
- *Wait-Modus (`LP_WAIT_MODE`):* Durch Ausführung des ARM-Befehls `WFI` wird der Takt zum Cortex-M4-Kern abgeschaltet. Der Pausenstrom sinkt auf **11.00~mA (–52.2 %)**. Da Peripherie und Oszillatoren weiterlaufen, verbleibt der Ruhestrom höher als beim LPC804.
- *Stop-Modus (`LP_STOP_MODE`):* Im Partial-Stop-Modus werden auch Taktbäume und PLL deaktiviert. Der Pausenstrom fällt auf **440~µA (0.44~mA)** (–98.1 % Reduktion).
- *Aufwachdauer aus dem Stop-Modus:* Die Detailmessung des Austritts aus dem STOP-Modus (@fig_exit_stop_tinyk) zeigt eine kurze Übergangsphase von **ca. 1~ms** ($t_"Wakeup" approx 1.0$ ms bei ~5–7~mA), in der der Oszillator anschwingt und der Systemtakt hochgefahren wird, bevor der Prozessor die volle Arbeitsstromstärke (~20~mA) erreicht.
- *Gesamteffizienz ($I_"avg"$):* Zusammen mit dem 100-ms-Arbeitsjob reduziert sich die mittlere Stromaufnahme von **23.00~mA auf 2.49~mA** im Stop-Modus (Energieeinsparung von **89.2 %**).


#figure(
  image("../img/EXIT_STOP_MODE_TINYK.png", width: 70%),
  placement: auto,
  caption: [tinyK22 beim aufwachen aus dem LP_STOP_MODE, zu beginn sieht man die base clock, welche nach ca. 1ms die 80MHz colck hochfährt.],
) <fig_exit_stop_tinyk>

#pagebreak()