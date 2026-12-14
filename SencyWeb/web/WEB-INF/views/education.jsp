<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title>Sency — Edukasi Siklus</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
</head>
<body class="bg-background text-on-surface antialiased min-h-screen">
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="ml-60 min-h-screen p-8">
  <div class="max-w-5xl mx-auto space-y-6">
    <header class="flex flex-col gap-1">
      <h2 class="font-headline-lg text-headline-lg text-on-surface">Edukasi Siklus Menstruasi</h2>
      <p class="font-body-md text-body-md text-on-surface-variant">
        Informasi ringkas mengenai fase siklus menstruasi, acuan parameter FIGO, pencatatan gejala, dan cara kerja estimasi WMA.
      </p>
    </header>

    <section class="rounded-xl bg-secondary-fixed border border-outline-variant px-5 py-3.5 flex items-start gap-3">
      <span class="material-symbols-outlined text-[20px] text-primary mt-0.5 shrink-0">info</span>
      <p class="font-body-sm text-body-sm text-on-surface">
        Konten edukasi ini disusun sebagai bahan informasi umum dan pendamping pencatatan pribadi, bukan pengganti konsultasi maupun diagnosis dokter.
      </p>
    </section>

    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-3">
        <span class="inline-flex items-center px-3 py-1 rounded-full bg-primary-fixed text-primary font-label-md text-label-md">Dasar Siklus</span>
        <h3 class="font-title-lg text-title-lg text-on-surface">1. Mengenal Siklus Menstruasi &amp; Fase-fasenya</h3>
        <p class="font-body-md text-body-md text-on-surface-variant">
          Siklus menstruasi dihitung dari hari pertama haid hingga satu hari sebelum haid berikutnya dimulai. Secara umum terdiri atas fase menstruasi, fase folikuler, fase pertengahan siklus, dan fase luteal yang dapat memengaruhi kondisi fisik maupun suasana hati.
        </p>
      </article>

      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-3">
        <span class="inline-flex items-center px-3 py-1 rounded-full bg-tertiary-fixed text-on-tertiary-fixed-variant font-label-md text-label-md">Standar FIGO</span>
        <h3 class="font-title-lg text-title-lg text-on-surface">2. Penjelasan Parameter FIGO</h3>
        <p class="font-body-md text-body-md text-on-surface-variant">
          Acuan umum FIGO untuk perempuan dewasa usia reproduktif: panjang siklus normal <strong>24–38 hari</strong>, variasi/spread antarsiklus <strong>≤ 9 hari</strong>, serta durasi perdarahan menstruasi <strong>≤ 8 hari</strong>. Nilai di luar rentang ditandai sebagai informasi untuk diperhatikan.
        </p>
      </article>

      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-3">
        <span class="inline-flex items-center px-3 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed-variant font-label-md text-label-md">Gejala &amp; Mood</span>
        <h3 class="font-title-lg text-title-lg text-on-surface">3. Memahami Gejala Fisik &amp; Suasana Hati</h3>
        <p class="font-body-md text-body-md text-on-surface-variant">
          Mencatat gejala harian seperti kram perut, sakit kepala, lelah, kembung, beserta tingkat keparahan (1–5) dan suasana hati membantu Anda melihat pola berulang menjelang maupun selama menstruasi.
        </p>
      </article>

      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-3">
        <span class="inline-flex items-center px-3 py-1 rounded-full bg-surface-container text-on-surface font-label-md text-label-md">Metode Estimasi</span>
        <h3 class="font-title-lg text-title-lg text-on-surface">4. Cara Kerja Weighted Moving Average (WMA)</h3>
        <p class="font-body-md text-body-md text-on-surface-variant">
          WMA memberikan bobot lebih besar pada panjang siklus terbaru (menggunakan hingga 10 jarak siklus valid berdurasi 15–90 hari, minimal 4 catatan siklus). Estimasi ini hanya perkiraan statistik, bukan penentu masa subur atau kontrasepsi.
        </p>
      </article>
    </div>
  </div>
</main>
</body>
</html>
