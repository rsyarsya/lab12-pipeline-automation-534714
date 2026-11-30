# Lab 12 — Otomasi Pipeline Data Penjualan

Implementasi praktikum Rekayasa Data menggunakan Python, DuckDB, dbt, dan Apache Airflow. Pipeline memuat data transaksi, membangun *star schema* dan tabel analisis, menjalankan tes kualitas, lalu menghasilkan laporan serta ekspor CSV.

## Asal proyek

Repositori ini dibuat dengan **Use this template** dari [widy-cloud/lab12-pipeline-automation](https://github.com/widy-cloud/lab12-pipeline-automation). [README awal di commit pertama](https://github.com/rsyarsya/lab12-pipeline-automation-534714/blob/0b809e683ef53923c10c48887c59fd846369355a/README.md) menyimpan instruksi asli dosen. [Commit Part E](https://github.com/rsyarsya/lab12-pipeline-automation-534714/commit/9549697383b0b1cef45e04b05ce6c05ebbbb9f84) menunjukkan penambahan dari hasil praktikum.

## Implementasi Part E

Empat query dari Practice 10 diadaptasi menjadi model dbt dengan `ref()` untuk menyatakan dependensi antarmodel.

| Model | Hasil |
| --- | --- |
| [`mart_sales_region_month`](dbt/models/marts/mart_sales_region_month.sql) | Unit terjual dan pendapatan per bulan dan wilayah |
| [`mart_top5_products_per_category`](dbt/models/marts/mart_top5_products_per_category.sql) | Hingga lima produk per kategori, diurutkan berdasarkan unit terjual dengan pendapatan dan ID produk sebagai pemecah seri |
| [`mart_revenue_growth`](dbt/models/marts/mart_revenue_growth.sql) | Pendapatan bulanan dan persentase perubahannya menggunakan `LAG()` |
| [`mart_top_customers`](dbt/models/marts/mart_top_customers.sql) | Jumlah transaksi dan total belanja per pelanggan |

Tes [`accepted_values`](dbt/models/marts/schema.yml) memeriksa tiga kategori yang diizinkan pada `dim_product.category`. [DAG `retail_pipeline`](dags/retail_pipeline.py) juga menjalankan `export_monthly_revenue` setelah `report` untuk menghasilkan `data/export/monthly_revenue.csv`.

## Hasil praktikum

| Pemeriksaan | Hasil |
| --- | --- |
| Data awal | 244 baris di `raw.sales`, 242 di `staging.stg_sales`, dan 241 di `dw.fact_sales`. Selisihnya berasal dari satu duplikat, satu kuantitas negatif, dan satu tanggal tak terbaca. |
| Data Juli | `make new-day` menambah 45 baris penjualan, sehingga `raw.sales` berisi 289 baris. Pendapatan Juli sebesar Rp81.300.000, turun 37,73% dari Juni. |
| Data bermasalah | `make break` memasukkan order `1289` dengan `customer_id = 999`. `dbt_run` berhasil membangun tabel fakta, lalu tes relasi pelanggan gagal dan Airflow menahan `report`. |
| Pemulihan | `make fix` menghapus file skenario. Pemicu ulang membangun tabel dari CSV yang tersisa dan mengembalikan hasil tes ke nol error. |
| Validasi Part E | 12 model berhasil dibangun. Dari 19 tes, 18 lulus dengan satu peringatan tanggal pada `stg_sales`. Sampel CSV menampilkan bulan, kategori, produk, unit terjual, dan pendapatan. |

Pemeriksaan relasi melindungi tahap pelaporan setelah tabel fakta terbentuk. Validasi relasi di staging dapat digunakan untuk menahan pembangunan model hilir lebih awal.

## Menjalankan ulang

Di terminal GitHub Codespaces, tunggu penyiapan dev container selesai lalu jalankan:

```bash
make el
make transform test
make airflow
```

Buka port **8080**, aktifkan DAG `retail_pipeline`, dan pilih **Trigger**. Setelah task ekspor selesai, periksa hasilnya dengan `head -n 5 data/export/monthly_revenue.csv`. Gunakan `make new-day`, `make break`, dan `make fix` dari terminal kedua untuk mereproduksi skenario. Picu run baru setelah tiap perubahan input.
