<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sency.analytics.AnalysisResult" %>
<%@ page import="com.sency.controller.ViewHelper" %>
<%@ page import="com.sency.service.ReportService.PhaseSummary" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.Map" %>
<%
    String ctx = request.getContextPath();
    AnalysisResult prediction = (AnalysisResult) request.getAttribute("prediction");
    AnalysisResult pattern = (AnalysisResult) request.getAttribute("pattern");
    @SuppressWarnings("unchecked")
    Map<String, Double> stats = (Map<String, Double>) request.getAttribute("stats");
    int totalCycles = ((Integer) request.getAttribute("totalCycles"));
    int validIntervals = ((Integer) request.getAttribute("validIntervals"));
    boolean hasCycleChart = Boolean.TRUE.equals(request.getAttribute("hasCycleChart"));
    boolean hasSymptomData = Boolean.TRUE.equals(request.getAttribute("hasSymptomData"));
    boolean hasFlowData = Boolean.TRUE.equals(request.getAttribute("hasFlowData"));

    @SuppressWarnings("unchecked")
    List<PhaseSummary> phaseSummaries = (List<PhaseSummary>) request.getAttribute("phaseSummaries");
    @SuppressWarnings("unchecked")
    List<String> gapWarnings = (List<String>) request.getAttribute("gapWarnings");

    double avgCycle = stats.getOrDefault("avgCycleLength", 0.0);
    double minCycle = stats.getOrDefault("minCycleLength", 0.0);
    double maxCycle = stats.getOrDefault("maxCycleLength", 0.0);
    double spread = stats.getOrDefault("cycleVariation", 0.0);
    double avgBleed = stats.getOrDefault("avgBleedingDays", 0.0);
    int progressPct = Math.min(100, (int) Math.round((totalCycles / 4.0) * 100));
    String regularityLabel = validIntervals < 3 ? "—" : (pattern != null && pattern.isFlagged() ? "Bervariasi" : "Teratur");
%>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title>Sency — Analisis, Statistik &amp; Pola Siklus</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
  <script src="<%= ctx %>/assets/js/chart.umd.min.js"></script>
