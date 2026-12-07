"""Erzeugt die Abbildungen zur Takt-/Vdd-Messreihe aus Messungen_Clock.xlsx.

Aufruf (aus dem Repo-Root):  python Docu/plots/plot_clock.py
Ausgabe:                     Docu/img/clock_lpc804.svg, Docu/img/clock_tinyk22.svg
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from openpyxl import load_workbook

ROOT = Path(__file__).resolve().parents[1]          # .../Docu
XLSX = ROOT / "measurements" / "clock" / "Messungen_Clock.xlsx"
OUT = ROOT / "img"

BLUE, ORANGE = "#257de0", "#f47230"                 # Kategorie-Slots 1 und 2
INK, INK2, GRID = "#222222", "#666666", "#e3e3e3"

plt.rcParams.update({
    "font.family": "sans-serif",
    "font.sans-serif": ["Liberation Sans", "Arial", "DejaVu Sans"],
    "font.size": 8.5,
    "axes.edgecolor": INK2, "axes.labelcolor": INK, "axes.linewidth": 0.6,
    "xtick.color": INK2, "ytick.color": INK2,
    "xtick.labelcolor": INK, "ytick.labelcolor": INK,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": True, "grid.color": GRID, "grid.linewidth": 0.6,
    "legend.frameon": False, "legend.fontsize": 8,
    "svg.fonttype": "path",
})
LINE = dict(linewidth=2, markersize=6, markeredgecolor="white", markeredgewidth=1.2)


def load():
    """Liest die Messtabelle: Zeilen ab 3, Spalten B..I (siehe Blatt 'Messungen')."""
    ws = load_workbook(XLSX, data_only=False)["Messungen"]
    rows = []
    for r in range(3, ws.max_row + 1):
        mcu, f, u, t, i = (ws.cell(r, c).value for c in range(2, 7))
        if mcu not in ("LPC804", "tinyK22") or t is None or i is None:
            continue
        rows.append(dict(mcu=mcu, f=float(f), u=float(u), t=float(t), i=float(i),
                         e=float(u) * float(i) * float(t) / 1000.0))   # V*mA*ms = uJ -> mJ
    return rows


def panel_label(ax, text):
    ax.set_title(text, loc="left", fontsize=9, color=INK, fontweight="bold", pad=6)


def plot_lpc804(rows):
    d = [r for r in rows if r["mcu"] == "LPC804"]
    hi = sorted((r for r in d if r["u"] > 2.5), key=lambda r: r["f"])
    lo = sorted((r for r in d if r["u"] < 2.5), key=lambda r: r["f"])
    fro = [r for r in hi if r["f"] in (9, 12, 15)]            # FRO-Frequenz umgestellt
    div = [r for r in hi if r["f"] in (1.5, 3.75, 7.5, 15)]   # FRO 30 MHz, Core-Teiler

    fig, (a, b) = plt.subplots(1, 2, figsize=(6.4, 2.7), constrained_layout=True)

    a.plot([r["f"] for r in fro], [r["i"] for r in fro], "o-", color=BLUE, label="FRO-Frequenz", **LINE)
    a.plot([r["f"] for r in div], [r["i"] for r in div], "s-", color=ORANGE, label="Core-Teiler", **LINE)
    a.set_xlabel("Takt f [MHz]"); a.set_ylabel("Strom I [mA]")
    a.set_xlim(0, 16); a.set_ylim(0, 2.1)
    a.legend(loc="upper left")
    panel_label(a, "(a) Stromaufnahme, 3.3 V")

    b.plot([r["f"] for r in hi], [r["e"] for r in hi], "o-", color=BLUE, label="3.3 V", **LINE)
    b.plot([r["f"] for r in lo], [r["e"] for r in lo], "s-", color=ORANGE, label="1.8 V", **LINE)
    b.set_xlabel("Takt f [MHz]"); b.set_ylabel("Energie pro Job [mJ]")
    b.set_xlim(0, 16); b.set_ylim(0, 2.5)
    b.legend(loc="upper right")
    panel_label(b, "(b) Energie pro Job")

    fig.savefig(OUT / "clock_lpc804.svg")
    plt.close(fig)


def plot_tinyk22(rows):
    d = sorted((r for r in rows if r["mcu"] == "tinyK22"), key=lambda r: r["f"])
    modes = {4: "VLPR", 20: "RUN /4", 40: "RUN /2", 80: "RUN", 120: "HSRUN"}

    fig, (a, b) = plt.subplots(1, 2, figsize=(6.4, 2.7), constrained_layout=True)
    for ax, key in ((a, "i"), (b, "e")):
        ax.plot([r["f"] for r in d], [r[key] for r in d], "o-", color=BLUE, **LINE)
        for r in d:
            m = modes[int(r["f"])]
            # Label-Positionen so gewaehlt, dass sie weder Linie noch Nachbar-Labels schneiden
            off, ha = (0, 7), "center"
            if m == "VLPR":
                off, ha = ((6, -3), "left") if key == "i" else ((0, -13), "center")
            elif m == "RUN /2" and key == "e":
                off, ha = (6, 3), "left"
            elif m in ("RUN /4", "RUN /2", "RUN") and key == "i":
                off, ha = (-6, 3), "right"
            ax.annotate(m, (r["f"], r[key]), textcoords="offset points",
                        xytext=off, ha=ha, fontsize=7.5, color=INK2)
        ax.set_xlabel("Takt f [MHz]"); ax.set_xlim(-4, 130)
    a.set_ylabel("Strom I [mA]"); a.set_ylim(0, 37)
    b.set_ylabel("Energie pro Job [mJ]"); b.set_ylim(0, 22)
    panel_label(a, "(a) Stromaufnahme, 3.3 V")
    panel_label(b, "(b) Energie pro Job")

    fig.savefig(OUT / "clock_tinyk22.svg")
    plt.close(fig)


if __name__ == "__main__":
    data = load()
    for r in data:
        print(f'{r["mcu"]:8} {r["f"]:6.2f} MHz {r["u"]:.2f} V  t={r["t"]:7.1f} ms  '
              f'I={r["i"]:6.3f} mA  P={r["u"]*r["i"]:6.2f} mW  E={r["e"]:7.3f} mJ')
    plot_lpc804(data)
    plot_tinyk22(data)
    print("SVGs geschrieben nach", OUT)
