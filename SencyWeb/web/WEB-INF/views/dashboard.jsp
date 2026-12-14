<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sency.analytics.AnalysisResult" %>
<%@ page import="com.sency.controller.ViewHelper" %>
<%@ page import="com.sency.model.CycleRecord" %>
<%@ page import="com.sency.model.MoodLevel" %>
<%@ page import="com.sency.model.SymptomRecord" %>
<%@ page import="com.sency.model.User" %>
<%@ page import="java.util.List" %>
<%
    String ctx = request.getContextPath();
    User user = ViewHelper.currentUser(request);
    String todayFullLabel = (String) request.getAttribute("todayFullLabel");
    CycleRecord latestCycle = (CycleRecord) request.getAttribute("latestCycle");
    Integer totalCyclesObj = (Integer) request.getAttribute("totalCycles");
    int totalCycles = totalCyclesObj != null ? totalCyclesObj : 0;
    AnalysisResult prediction = (AnalysisResult) request.getAttribute("prediction");
    AnalysisResult pattern = (AnalysisResult) request.getAttribute("pattern");
    @SuppressWarnings("unchecked")
    List<SymptomRecord> recentSymptoms = (List<SymptomRecord>) request.getAttribute("recentSymptoms");
%>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title>Sency — Beranda</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
</head>
<body class="bg-background text-on-surface antialiased selection:bg-primary-fixed selection:text-on-primary-fixed">
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="ml-60 min-h-screen px-8 py-8">
  <div class="max-w-6xl mx-auto space-y-8">
    <%@ include file="/WEB-INF/views/partials/flash.jsp" %>

    <header class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
      <div>
        <h2 class="font-headline-lg text-headline-lg text-on-surface">Halo, <%= ViewHelper.escapeHtml(user != null ? user.getUsername() : "pengguna") %></h2>
        <p class="font-body-md text-body-md text-on-surface-variant mt-1"><%= ViewHelper.escapeHtml(todayFullLabel) %></p>
      </div>
      <div class="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-surface-container-lowest border border-outline-variant text-on-surface-variant font-label-md text-label-md self-start sm:self-auto">
        <span class="material-symbols-outlined text-[16px] text-primary">info</span>
        <span>Informatif • Bukan Diagnosis Medis</span>
      </div>
    </header>

    <section aria-label="Ringkasan Siklus" class="grid grid-cols-1 md:grid-cols-3 gap-gutter">
      <!-- Card 1: Siklus Terakhir -->
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <div>
          <div class="flex items-center justify-between gap-2">
            <h3 class="font-title-md text-title-md text-on-surface">Siklus Terakhir</h3>
            <span class="material-symbols-outlined text-[20px] text-primary">water_drop</span>
          </div>
          <% if (latestCycle != null) { %>
          <div class="mt-4 space-y-2.5">
            <div class="flex items-center justify-between text-body-md font-body-md">
              <span class="text-on-surface-variant">Mulai</span>
              <span class="font-medium text-on-surface"><%= ViewHelper.formatDate(latestCycle.getStartDate()) %></span>
            </div>
            <div class="flex items-center justify-between text-body-md font-body-md">
              <span class="text-on-surface-variant">Selesai</span>
              <span class="font-medium text-on-surface"><%= ViewHelper.formatDate(latestCycle.getEndDate()) %></span>
            </div>
            <div class="flex items-center justify-between text-body-md font-body-md">
              <span class="text-on-surface-variant">Durasi</span>
              <span class="font-semibold text-on-surface"><%= latestCycle.getBleedingDays() %> Hari</span>
            </div>
          </div>
          <% } else { %>
          <p class="font-body-md text-body-md text-on-surface-variant mt-4">
            Belum ada catatan siklus. Mulai catat siklus pertama Anda untuk melacak pola.
          </p>
          <% } %>
        </div>
        <div class="mt-5 pt-4 border-t border-outline-variant/60 flex items-center justify-between">
          <% if (latestCycle != null) { %>
          <span class="font-label-md text-label-md text-on-surface-variant">Aliran</span>
          <span class="inline-flex items-center px-2.5 py-1 rounded-full bg-primary-fixed text-primary font-label-md text-label-md">
            <%= ViewHelper.escapeHtml(latestCycle.getFlowLevel().getDisplayLabel()) %>
          </span>
          <% } else { %>
          <a href="<%= ctx %>/cycles" class="inline-flex items-center gap-1 font-label-lg text-label-lg text-primary hover:underline">
            <span>+ Catat Siklus Pertama</span>
          </a>
          <% } %>
        </div>
      </article>

      <!-- Card 2: Estimasi Siklus Berikutnya -->
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <div>
          <div class="flex items-center justify-between gap-2">
            <h3 class="font-title-md text-title-md text-on-surface">Estimasi Siklus Berikutnya</h3>
            <span class="material-symbols-outlined text-[20px] text-primary">event_upcoming</span>
          </div>
          <% if (prediction != null && prediction.isAvailable() && prediction.getEstimatedNextDate() != null) { %>
          <div class="mt-4">
            <div class="flex items-baseline gap-2.5 flex-wrap">
              <p class="font-headline-md text-headline-md text-primary"><%= ViewHelper.formatDate(prediction.getEstimatedNextDate()) %></p>
              <span class="inline-flex items-center px-2 py-0.5 rounded-full bg-primary-fixed/70 text-primary font-label-md text-label-md">
                <%= ViewHelper.escapeHtml(ViewHelper.relativeDaysLabel(prediction.getEstimatedNextDate())) %>
              </span>
            </div>
            <p class="font-body-md text-body-md text-on-surface-variant mt-2">
              Rentang perkiraan: <span class="text-on-surface font-medium"><%= ViewHelper.formatDateRange(prediction.getRangeStart(), prediction.getRangeEnd()) %></span>
            </p>
          </div>
          <% } else { %>
          <div class="mt-4 space-y-3">
            <span class="inline-flex items-center px-2.5 py-1 rounded-full bg-primary-fixed text-on-primary-fixed-variant font-label-md text-label-md">
              Data Belum Cukup
            </span>
            <p class="font-body-sm text-body-sm text-on-surface-variant">
              Butuh minimal 4 catatan siklus (3 jarak valid 15–90 hari). Saat ini tercatat <%= totalCycles %> catatan.
            </p>
          </div>
          <% } %>
        </div>
        <div class="mt-5 pt-4 border-t border-outline-variant/60">
          <p class="font-label-md text-label-md text-on-surface-variant">Metode Weighted Moving Average (WMA)</p>
        </div>
      </article>

      <!-- Card 3: Status Pola Siklus (FIGO) -->
      <article class="bg-surface-container-lowest border border-outline-variant rounded-xl p-6 flex flex-col justify-between">
        <div>
          <div class="flex items-center justify-between gap-2">
            <h3 class="font-title-md text-title-md text-on-surface">Status Pola Siklus (FIGO)</h3>
            <span class="material-symbols-outlined text-[20px] <%= (pattern != null && pattern.isAvailable() && pattern.isFlagged()) ? "text-error" : "text-tertiary" %>">
              <%= (pattern != null && pattern.isAvailable() && pattern.isFlagged()) ? "warning" : "verified" %>
            </span>
          </div>
          <div class="mt-4">
            <% if (pattern != null && pattern.isAvailable()) { %>
              <% if (pattern.isFlagged()) { %>
              <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-error-container text-on-error-container font-label-lg text-label-lg">
                <span class="w-2 h-2 rounded-full bg-error"></span>
                Perlu Diperhatikan
              </span>
              <% } else { %>
              <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-tertiary-fixed/50 text-tertiary font-label-lg text-label-lg">
                <span class="w-2 h-2 rounded-full bg-tertiary"></span>
                Dalam Rentang
              </span>
              <% } %>
              <p class="font-body-md text-body-md text-on-surface-variant mt-3">
                <%= ViewHelper.escapeHtml(pattern.getMessages().isEmpty() ? "" : pattern.getMessages().get(0)) %>
              </p>
            <% } else { %>
              <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed-variant font-label-lg text-label-lg">
                Menunggu Data
              </span>
              <p class="font-body-md text-body-md text-on-surface-variant mt-3">
                Penanda pola FIGO akan tampil otomatis setelah data siklus mencukupi.
              </p>
            <% } %>
          </div>
        </div>
        <div class="mt-5 pt-4 border-t border-outline-variant/60">
          <a class="inline-flex items-center gap-1 font-label-lg text-label-lg text-primary hover:text-on-primary-fixed-variant transition-colors duration-200" href="<%= ctx %>/analysis">
            <span>Lihat Detail Analisis</span>
            <span aria-hidden="true">→</span>
          </a>
        </div>
      </article>
    </section>

    <section aria-label="Aksi Cepat" class="space-y-4">
      <h3 class="font-title-lg text-title-lg text-on-surface">Aksi Cepat</h3>
      <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-gutter">
        <a href="<%= ctx %>/cycles" class="group flex items-center gap-3.5 p-4 rounded-xl bg-primary text-on-primary hover:bg-primary-container transition-colors duration-200">
          <div class="w-10 h-10 rounded-lg bg-on-primary/15 flex items-center justify-center shrink-0">
            <span class="material-symbols-outlined text-[22px]">add</span>
          </div>
          <span class="font-label-lg text-label-lg">+ Catat Siklus</span>
        </a>
        <a href="<%= ctx %>/symptoms" class="group flex items-center gap-3.5 p-4 rounded-xl bg-primary-fixed/60 border border-outline-variant text-primary hover:bg-primary-fixed transition-colors duration-200">
          <div class="w-10 h-10 rounded-lg bg-surface-container-lowest flex items-center justify-center shrink-0 text-primary">
            <span class="material-symbols-outlined text-[22px]">mood</span>
          </div>
          <span class="font-label-lg text-label-lg">+ Catat Gejala &amp; Suasana Hati</span>
        </a>
        <a href="<%= ctx %>/history" class="group flex items-center gap-3.5 p-4 rounded-xl bg-surface-container-lowest border border-outline-variant text-on-surface hover:border-primary/40 hover:bg-primary-fixed/30 transition-colors duration-200">
          <div class="w-10 h-10 rounded-lg bg-surface-container-low flex items-center justify-center shrink-0 text-on-surface-variant group-hover:text-primary">
            <span class="material-symbols-outlined text-[22px]">history</span>
          </div>
          <span class="font-label-lg text-label-lg">Lihat Riwayat</span>
        </a>
        <a href="<%= ctx %>/analysis" class="group flex items-center gap-3.5 p-4 rounded-xl bg-surface-container-lowest border border-outline-variant text-on-surface hover:border-primary/40 hover:bg-primary-fixed/30 transition-colors duration-200">
          <div class="w-10 h-10 rounded-lg bg-surface-container-low flex items-center justify-center shrink-0 text-on-surface-variant group-hover:text-primary">
            <span class="material-symbols-outlined text-[22px]">bar_chart</span>
          </div>
          <span class="font-label-lg text-label-lg">Buka Analisis Lengkap</span>
        </a>
      </div>
    </section>

    <section aria-label="Catatan Gejala Terbaru" class="space-y-4">
      <div class="flex items-center justify-between">
        <h3 class="font-title-lg text-title-lg text-on-surface">Catatan Gejala Terbaru</h3>
        <a class="font-label-lg text-label-lg text-primary hover:underline" href="<%= ctx %>/history?tab=symptoms">Lihat Semua</a>
      </div>
      <div class="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden">
        <div class="overflow-x-auto">
          <table class="w-full text-left border-collapse">
            <thead>
              <tr class="border-b border-outline-variant bg-surface-container-low/60">
                <th class="py-3.5 px-6 font-label-md text-label-md text-on-surface-variant">Tanggal</th>
                <th class="py-3.5 px-6 font-label-md text-label-md text-on-surface-variant">Gejala</th>
                <th class="py-3.5 px-6 font-label-md text-label-md text-on-surface-variant">Tingkat Keparahan</th>
                <th class="py-3.5 px-6 font-label-md text-label-md text-on-surface-variant">Suasana Hati</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-outline-variant/70">
              <% if (recentSymptoms == null || recentSymptoms.isEmpty()) { %>
              <tr>
                <td colspan="4" class="py-8 px-6 text-center font-body-md text-body-md text-on-surface-variant">
                  Belum ada catatan gejala. Klik <a href="<%= ctx %>/symptoms" class="text-primary font-medium hover:underline">+ Catat Gejala &amp; Suasana Hati</a> untuk mulai mencatat.
                </td>
              </tr>
              <% } else {
                   for (SymptomRecord s : recentSymptoms) {
                     String moodBadge = "bg-surface-container text-on-surface-variant";
                     String moodIcon = "sentiment_neutral";
                     if (s.getMood() == MoodLevel.HAPPY) {
                       moodBadge = "bg-tertiary-fixed/40 text-tertiary";
                       moodIcon = "sentiment_satisfied";
                     } else if (s.getMood() == MoodLevel.SAD) {
                       moodBadge = "bg-error-container/60 text-on-error-container";
                       moodIcon = "sentiment_dissatisfied";
                     }
              %>
              <tr class="hover:bg-surface-container-low/40 transition-colors duration-150">
                <td class="py-4 px-6 font-body-md text-body-md text-on-surface-variant"><%= ViewHelper.formatDate(s.getDate()) %></td>
                <td class="py-4 px-6 font-body-md text-body-md font-medium text-on-surface"><%= ViewHelper.escapeHtml(s.getSymptomType().getLabel()) %></td>
                <td class="py-4 px-6">
                  <span class="inline-flex items-center px-2.5 py-0.5 rounded-full <%= s.getSeverity() >= 3 ? "bg-primary-fixed text-primary" : "bg-secondary-container text-on-secondary-fixed-variant" %> font-label-md text-label-md">
                    <%= s.getSeverity() %>/5
                  </span>
                </td>
                <td class="py-4 px-6">
                  <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full <%= moodBadge %> font-label-md text-label-md">
                    <span class="material-symbols-outlined text-[16px]"><%= moodIcon %></span>
                    <span><%= ViewHelper.escapeHtml(s.getMood().getLabel()) %></span>
                  </span>
                </td>
              </tr>
              <%   }
                 } %>
            </tbody>
          </table>
        </div>
      </div>
    </section>
  </div>
</main>
</body>
</html>
