from pathlib import Path
import pandas as pd
import streamlit as st

D = Path(__file__).parent / "data"
def load(name): return pd.read_csv(D / f"{name}.csv")

st.set_page_config(page_title="Zippto Night Owl", layout="wide")
st.title("Zippto Night Owl: should night delivery continue?")
st.success("Change it: stop free night delivery and cut night stores where demand is thin.")

q6 = load("q6").set_index("daypart")
a, b, c, d = st.columns(4)
a.metric("Night share of orders", f"{load('q3').iloc[0, 0]:.2f}%")
b.metric("Margin per night order", f"₹{q6.loc['night', 'cm_per_order']:.2f}")
c.metric("Margin per day order", f"₹{q6.loc['day', 'cm_per_order']:.2f}")
d.metric("Night repeat rate", f"{load('q8')['repeat_pct'][0]:.2f}%")

left, right = st.columns(2)
left.subheader("Night margin per order by city (₹)")
left.bar_chart(load("q7").set_index("city")["cm_per_night_order"])
right.subheader("Net GMV since launch by city (₹)")
right.bar_chart(load("q2").set_index("city")["net_gmv"])

st.subheader("Night orders per assigned user, by week since launch")
w = load("weekly_experiment").pivot(index="week", columns="experiment_group", values="night_orders_per_user")
st.line_chart(w)
st.caption("The free-delivery lift shrinks to almost nothing by week 8.")

st.subheader("Weekly delivered orders")
st.line_chart(load("weekly_orders").pivot(index="week_start", columns="daypart", values="orders"))

st.subheader("Paid delivery scenario by city (estimate)")
st.dataframe(load("paid_delivery_scenario"), hide_index=True)
st.caption("Assumes everyone behaves like the control group. The 2-store column also assumes no orders are lost. "
           "Refunds are not deducted.")

st.subheader("Service quality, since launch")
x, y = st.columns(2)
x.dataframe(load("q5"), hide_index=True)
y.dataframe(load("q9"), hide_index=True)