</head>
<body class="bg-background text-on-surface antialiased min-h-screen">
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="flex-1 ml-60 min-w-0">
  <div class="max-w-[1200px] mx-auto px-8 py-8 space-y-6">
    <header class="flex flex-col gap-1">
      <h2 class="font-headline-lg text-headline-lg text-on-surface">Analisis, Statistik &amp; Pola Siklus</h2>
      <p class="font-body-md text-body-md text-on-surface-variant">
        Ringkasan estimasi siklus, parameter acuan FIGO, serta tren gejala dan suasana hati Anda.
      </p>
    </header>

    <section aria-label="Penafian Medis" class="rounded-xl bg-secondary-fixed border border-outline-variant px-5 py-3.5 flex items-start gap-3">
      <span class="material-symbols-outlined text-[20px] text-primary mt-0.5 shrink-0">info</span>
      <p class="font-body-sm text-body-sm text-on-surface">
        <span class="font-semibold">Penafian:</span> <%= ViewHelper.escapeHtml(prediction != null ? prediction.getDisclaimer() : AnalysisResult.DEFAULT_DISCLAIMER) %>
      </p>
    </section>

    <% if (gapWarnings != null && !gapWarnings.isEmpty()) { %>
    <section class="rounded-xl bg-error-container/40 border border-error/20 px-5 py-3.5 space-y-1">
      <p class="font-label-lg text-label-lg text-on-error-container">Catatan Jarak Siklus Diabaikan</p>
      <% for (String w : gapWarnings) { %>
      <p class="font-body-sm text-body-sm text-on-error-container">• <%= ViewHelper.escapeHtml(w) %></p>
      <% } %>
    </section>
    <% } %>

    <!-- Top 2 Cards: WMA & FIGO Pattern -->
    <section class="grid grid-cols-1 lg:grid-cols-2 gap-5">
      <!-- Card 1: WMA -->
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <% if (prediction != null && prediction.isAvailable()) { %>
        <div>
          <div class="flex items-center justify-between gap-3 mb-4">
            <h3 class="font-title-lg text-title-lg text-on-surface">Estimasi Siklus Berikutnya (WMA)</h3>
            <span class="material-symbols-outlined text-[22px] text-primary">event_upcoming</span>
          </div>
          <div class="mb-5">
            <p class="font-headline-lg text-headline-lg text-primary"><%= ViewHelper.formatDate(prediction.getEstimatedNextDate()) %></p>
            <div class="mt-3 flex flex-wrap items-center gap-4">
              <div class="px-3 py-1.5 rounded-lg bg-surface-container-low border border-outline-variant">
                <span class="font-label-sm text-label-sm text-on-surface-variant block">Rentang Estimasi</span>
                <span class="font-title-md text-title-md text-on-surface"><%= ViewHelper.formatDateRange(prediction.getRangeStart(), prediction.getRangeEnd()) %></span>
              </div>
              <div class="px-3 py-1.5 rounded-lg bg-surface-container-low border border-outline-variant">
                <span class="font-label-sm text-label-sm text-on-surface-variant block">Estimasi Panjang Siklus</span>
                <span class="font-title-md text-title-md text-on-surface"><%= String.format(Locale.US, "%.1f", prediction.getEstimatedLength()) %> Hari (~<%= prediction.getRoundedEstimatedLength() %> Hari)</span>
              </div>
            </div>
          </div>
        </div>
        <p class="font-body-sm text-body-sm text-on-surface-variant pt-3 border-t border-outline-variant">
          Dihitung dari <%= prediction.getCyclesUsed() %> panjang siklus valid (jendela maks. 10 siklus)
        </p>
        <% } else { %>
        <div>
          <div class="flex flex-wrap items-center justify-between gap-2 mb-4">
            <h3 class="font-title-lg text-title-lg text-on-surface">Estimasi Siklus Berikutnya (WMA)</h3>
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-md text-label-md">Data Belum Cukup</span>
          </div>
          <div class="flex items-start gap-4 mb-5">
            <div class="w-11 h-11 rounded-full bg-primary-fixed flex items-center justify-center text-primary shrink-0">
              <span class="material-symbols-outlined text-[22px]">calendar_today</span>
            </div>
            <p class="font-body-md text-body-md text-on-surface-variant">
              Estimasi WMA membutuhkan minimal 4 catatan siklus menstruasi (setara 3 panjang siklus valid dengan jarak 15–90 hari). Saat ini tercatat <strong><%= totalCycles %> catatan siklus</strong> (<%= validIntervals %> jarak valid).
            </p>
          </div>
          <div class="mb-5">
            <div class="flex items-center justify-between font-label-md text-label-md text-on-surface-variant mb-1.5">
              <span>Progres Catatan</span>
              <span class="font-semibold text-on-surface"><%= Math.min(4, totalCycles) %> dari 4 catatan siklus</span>
            </div>
            <div class="w-full h-2.5 rounded-full bg-surface-container-high overflow-hidden">
              <div class="h-full bg-primary rounded-full" style="width: <%= progressPct %>%;"></div>
            </div>
          </div>
        </div>
        <div class="pt-3 border-t border-outline-variant">
          <a class="inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-xl bg-primary text-on-primary font-label-lg text-label-lg hover:bg-primary-container transition-colors duration-200" href="<%= ctx %>/cycles">
            + Catat Siklus Sekarang
          </a>
        </div>
        <% } %>
      </article>

      <!-- Card 2: PatternDetector -->
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <% if (pattern != null && pattern.isAvailable()) { %>
        <div>
          <div class="flex flex-wrap items-center justify-between gap-2 mb-4">
            <h3 class="font-title-lg text-title-lg text-on-surface">Penanda Pola Tidak Biasa (Parameter FIGO)</h3>
            <% if (pattern.isFlagged()) { %>
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-error-container text-on-error-container font-label-md text-label-md">
              <span class="w-1.5 h-1.5 rounded-full bg-error"></span>
              Perlu Diperhatikan
            </span>
            <% } else { %>
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-tertiary-fixed text-on-tertiary-fixed-variant font-label-md text-label-md">
              <span class="w-1.5 h-1.5 rounded-full bg-tertiary"></span>
              Dalam Rentang
            </span>
            <% } %>
          </div>
          <ul class="space-y-2.5 mb-4">
            <% for (String msg : pattern.getMessages()) { %>
            <li class="flex items-start gap-2.5 font-body-md text-body-md text-on-surface">
              <span class="material-symbols-outlined text-[18px] <%= pattern.isFlagged() ? "text-primary" : "text-tertiary" %> mt-0.5 shrink-0">circle</span>
              <span><%= ViewHelper.escapeHtml(msg) %></span>
            </li>
            <% } %>
          </ul>
        </div>
        <% } else { %>
        <div>
          <div class="flex flex-wrap items-center justify-between gap-2 mb-4">
            <h3 class="font-title-lg text-title-lg text-on-surface">Penanda Pola Tidak Biasa (Parameter FIGO)</h3>
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed-variant font-label-md text-label-md">Menunggu Data</span>
          </div>
          <div class="flex items-start gap-4 py-3">
            <div class="w-11 h-11 rounded-full bg-surface-container-low border border-outline-variant flex items-center justify-center text-on-surface-variant shrink-0">
              <span class="material-symbols-outlined text-[22px]">hourglass_empty</span>
            </div>
            <p class="font-body-md text-body-md text-on-surface-variant">
              Evaluasi penanda pola berdasarkan parameter FIGO akan muncul secara otomatis setelah minimal 3 panjang siklus valid tersedia.
            </p>
          </div>
        </div>
        <% } %>
        <p class="font-body-sm text-body-sm text-on-surface-variant pt-3 border-t border-outline-variant">
          Penanda ini hanya merujuk pada parameter umum FIGO dan bukan merupakan diagnosis medis.
        </p>
      </article>
    </section>

    <!-- 4 FIGO Statistics Cards -->
    <section aria-label="Statistik Parameter FIGO" class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-5">
        <p class="font-label-md text-label-md text-on-surface-variant">Rata-rata Panjang Siklus</p>
        <p class="font-headline-md text-headline-md text-on-surface mt-2">
          <%= validIntervals > 0 ? String.format(Locale.US, "%.1f Hari", avgCycle) : "—" %>
        </p>
        <p class="font-body-sm text-body-sm text-on-surface-variant mt-1">Acuan FIGO: 24–38 hari</p>
      </article>
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-5">
        <p class="font-label-md text-label-md text-on-surface-variant">Variasi / Spread Siklus</p>
        <p class="font-headline-md text-headline-md text-on-surface mt-2">
          <%= validIntervals > 0 ? ((int) spread) + " Hari" : "—" %>
        </p>
        <p class="font-body-sm text-body-sm text-on-surface-variant mt-1">
          <%= validIntervals > 0 ? "Rentang Min " + ((int) minCycle) + " – Maks " + ((int) maxCycle) + " hari" : "Acuan FIGO: ≤ 9 hari" %>
        </p>
      </article>
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-5">
        <p class="font-label-md text-label-md text-on-surface-variant">Rata-rata Durasi Haid</p>
        <p class="font-headline-md text-headline-md text-on-surface mt-2">
          <%= totalCycles > 0 ? String.format(Locale.US, "%.1f Hari", avgBleed) : "—" %>
        </p>
        <p class="font-body-sm text-body-sm text-on-surface-variant mt-1">Acuan FIGO: ≤ 8 hari</p>
      </article>
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-5">
        <p class="font-label-md text-label-md text-on-surface-variant">Keteraturan Siklus</p>
        <p class="font-headline-md text-headline-md text-primary mt-2"><%= regularityLabel %></p>
        <p class="font-body-sm text-body-sm text-on-surface-variant mt-1">Berdasarkan aturan FIGO</p>
      </article>
    </section>

    <!-- 3 Charts Row -->
    <section class="grid grid-cols-1 lg:grid-cols-4 gap-5">
      <article class="lg:col-span-2 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col">
        <div class="mb-4">
          <h3 class="font-title-md text-title-md text-on-surface">Tren Panjang Siklus</h3>
          <p class="font-body-sm text-body-sm text-on-surface-variant">Area hijau menunjukkan rentang acuan normal FIGO (24–38 hari)</p>
        </div>
        <div class="relative h-64 w-full">
          <% if (hasCycleChart) { %>
          <canvas id="cycleTrendChart"></canvas>
          <% } else { %>
          <div class="h-full w-full rounded-xl bg-surface-container-low border border-outline-variant flex flex-col items-center justify-center text-center p-6 gap-2">
            <div class="w-11 h-11 rounded-full bg-surface-container-lowest border border-outline-variant flex items-center justify-center text-on-surface-variant">
              <span class="material-symbols-outlined text-[22px]">show_chart</span>
            </div>
            <p class="font-body-md text-body-md text-on-surface-variant max-w-sm">Grafik tren panjang siklus akan muncul setelah minimal 2 panjang siklus valid tersedia.</p>
          </div>
          <% } %>
        </div>
      </article>

      <article class="lg:col-span-1 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <div>
          <h3 class="font-title-md text-title-md text-on-surface mb-4">Frekuensi Gejala &amp; Mood</h3>
          <div class="relative h-44 w-full">
            <% if (hasSymptomData) { %>
            <canvas id="symptomFreqChart"></canvas>
            <% } else { %>
            <div class="h-full rounded-xl bg-surface-container-low border border-outline-variant flex items-center justify-center p-4 text-center">
              <p class="font-body-sm text-body-sm text-on-surface-variant">Belum ada catatan gejala.</p>
            </div>
            <% } %>
          </div>
        </div>
        <div class="pt-4 mt-4 border-t border-outline-variant">
          <p class="font-label-md text-label-md text-on-surface-variant mb-2">Ringkasan Mood</p>
          <div class="grid grid-cols-3 gap-2 text-center">
            <div class="p-2 rounded-lg bg-surface-container-low">
              <p class="font-label-sm text-label-sm text-on-surface-variant">Senang</p>
              <p class="font-title-md text-title-md text-on-surface"><%= request.getAttribute("happyPct") %>%</p>
            </div>
            <div class="p-2 rounded-lg bg-surface-container-low">
              <p class="font-label-sm text-label-sm text-on-surface-variant">Netral</p>
              <p class="font-title-md text-title-md text-on-surface"><%= request.getAttribute("neutralPct") %>%</p>
            </div>
            <div class="p-2 rounded-lg bg-surface-container-low">
              <p class="font-label-sm text-label-sm text-on-surface-variant">Sedih</p>
              <p class="font-title-md text-title-md text-on-surface"><%= request.getAttribute("sadPct") %>%</p>
            </div>
          </div>
        </div>
      </article>

      <article class="lg:col-span-1 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <div>
          <h3 class="font-title-md text-title-md text-on-surface mb-4">Distribusi Tingkat Aliran</h3>
          <div class="relative h-48 w-full flex items-center justify-center">
            <% if (hasFlowData) { %>
            <canvas id="flowDistChart"></canvas>
            <% } else { %>
            <div class="h-full w-full rounded-xl bg-surface-container-low border border-outline-variant flex items-center justify-center p-4 text-center">
              <p class="font-body-sm text-body-sm text-on-surface-variant">Belum ada catatan siklus.</p>
            </div>
            <% } %>
          </div>
        </div>
        <div class="pt-4 mt-4 border-t border-outline-variant space-y-2">
          <div class="flex items-center justify-between font-body-sm text-body-sm">
            <span class="flex items-center gap-2 text-on-surface"><span class="w-2.5 h-2.5 rounded-full bg-primary-fixed"></span>Ringan</span>
            <span class="font-medium text-on-surface"><%= request.getAttribute("lightPct") %>%</span>
          </div>
          <div class="flex items-center justify-between font-body-sm text-body-sm">
            <span class="flex items-center gap-2 text-on-surface"><span class="w-2.5 h-2.5 rounded-full bg-primary-container"></span>Sedang</span>
            <span class="font-medium text-on-surface"><%= request.getAttribute("mediumPct") %>%</span>
          </div>
          <div class="flex items-center justify-between font-body-sm text-body-sm">
            <span class="flex items-center gap-2 text-on-surface"><span class="w-2.5 h-2.5 rounded-full bg-primary"></span>Berat</span>
            <span class="font-medium text-on-surface"><%= request.getAttribute("heavyPct") %>%</span>
          </div>
        </div>
      </article>
    </section>

    <!-- F8: Phase Pattern Summary -->
    <section class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6">
      <div class="mb-5">
        <h3 class="font-title-lg text-title-lg text-on-surface">Pola Gejala &amp; Suasana Hati per Fase Siklus (Informatif)</h3>
        <p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
          Rangkuman gejala yang paling sering tercatat dan suasana hati dominan di setiap fase berdasarkan catatan Anda.
        </p>
      </div>
      <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <% if (phaseSummaries != null) {
             for (PhaseSummary ps : phaseSummaries) { %>
        <div class="p-4 rounded-xl bg-surface-container-low border border-outline-variant space-y-3">
          <div class="flex items-center justify-between">
            <span class="font-title-md text-title-md text-primary"><%= ViewHelper.escapeHtml(ps.getPhaseName()) %></span>
            <span class="material-symbols-outlined text-[18px] text-primary"><%= ViewHelper.escapeHtml(ps.getIconName()) %></span>
          </div>
          <div>
            <p class="font-label-sm text-label-sm text-on-surface-variant">Gejala Terbanyak</p>
            <p class="font-body-md text-body-md text-on-surface mt-0.5"><%= ViewHelper.escapeHtml(ps.getTopSymptoms()) %></p>
          </div>
          <div>
            <p class="font-label-sm text-label-sm text-on-surface-variant">Suasana Hati Dominan</p>
            <span class="inline-block mt-1 px-2.5 py-0.5 rounded-full font-label-md text-label-md <%= ps.isPositiveMood() ? "bg-tertiary-fixed text-on-tertiary-fixed-variant" : "bg-surface-container-lowest border border-outline-variant text-on-surface" %>">
              <%= ViewHelper.escapeHtml(ps.getDominantMood()) %>
            </span>
          </div>
        </div>
        <%   }
           } %>
      </div>
    </section>
  </div>
