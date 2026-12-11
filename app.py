import mysql.connector
import pandas as pd
import plotly.express as px
import streamlit as st

st.set_page_config(page_title="E-Commerce Dashboard", page_icon="🛒", layout="wide")

st.markdown("""
<style>
.block-container {padding-top: 3.5rem;}
.hero {background: linear-gradient(120deg, #4f46e5, #9333ea, #db2777);
       padding: 28px 32px; border-radius: 18px; margin-bottom: 22px;}
.hero h1 {color: white; margin: 0; padding: 0; font-size: 2rem;}
.hero p {color: #f3e8ff; margin: 6px 0 0 0;}
.card {border-radius: 16px; padding: 18px 22px; color: white; margin-bottom: 14px;}
.card span {font-size: 0.9rem; opacity: 0.9;}
.card b {display: block; font-size: 2rem; margin-top: 4px;}
</style>
<div class="hero">
  <h1>🛒 E-Commerce Analytics</h1>
  <p>Sales, customers and returns from delivered orders</p>
</div>
""", unsafe_allow_html=True)

# Typed at runtime so the password never ends up on GitHub
password = st.sidebar.text_input("MySQL root password", type="password")
if not password:
    st.info("Enter your MySQL password in the sidebar.")
    st.stop()

try:
    conn = mysql.connector.connect(
        host="localhost", user="root", password=password, database="ecommerce"
    )
except mysql.connector.Error as e:
    st.error(f"Could not connect: {e}")
    st.stop()


def run(sql):
    cur = conn.cursor(dictionary=True)
    cur.execute(sql)
    df = pd.DataFrame(cur.fetchall())
    cur.close()
    return df


monthly = run("""
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY month ORDER BY month
""")

top = run("""
    SELECT p.name AS product, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.status = 'delivered'
    GROUP BY p.product_id, p.name
    ORDER BY revenue DESC LIMIT 5
""")

repeat = run("""
    SELECT c.name AS customer, COUNT(*) AS total_orders
    FROM customers c JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.status = 'delivered'
    GROUP BY c.customer_id, c.name
    HAVING COUNT(*) > 1
    ORDER BY total_orders DESC
""")

aov = run("""
    WITH order_totals AS (
        SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS total
        FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
        WHERE o.status = 'delivered'
        GROUP BY o.order_id
    )
    SELECT AVG(total) AS avg_order_value FROM order_totals
""")

returns = run("""
    SELECT c.category_name AS category,
           100 * COALESCE(SUM(r.quantity), 0) / SUM(oi.quantity) AS return_rate_pct
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    JOIN categories c ON c.category_id = p.category_id
    LEFT JOIN returns r ON r.order_item_id = oi.order_item_id
    WHERE o.status = 'delivered'
    GROUP BY c.category_id, c.category_name
""")
conn.close()

monthly["revenue"] = monthly["revenue"].astype(float)
top["revenue"] = top["revenue"].astype(float)
returns["return_rate_pct"] = returns["return_rate_pct"].astype(float)


def card(column, label, value, color):
    column.markdown(
        f'<div class="card" style="background:{color}"><span>{label}</span><b>{value}</b></div>',
        unsafe_allow_html=True,
    )


def show(column, title, fig):
    with column.container(border=True):
        st.markdown(f"**{title}**")
        fig.update_layout(height=340, margin=dict(l=10, r=10, t=10, b=10),
                          xaxis_title=None, yaxis_title=None, showlegend=False)
        st.plotly_chart(fig)


a, b, c = st.columns(3)
card(a, "💰 Total revenue", f"₹{monthly['revenue'].sum():,.0f}", "#4f46e5")
card(b, "🧾 Average order value", f"₹{float(aov['avg_order_value'][0]):,.0f}", "#9333ea")
card(c, "🔁 Repeat customers", len(repeat), "#db2777")

sales_tab, returns_tab, customers_tab = st.tabs(["📈 Sales", "↩️ Returns", "👥 Customers"])

with sales_tab:
    left, right = st.columns([3, 2])

    monthly["label"] = pd.to_datetime(monthly["month"]).dt.strftime("%b %y")
    fig = px.area(monthly, x="label", y="revenue", markers=True,
                  color_discrete_sequence=["#6366f1"])
    fig.update_yaxes(tickprefix="₹")
    show(left, "Monthly revenue", fig)

    fig = px.bar(top.iloc[::-1], x="revenue", y="product", orientation="h",
                 color_discrete_sequence=["#9333ea"])
    fig.update_xaxes(tickprefix="₹")
    show(right, "Top 5 products", fig)

with returns_tab:
    fig = px.bar(returns.sort_values("return_rate_pct", ascending=False),
                 x="category", y="return_rate_pct", text_auto=".1f",
                 color_discrete_sequence=["#db2777"])
    fig.update_yaxes(ticksuffix="%")
    show(st, "Return rate by category", fig)

with customers_tab:
    st.dataframe(
        repeat,
        hide_index=True,
        column_config={
            "customer": "Customer",
            "total_orders": st.column_config.ProgressColumn(
                "Delivered orders", format="%d",
                min_value=0, max_value=int(repeat["total_orders"].max()),
            ),
        },
    )
