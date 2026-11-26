
from pathlib import Path

import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.dates as mdates
from matplotlib.ticker import FuncFormatter

# Project root directory
ROOT = Path(__file__).resolve().parent.parent

# Input and output paths
csv_path = ROOT / "outputs" / "revenue_monthly_analysis.csv"
output_path = ROOT / "figures" / "monthly_revenue.png"

# 1. Load SQL query results
df = pd.read_csv(csv_path)

# 2. Convert data types
df["revenue_month"] = pd.to_datetime(df["revenue_month"])
df["net_transaction_value"] = pd.to_numeric(
    df["net_transaction_value"]
)

# 3. Sort by month
df = df.sort_values("revenue_month")

# 4. Create line chart
fig, ax = plt.subplots(figsize=(12, 5.5))

ax.plot(
    df["revenue_month"],
    df["net_transaction_value"],
    marker="o",
    linewidth=2.5,
    markersize=6,
    color="#2563EB"
)

# 5. Highlight peak revenue
peak = df.loc[df["net_transaction_value"].idxmax()]

ax.annotate(
    f"Peak: £{peak['net_transaction_value']:,.0f}",
    xy=(peak["revenue_month"], peak["net_transaction_value"]),
    xytext=(-80, -45),
    textcoords="offset points",
    arrowprops={"arrowstyle": "->"},
    fontsize=10
)

# 6. Format chart
ax.set_title(
    "Monthly Net Transaction Value",
    fontsize=16,
    fontweight="bold"
)

ax.set_xlabel("Month")
ax.set_ylabel("Net Transaction Value (£)")

ax.xaxis.set_major_locator(mdates.MonthLocator(interval=1))
ax.xaxis.set_major_formatter(mdates.DateFormatter("%b %Y"))

ax.yaxis.set_major_formatter(
    FuncFormatter(lambda x, pos: f"£{x / 1_000_000:.1f}M")
)

plt.xticks(rotation=45, ha="right")
ax.grid(axis="y", alpha=0.25)

ax.spines["top"].set_visible(False)
ax.spines["right"].set_visible(False)

# 7. Save chart
output_path.parent.mkdir(parents=True, exist_ok=True)

plt.tight_layout()
plt.savefig(output_path, dpi=200, bbox_inches="tight")
plt.show()

print(f"Chart saved to: {output_path}")
