# Customer Segmentation & Loyalty Analysis

Analisis segmentasi pelanggan berbasis data transaksi untuk mengevaluasi apakah sistem loyalty tier yang ada saat ini benar-benar mencerminkan perilaku beli riil pelanggan — dan membangun segmentasi baru yang lebih akurat menggunakan RFM (Recency, Frequency, Monetary) dan K-Means Clustering.

---

## 📌 Problem Statement

Tim marketing tidak punya visibilitas jelas siapa pelanggan paling bernilai, siapa yang berisiko churn, dan apakah `loyalty_tier` yang tercatat di sistem benar-benar mencerminkan perilaku beli riil. Budget promo saat ini disebar rata ke semua pelanggan tanpa prioritas, sehingga berpotensi tidak efisien.

**Data source (ERD):**
- `core.dim_products` — data produk (kategori, brand, harga, rating, stok)
- `core.dim_users` — data pelanggan (usia, lokasi, income level, loyalty tier)
- `core.fact_purchases` — data transaksi (order, quantity, harga, tanggal)

---

## 🔑 Key Findings

| # | Temuan |
|---|---|
| 1 | **84%** dari 10.000 pelanggan terdaftar tidak pernah melakukan transaksi sama sekali |
| 2 | Distribusi `loyalty_tier` sangat timpang — 75.6% Bronze, hanya 1.7% Platinum |
| 3 | Uji **ANOVA** pada ketiga dimensi RFM (Frequency, Monetary, Recency) terhadap `loyalty_tier` semuanya **tidak signifikan** (p-value 0.20 – 0.90) — sistem tier saat ini **tidak mencerminkan perilaku beli riil** |
| 4 | **K-Means (k=3)** berhasil membentuk 3 segmen perilaku yang jelas berbeda, tervalidasi lewat Elbow Method & Silhouette Score |
| 5 | Profil demografis (usia, income, negara) tersebar merata di semua cluster — segmentasi murni terbentuk dari **pola transaksi**, bukan atribut demografis |
| 6 | **71 pelanggan** teridentifikasi sebagai watchlist churn (nilai historis tinggi, tapi sudah lama tidak bertransaksi) — **84.5% di antaranya berlabel "Bronze"**, membuktikan mereka selama ini luput dari perhatian campaign retensi |

---

## 🧩 Hasil Segmentasi

| Cluster | Label | Karakteristik | Jumlah User |
|---|---|---|---|
| 0 | **Repeat Buyer** | Order berulang (~2x), nilai belanja tertinggi | 146 |
| 1 | **Lapsed One-Timer** | Beli sekali, sudah lama tidak kembali (~879 hari) | 460 |
| 2 | **New/Active One-Timer** | Beli sekali, transaksi masih relatif baru (~298 hari) | 681 |

---

## 🖼️ Visualisasi

**Elbow Method & Silhouette Score — Pemilihan Jumlah Cluster**

![Elbow & Silhouette](docs/images/elbow_silhouette.png)

**Distribusi RFM per Cluster**

![Distribusi Cluster](docs/images/cluster_distribution.png)

---

## 🛠️ Tech Stack

| Tahap | Tools/Library |
|---|---|
| Data extraction | SQL (PostgreSQL) — CTE, Window Function |
| Data processing & validasi statistik | Python — `pandas`, `scipy` (ANOVA, Levene's test) |
| Feature engineering | `numpy` (log1p transform), outlier handling (IQR-based) |
| Clustering | `scikit-learn` — StandardScaler, RobustScaler, KMeans, Silhouette Score |
| Output | Excel (multi-sheet export via `openpyxl`) |

---

## 📂 Struktur Project

```
customer-segmentation-loyalty-analysis/
│
├── README.md
├── .gitignore
├── requirements.txt
│
├── notebooks/
│   └── customer_segmentation_analysis.ipynb   # notebook analisis lengkap
│
├── sql/
│   └── rfm_extraction.sql                     # query RFM (CTE + window function)
│
├── outputs/
│   └── skenario1_output.xlsx                  # master table, watchlist, crosstab, revenue
│
└── docs/
    ├── skenario_project_erd.md                # dokumen problem statement & ERD
    └── images/
        ├── elbow_silhouette.png
        └── cluster_distribution.png
```

---


## 💡 Key Technical Decisions

Beberapa keputusan teknis yang sengaja diambil beserta alasannya — bagian ini penting untuk menunjukkan proses berpikir, bukan sekadar menjalankan library:

- **`LEFT JOIN` dari `dim_users`** (bukan `INNER JOIN`) dipertahankan supaya pelanggan yang belum pernah bertransaksi tetap tercatat — penting untuk analisis churn secara menyeluruh.
- **Outlier tidak dihapus/dipangkas agresif** untuk `jumlah_order` dan `total_belanja`, karena nilai ekstrem di kedua kolom ini justru merepresentasikan segmen bisnis paling bernilai (repeat buyer, big spender) — bukan noise data.
- **Log-transform (`log1p`)** dipilih untuk `total_belanja` alih-alih capping, agar skewness berkurang tanpa kehilangan variasi/informasi data.
- **Kombinasi RobustScaler + StandardScaler** diterapkan karena `total_belanja_log` masih menyisakan outlier residual meski skewness sudah rendah, sementara kolom lain sudah terdistribusi wajar.
- **k=3 dipilih** sebagai jumlah cluster final — meski k=2 punya silhouette score lebih tinggi, k=3 memberi granularitas segmentasi yang jauh lebih actionable secara bisnis.
- **Validasi statistik (ANOVA + Levene's test)** dilakukan sebelum menyimpulkan bahwa `loyalty_tier` tidak valid — keputusan tidak diambil hanya dari perbandingan visual semata.

---

## 📤 Output Nyata

1. **Rekomendasi ulang loyalty tier** — berbasis hasil clustering RFM, bukan penetapan manual/arbitrary seperti sistem sebelumnya.
2. **Target list campaign retensi** — 71 pelanggan watchlist churn, sudah diberi *priority score* (60% monetary, 40% recency) untuk memandu prioritas eksekusi.
3. **Tabel siap pakai untuk dashboard** — master table, crosstab tier vs cluster, dan revenue contribution per segmen, tersedia dalam format Excel multi-sheet.

---

## 📎 Referensi

Dokumen problem statement dan ERD lengkap tersedia di [`docs/skenario_project_erd.md`](docs/skenario.md).