# Skenario Project Berbasis ERD (E-Commerce Star Schema)

**Sumber data (ERD):**
- `core.dim_products` — product_id (PK), product_name, product_description, category, subcategory, brand, price, rating_avg, review_count, stock_quantity, date_added
- `core.dim_users` — user_id (PK), age, gender, country, city, signup_date, income_level, preferred_category, loyalty_tier
- `core.fact_purchases` — purchase_id (PK), order_id, user_id (FK), product_id (FK), quantity, unit_price, total_amount, order_date

**Stack:** SQL (PostgreSQL) → Python (analisis statistik/ML) → Power BI / Tableau (visualisasi & dashboard)

**Catatan keterbatasan:** Skema ini hanya 3 tabel transaksional inti (tidak ada sessions/interactions/reviews). Semua skenario di bawah murni berbasis data transaksi — cocok untuk latihan pendekatan "problem-first" tanpa over-engineering.

---

## Skenario 1 — Customer Segmentation & Loyalty Analysis

**Problem Statement:**
Tim marketing tidak punya visibilitas siapa pelanggan paling bernilai, siapa yang berisiko churn, dan apakah `loyalty_tier` yang tercatat benar-benar mencerminkan perilaku beli riil. Budget promo saat ini disebar rata ke semua user tanpa prioritas.

**Breakdown Sub-Task:**
1. **SQL**
   - Join `dim_users` + `fact_purchases`
   - Hitung metrik RFM (Recency, Frequency, Monetary) per user menggunakan window function & CTE
2. **Python**
   - Uji apakah `loyalty_tier` yang tercatat berkorelasi signifikan dengan RFM score aktual (chi-square / ANOVA)
   - Clustering (K-Means) untuk mengusulkan segmentasi baru berbasis data
3. **Power BI / Tableau**
   - Dashboard segmentasi: distribusi tier lama vs baru
   - Revenue contribution per segmen
   - Watchlist user berisiko churn (recency tinggi, monetary historis besar)

**Output Nyata:** Rekomendasi ulang loyalty tier + target list untuk campaign retensi.

---