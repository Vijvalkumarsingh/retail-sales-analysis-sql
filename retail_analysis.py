import mysql.connector
import pandas as pd

# Connect to your MySQL database
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password="vks@#0619_",  # replace with your MySQL root password
    database="retail_sales_db"
)

print("Connected successfully!")

# Pull store revenue into a dataframe
query = """
    SELECT
        st.store_name,
        st.region,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue
    FROM      sales s
    JOIN      stores   st ON s.store_id   = st.store_id
    JOIN      products p  ON s.product_id = p.product_id
    GROUP BY  st.store_id, st.store_name, st.region
    ORDER BY  total_revenue DESC
"""

df = pd.read_sql(query, conn)

print("\n--- Store Revenue Report ---")
print(df)

import matplotlib.pyplot as plt

# Chart 1 — Store Revenue Bar Chart
plt.figure(figsize=(10, 6))
plt.bar(df['store_name'], df['total_revenue'], color=['#2196F3','#4CAF50','#FF9800','#E91E63','#9C27B0'])
plt.title('Total Revenue by Store', fontsize=16, fontweight='bold')
plt.xlabel('Store Name', fontsize=12)
plt.ylabel('Total Revenue ($)', fontsize=12)
plt.xticks(rotation=15)
for i, v in enumerate(df['total_revenue']):
    plt.text(i, v + 100, f'${v:,.0f}', ha='center', fontweight='bold')
plt.tight_layout()
plt.savefig('store_revenue.png')
plt.show()
print("Chart saved as store_revenue.png")

# Pull top 5 products
query2 = """
    SELECT
        p.product_name,
        ROUND(SUM(s.quantity * p.unit_price * (1 - s.discount_pct/100)), 2) AS total_revenue
    FROM      sales s
    JOIN      products p ON s.product_id = p.product_id
    GROUP BY  p.product_id, p.product_name
    ORDER BY  total_revenue DESC
    LIMIT 5
"""
df2 = pd.read_sql(query2, conn)

# Chart 2 — Top 5 Products Horizontal Bar Chart
plt.figure(figsize=(10, 6))
plt.barh(df2['product_name'], df2['total_revenue'], color='#2196F3')
plt.title('Top 5 Products by Revenue', fontsize=16, fontweight='bold')
plt.xlabel('Total Revenue ($)', fontsize=12)
plt.gca().invert_yaxis()
for i, v in enumerate(df2['total_revenue']):
    plt.text(v + 50, i, f'${v:,.0f}', va='center', fontweight='bold')
plt.tight_layout()
plt.savefig('top_products.png')
plt.show()
print("Chart saved as top_products.png")

conn.close()