</main>

<script>
  if (typeof Chart !== 'undefined') {
    <% if (hasCycleChart) { %>
    const figoBandPlugin = {
      id: 'figoBand',
      beforeDatasetsDraw(chart) {
        const { ctx, chartArea: { left, right }, scales: { y } } = chart;
        const yTop = y.getPixelForValue(38);
        const yBottom = y.getPixelForValue(24);
        ctx.save();
        ctx.fillStyle = 'rgba(150, 248, 171, 0.22)';
        ctx.fillRect(left, yTop, right - left, yBottom - yTop);
        ctx.restore();
      }
    };

    new Chart(document.getElementById('cycleTrendChart'), {
      type: 'line',
      data: {
        labels: <%= request.getAttribute("cycleLabelsJson") %>,
        datasets: [{
          label: 'Panjang Siklus (Hari)',
          data: <%= request.getAttribute("cycleSeriesJson") %>,
          borderColor: '#9c3a4f',
          backgroundColor: '#9c3a4f',
          borderWidth: 2.5,
          pointRadius: 5,
          pointHoverRadius: 7,
          pointBackgroundColor: '#ffffff',
          pointBorderColor: '#9c3a4f',
          pointBorderWidth: 2.5,
          tension: 0.25
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
          y: { min: 15, max: 45, ticks: { stepSize: 5, color: '#554244' }, grid: { color: '#eddfe2' } },
          x: { ticks: { color: '#554244' }, grid: { display: false } }
        }
      },
      plugins: [figoBandPlugin]
    });
    <% } %>

    <% if (hasSymptomData) { %>
    new Chart(document.getElementById('symptomFreqChart'), {
      type: 'bar',
      data: {
        labels: <%= request.getAttribute("symptomLabelsJson") %>,
        datasets: [{
          label: 'Jumlah Catatan',
          data: <%= request.getAttribute("symptomCountsJson") %>,
          backgroundColor: '#bb5267',
          borderRadius: 6,
          barThickness: 16
        }]
      },
      options: {
        indexAxis: 'y',
        responsive: true,
        maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
          x: { beginAtZero: true, ticks: { precision: 0, color: '#554244' }, grid: { color: '#eddfe2' } },
          y: { ticks: { color: '#1b1b1c' }, grid: { display: false } }
        }
      }
    });
    <% } %>

    <% if (hasFlowData) { %>
    new Chart(document.getElementById('flowDistChart'), {
      type: 'doughnut',
      data: {
        labels: ['Ringan', 'Sedang', 'Berat'],
        datasets: [{
          data: <%= request.getAttribute("flowCountsJson") %>,
          backgroundColor: ['#ffd9dd', '#bb5267', '#9c3a4f'],
          borderWidth: 0
        }]
      },
      options: {
        responsive: true,
        maintainAspectRatio: false,
        cutout: '66%',
        plugins: { legend: { display: false } }
      }
    });
    <% } %>
  }
</script>
</body>
</html>
