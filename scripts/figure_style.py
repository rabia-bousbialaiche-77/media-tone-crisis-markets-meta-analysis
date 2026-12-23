"""Shared visual identity of the paper's figures. One colour carries one meaning in every figure:
navy = corpus and individual studies, rust = crisis, teal = tranquil, gold = pooled result, grey = context."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager
HAVE = {f.name for f in font_manager.fontManager.ttflist}
INK, NAVY, PALE, RUST, TEAL, GOLD, GREY, PAPER = "#1B2430", "#1F4E79", "#C9DAEA", "#B4532A", "#2A8C82", "#E0A526", "#8A8F98", "#EEF2F6"
MARK = {"Crisis": ("o", RUST), "Tranquil": ("s", TEAL), "Mixed": ("^", GREY)}
def apply():
    plt.rcParams.update({"font.family": [f for f in ("Arial", "Liberation Sans", "DejaVu Sans") if f in HAVE], "font.size": 8, "axes.labelsize": 8, "axes.titlesize": 9,
        "xtick.labelsize": 7, "ytick.labelsize": 7, "legend.fontsize": 7, "axes.spines.top": False, "axes.spines.right": False, "axes.titlelocation": "left",
        "axes.edgecolor": INK, "axes.linewidth": .7, "text.color": INK, "axes.labelcolor": INK, "xtick.color": INK, "ytick.color": INK, "xtick.major.width": .7, "ytick.major.width": .7,
        "legend.frameon": False, "savefig.dpi": 400, "savefig.bbox": "tight", "svg.fonttype": "none", "axes.unicode_minus": True, "figure.max_open_warning": 0})
def num(x, d=2):
    s = f"{x:.{d}f}"
    return (s[1:] if s.startswith("-") and float(s) == 0 else s).replace("-", "\u2212")
