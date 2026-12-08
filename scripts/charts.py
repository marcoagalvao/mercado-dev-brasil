"""Draw the two README charts from the extracts in data/.

Run: python scripts/charts.py  (no BigQuery needed; writes docs/img/*.png)
"""
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

OUT = Path("docs/img")
OUT.mkdir(parents=True, exist_ok=True)

INK, INK2, GRID, AXIS = "#191919", "#666666", "#e7e7e7", "#c2c2c2"
SERIES = ["#257de0", "#f47230", "#00b894", "#f2a600"]  # fixed categorical order
CORE = ["212405", "317110"]
YEARS = list(range(2020, 2026))

plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 11, "text.color": INK,
    "axes.edgecolor": AXIS, "axes.labelcolor": INK2, "xtick.color": INK2, "ytick.color": INK2,
    "axes.spines.top": False, "axes.spines.right": False, "axes.spines.left": False,
    "axes.grid": True, "axes.grid.axis": "y", "grid.color": GRID, "grid.linewidth": 0.8,
    "axes.axisbelow": True, "figure.facecolor": "white", "axes.facecolor": "white",
})


def brl(x, _=None):
    return f"R$ {x:,.0f}".replace(",", ".")


def title(fig, main, sub):
    fig.text(0.04, 0.95, main, fontsize=15, fontweight="bold", ha="left", va="top")
    fig.text(0.04, 0.885, sub, fontsize=10.5, color=INK2, ha="left", va="top")


# 1. Median hiring salary by place, core devs, 2020-2025
sal = pd.read_csv("data/dev_salario_anual.csv", dtype={"grupo": str})
sal = sal[(sal.grupo == "core") & sal.ano.isin(YEARS)]
places = [("UF", "SP", "São Paulo"), ("Regiao", "Sudeste", "Sudeste"),
          ("Regiao", "Nordeste", "Nordeste"), ("UF", "PB", "Paraíba")]
NUDGE = [8, -8, 8, -8]  # end-label offsets (pt) so close lines do not collide

fig, ax = plt.subplots(figsize=(10, 5.6), dpi=150)
fig.subplots_adjust(left=0.1, right=0.8, top=0.8, bottom=0.12)
for (nivel, local, label), color, dy in zip(places, SERIES, NUDGE):
    s = sal[(sal.nivel == nivel) & (sal.local == local)].set_index("ano").salario_mediano.sort_index()
    ax.plot(s.index, s.values, color=color, linewidth=2.2, marker="o", markersize=6,
            markeredgecolor="white", markeredgewidth=1.5, label=label)
    ax.annotate(f"{label}  {brl(s.iloc[-1])}", (s.index[-1], s.iloc[-1]), xytext=(10, dy),
                textcoords="offset points", va="center", fontsize=10, color=INK)
ax.set_ylim(0, 8500)
ax.yaxis.set_major_formatter(brl)
ax.set_xticks(YEARS)
ax.tick_params(length=0)
ax.legend(loc="upper left", frameon=False, ncol=4, fontsize=10, bbox_to_anchor=(0, 1.04))
title(fig, "No Nordeste, dev é contratado por cerca de metade do salário do Sudeste",
      "Salário mediano de admissão, CBO 2124-05 + 3171-10, R$ nominais · Fonte: Novo CAGED (MTE) via Base dos Dados")
fig.savefig(OUT / "salario_mediano_local.png")
plt.close(fig)

# 2. Net balance (hires - separations) per year, core devs, Brasil
mov = pd.read_csv("data/dev_mov_mensal_uf.csv", dtype={"cbo_2002": str})
saldo = mov[mov.cbo_2002.isin(CORE)].groupby("ano").saldo.sum()

fig, ax = plt.subplots(figsize=(10, 5.2), dpi=150)
fig.subplots_adjust(left=0.1, right=0.97, top=0.78, bottom=0.12)
labels = [str(a) if a < 2026 else "2026\n(jan–abr)" for a in saldo.index]
colors = [SERIES[0] if a < 2026 else "#84b9f3" for a in saldo.index]
bars = ax.bar(labels, saldo.values, color=colors, width=0.62)
for b, v in zip(bars, saldo.values):
    ax.text(b.get_x() + b.get_width() / 2, v + 600, f"+{v:,.0f}".replace(",", "."),
            ha="center", va="bottom", fontsize=10, color=INK)
ax.set_ylim(0, saldo.max() * 1.15)
ax.yaxis.set_major_formatter(lambda x, _: f"{x:,.0f}".replace(",", "."))
ax.tick_params(length=0)
title(fig, "O boom de 2021 esfriou: o saldo de vagas caiu de +44,5 mil para +8,7 mil",
      "Saldo de vagas (admissões − desligamentos) de devs com carteira no Brasil, por ano · Fonte: Novo CAGED")
fig.savefig(OUT / "saldo_por_ano.png")
plt.close(fig)

print("wrote", *sorted(p.as_posix() for p in OUT.glob("*.png")))
