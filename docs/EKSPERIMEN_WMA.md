# Eksperimen Pemilihan Model WMA

Notebook [`Eksperimen_WMA_Sency.ipynb`](Eksperimen_WMA_Sency.ipynb) menjalankan desain eksperimen pada Subbab 2.7.1 proposal: membandingkan rata-rata sederhana, MA-3, WMA, dan exponential smoothing pada data sintetis 100 pengguna (teratur, tidak teratur, bergeser) dengan evaluasi *rolling one-step-ahead*.

**Cara menjalankan:** buka di Google Colab lalu *Runtime → Run all*.

## Hasil (seed 42, 1.200 estimasi per model)

| Model | MAE (hari) | RMSE (hari) | Galat ≤ 2 hari |
| :-- | --: | --: | --: |
| Rata-rata sederhana | 2,57 | 3,97 | 65,3% |
| MA-3 | 2,52 | 4,07 | 69,2% |
| **WMA** | **2,49** | **3,94** | 67,8% |
| Exponential smoothing (α = 0,3) | 2,48 | 3,97 | 68,8% |

## Temuan per pola siklus

- **Teratur:** semua model sangat akurat (MAE < 1 hari, lebih dari 96% estimasi meleset ≤ 2 hari).
- **Bergeser:** rata-rata sederhana paling buruk (MAE 2,22 hari) karena semua riwayat diberi bobot sama. WMA, ES, dan MA-3 jauh lebih baik (MAE 1,5–1,8 hari).
- **Tidak teratur:** rata-rata sederhana justru paling baik karena satu siklus menyimpang tidak terlalu berpengaruh; MA-3 paling buruk. Galat semua model besar (MAE sekitar 5 hari), sejalan dengan fitur penanda pola FIGO yang memberi tahu pengguna bahwa siklusnya bervariasi.

## Keputusan

WMA dipilih karena akurasinya setara dengan model terbaik (selisih MAE 0,01 hari dari exponential smoothing, dengan RMSE terendah), lebih adaptif daripada rata-rata sederhana, lebih stabil daripada MA-3, dan tidak membutuhkan parameter α yang perlu disetel. Analisis sensitivitas menunjukkan jendela WMA 6–10 siklus memberi hasil hampir sama, sehingga jendela 10 di aplikasi sudah wajar.

**Keterbatasan:** data bersifat sintetis dan tidak sepenuhnya mewakili variasi siklus nyata; hasil estimasi hanya informatif, bukan prediksi medis.
