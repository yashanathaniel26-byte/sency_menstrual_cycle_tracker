<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sency.controller.ViewHelper" %>
<%@ page import="com.sency.model.CycleRecord" %>
<%@ page import="com.sency.model.FlowLevel" %>
<%@ page import="com.sency.model.MoodLevel" %>
<%@ page import="com.sency.model.SymptomRecord" %>
<%@ page import="com.sency.service.CycleService.CycleViewItem" %>
<%@ page import="java.util.List" %>
<%
    String ctx = request.getContextPath();
    String activeTab = (String) request.getAttribute("activeTab");
    if (activeTab == null) activeTab = "all";
    String fromVal = (String) request.getAttribute("fromValue");
    String toVal = (String) request.getAttribute("toValue");
    @SuppressWarnings("unchecked")
    List<CycleViewItem> cycleItems = (List<CycleViewItem>) request.getAttribute("cycleItems");
    @SuppressWarnings("unchecked")
    List<SymptomRecord> symptoms = (List<SymptomRecord>) request.getAttribute("symptoms");
    boolean showCycles = "all".equals(activeTab) || "cycles".equals(activeTab);
    boolean showSymptoms = "all".equals(activeTab) || "symptoms".equals(activeTab);
%>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title>Sency — Riwayat Pencatatan</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
</head>
<body class="bg-background text-on-surface antialiased min-h-screen">
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="lg:ml-60 min-h-screen px-4 sm:px-6 lg:px-margin py-space-xl">
  <div class="max-w-7xl mx-auto flex flex-col gap-space-lg">
    <%@ include file="/WEB-INF/views/partials/flash.jsp" %>

    <header class="flex flex-col sm:flex-row sm:items-end sm:justify-between gap-space-md">
      <div>
        <h2 class="font-headline-lg text-headline-lg text-on-surface">Riwayat Pencatatan</h2>
        <p class="font-body-md text-body-md text-on-surface-variant mt-1">Lihat, filter, ubah, atau hapus riwayat siklus dan gejala Anda.</p>
      </div>
    </header>

    <section aria-label="Filter Riwayat" class="bg-surface-container-lowest border border-outline-variant rounded-xl p-space-lg">
      <div class="flex flex-col xl:flex-row xl:items-end justify-between gap-space-md">
        <form action="<%= ctx %>/history" method="get" class="flex flex-wrap items-end gap-space-md">
          <input type="hidden" name="tab" value="<%= ViewHelper.escapeHtml(activeTab) %>"/>
          <div class="flex flex-col gap-1.5">
            <label class="font-label-md text-label-md text-on-surface-variant" for="date-from">Dari Tanggal</label>
            <input class="bg-surface-container-lowest border border-outline-variant rounded-lg px-3.5 py-2.5 font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary-fixed transition-colors"
                   id="date-from" name="from" type="date" value="<%= ViewHelper.escapeHtml(fromVal) %>"/>
          </div>
          <div class="flex flex-col gap-1.5">
            <label class="font-label-md text-label-md text-on-surface-variant" for="date-to">Sampai Tanggal</label>
            <input class="bg-surface-container-lowest border border-outline-variant rounded-lg px-3.5 py-2.5 font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary-fixed transition-colors"
                   id="date-to" name="to" type="date" value="<%= ViewHelper.escapeHtml(toVal) %>"/>
          </div>
          <div class="flex items-center gap-space-sm">
            <button class="inline-flex items-center gap-2 bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg px-5 py-2.5 rounded-lg transition-colors duration-200" type="submit">
              <span class="material-symbols-outlined" style="font-size: 18px;">filter_list</span>
              <span>Terapkan Filter</span>
            </button>
            <a href="<%= ctx %>/history?tab=<%= ViewHelper.escapeHtml(activeTab) %>" class="inline-flex items-center gap-2 bg-primary-fixed hover:bg-secondary-fixed text-primary border border-outline-variant font-label-lg text-label-lg px-4 py-2.5 rounded-lg transition-colors duration-200">
              <span>Reset Filter</span>
            </a>
          </div>
        </form>

        <div aria-label="Tampilan Riwayat" class="inline-flex p-1 bg-surface-container-low border border-outline-variant rounded-xl self-start xl:self-end" role="tablist">
          <% String qRange = "&from=" + ViewHelper.escapeHtml(fromVal) + "&to=" + ViewHelper.escapeHtml(toVal); %>
          <a href="<%= ctx %>/history?tab=all<%= qRange %>" role="tab" aria-selected="<%= "all".equals(activeTab) %>"
             class="px-4 py-2 rounded-lg font-label-lg text-label-lg transition-colors duration-200 <%= "all".equals(activeTab) ? "bg-surface-container-lowest text-primary border border-outline-variant font-semibold" : "text-on-surface-variant hover:text-primary" %>">
            Semua
          </a>
          <a href="<%= ctx %>/history?tab=cycles<%= qRange %>" role="tab" aria-selected="<%= "cycles".equals(activeTab) %>"
             class="px-4 py-2 rounded-lg font-label-lg text-label-lg transition-colors duration-200 <%= "cycles".equals(activeTab) ? "bg-surface-container-lowest text-primary border border-outline-variant font-semibold" : "text-on-surface-variant hover:text-primary" %>">
            Riwayat Siklus
          </a>
          <a href="<%= ctx %>/history?tab=symptoms<%= qRange %>" role="tab" aria-selected="<%= "symptoms".equals(activeTab) %>"
             class="px-4 py-2 rounded-lg font-label-lg text-label-lg transition-colors duration-200 <%= "symptoms".equals(activeTab) ? "bg-surface-container-lowest text-primary border border-outline-variant font-semibold" : "text-on-surface-variant hover:text-primary" %>">
            Riwayat Gejala
          </a>
        </div>
      </div>
    </section>

    <% if (showCycles) { %>
    <section class="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden" id="section-cycles">
      <div class="px-space-lg py-space-md border-b border-outline-variant flex items-center justify-between">
        <div class="flex items-center gap-space-sm">
          <span class="material-symbols-outlined text-primary">calendar_month</span>
          <h3 class="font-title-lg text-title-lg text-on-surface">Riwayat Siklus Menstruasi</h3>
        </div>
        <span class="font-label-md text-label-md text-on-surface-variant bg-surface-container-low px-3 py-1 rounded-full border border-outline-variant">
          <%= cycleItems != null ? cycleItems.size() : 0 %> Catatan
        </span>
      </div>
      <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse">
          <thead>
            <tr class="border-b border-outline-variant bg-surface-container-low">
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Tanggal Mulai</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Tanggal Selesai (Otomatis)</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Durasi (Hari)</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Tingkat Aliran</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Panjang Siklus (Otomatis)</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant text-right">Aksi</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-outline-variant">
            <% if (cycleItems == null || cycleItems.isEmpty()) { %>
            <tr>
              <td colspan="6" class="py-8 px-space-lg text-center font-body-md text-body-md text-on-surface-variant">
                Tidak ada riwayat siklus pada rentang tanggal ini.
              </td>
            </tr>
            <% } else {
                 for (CycleViewItem item : cycleItems) {
                   CycleRecord c = item.getCycle();
                   String flowCls = "bg-primary-fixed text-primary";
                   if (c.getFlowLevel() == FlowLevel.HEAVY) {
                     flowCls = "bg-error-container text-on-error-container";
                   } else if (c.getFlowLevel() == FlowLevel.LIGHT) {
                     flowCls = "bg-secondary-container text-on-secondary-fixed-variant";
                   }
            %>
            <tr class="hover:bg-surface-container-low transition-colors">
              <td class="py-4 px-space-lg font-body-md text-body-md text-on-surface font-medium"><%= ViewHelper.formatDate(c.getStartDate()) %></td>
              <td class="py-4 px-space-lg font-body-md text-body-md text-on-surface-variant"><%= ViewHelper.formatDate(c.getEndDate()) %></td>
              <td class="py-4 px-space-lg font-body-md text-body-md text-on-surface"><%= c.getBleedingDays() %> Hari</td>
              <td class="py-4 px-space-lg">
                <span class="inline-flex items-center px-3 py-1 rounded-full <%= flowCls %> font-label-md text-label-md"><%= ViewHelper.escapeHtml(c.getFlowLevel().getDisplayLabel()) %></span>
              </td>
              <td class="py-4 px-space-lg">
                <% if (item.getCycleLengthDays() == null) { %>
                <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-tertiary-fixed text-on-tertiary-fixed-variant font-label-md text-label-md">
                  <span class="w-1.5 h-1.5 rounded-full bg-tertiary"></span>
                  Siklus Berjalan / Terbaru
                </span>
                <% } else if (item.isGapOutOfRange()) { %>
                <div class="flex flex-wrap items-center gap-2">
                  <span class="font-body-md text-body-md text-on-surface"><%= item.getCycleLengthDays() %> Hari</span>
                  <span class="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-secondary-fixed text-on-primary-fixed-variant font-label-sm text-label-sm border border-outline-variant">
                    <span class="material-symbols-outlined" style="font-size: 14px;">warning</span>
                    <%= ViewHelper.escapeHtml(item.getGapNote()) %>
                  </span>
                </div>
                <% } else { %>
                <span class="font-body-md text-body-md text-on-surface"><%= item.getCycleLengthDays() %> Hari</span>
                <% } %>
              </td>
              <td class="py-4 px-space-lg text-right">
                <div class="inline-flex items-center gap-1">
                  <a href="<%= ctx %>/cycles?editId=<%= c.getId() %>" class="p-2 rounded-lg text-on-surface-variant hover:bg-primary-fixed hover:text-primary transition-colors" title="Ubah">
                    <span class="material-symbols-outlined" style="font-size: 18px;">edit</span>
                  </a>
                  <form action="<%= ctx %>/cycles" method="post" onsubmit="return confirm('Hapus catatan siklus ini?');" class="inline">
                    <input type="hidden" name="action" value="delete"/>
                    <input type="hidden" name="redirectTo" value="history"/>
                    <input type="hidden" name="id" value="<%= c.getId() %>"/>
                    <button class="p-2 rounded-lg text-on-surface-variant hover:bg-error-container hover:text-on-error-container transition-colors" title="Hapus" type="submit">
                      <span class="material-symbols-outlined" style="font-size: 18px;">delete_outline</span>
                    </button>
                  </form>
                </div>
              </td>
            </tr>
            <%   }
               } %>
          </tbody>
        </table>
      </div>
    </section>
    <% } %>

    <% if (showSymptoms) { %>
    <section class="bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden" id="section-symptoms">
      <div class="px-space-lg py-space-md border-b border-outline-variant flex items-center justify-between">
        <div class="flex items-center gap-space-sm">
          <span class="material-symbols-outlined text-primary">medical_services</span>
          <h3 class="font-title-lg text-title-lg text-on-surface">Riwayat Gejala &amp; Suasana Hati</h3>
        </div>
        <span class="font-label-md text-label-md text-on-surface-variant bg-surface-container-low px-3 py-1 rounded-full border border-outline-variant">
          <%= symptoms != null ? symptoms.size() : 0 %> Catatan
        </span>
      </div>
      <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse">
          <thead>
            <tr class="border-b border-outline-variant bg-surface-container-low">
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Tanggal</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Jenis Gejala</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Tingkat Keparahan (1–5)</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant">Suasana Hati</th>
              <th class="py-3.5 px-space-lg font-label-md text-label-md text-on-surface-variant text-right">Aksi</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-outline-variant">
            <% if (symptoms == null || symptoms.isEmpty()) { %>
            <tr>
              <td colspan="5" class="py-8 px-space-lg text-center font-body-md text-body-md text-on-surface-variant">
                Tidak ada riwayat gejala pada rentang tanggal ini.
              </td>
            </tr>
            <% } else {
                 for (SymptomRecord s : symptoms) {
                   int pct = s.getSeverity() * 20;
                   String moodCls = "bg-secondary-container text-on-secondary-fixed-variant";
                   if (s.getMood() == MoodLevel.HAPPY) {
                     moodCls = "bg-tertiary-fixed text-on-tertiary-fixed-variant";
                   } else if (s.getMood() == MoodLevel.SAD) {
                     moodCls = "bg-error-container text-on-error-container";
                   }
            %>
            <tr class="hover:bg-surface-container-low transition-colors">
              <td class="py-4 px-space-lg font-body-md text-body-md text-on-surface font-medium"><%= ViewHelper.formatDate(s.getDate()) %></td>
              <td class="py-4 px-space-lg font-body-md text-body-md text-on-surface"><%= ViewHelper.escapeHtml(s.getSymptomType().getLabel()) %></td>
              <td class="py-4 px-space-lg">
                <div class="flex items-center gap-3">
                  <div class="w-28 h-2 bg-surface-container rounded-full overflow-hidden">
                    <div class="h-full bg-primary rounded-full" style="width: <%= pct %>%;"></div>
                  </div>
                  <span class="font-label-md text-label-md text-on-surface-variant"><%= s.getSeverity() %>/5</span>
                </div>
              </td>
              <td class="py-4 px-space-lg">
                <span class="inline-flex items-center px-3 py-1 rounded-full <%= moodCls %> font-label-md text-label-md"><%= ViewHelper.escapeHtml(s.getMood().getLabel()) %></span>
              </td>
              <td class="py-4 px-space-lg text-right">
                <div class="inline-flex items-center gap-1">
                  <a href="<%= ctx %>/symptoms?editId=<%= s.getId() %>" class="p-2 rounded-lg text-on-surface-variant hover:bg-primary-fixed hover:text-primary transition-colors" title="Ubah">
                    <span class="material-symbols-outlined" style="font-size: 18px;">edit</span>
                  </a>
                  <form action="<%= ctx %>/symptoms" method="post" onsubmit="return confirm('Hapus catatan gejala ini?');" class="inline">
                    <input type="hidden" name="action" value="delete"/>
                    <input type="hidden" name="redirectTo" value="history"/>
                    <input type="hidden" name="id" value="<%= s.getId() %>"/>
                    <button class="p-2 rounded-lg text-on-surface-variant hover:bg-error-container hover:text-on-error-container transition-colors" title="Hapus" type="submit">
                      <span class="material-symbols-outlined" style="font-size: 18px;">delete_outline</span>
                    </button>
                  </form>
                </div>
              </td>
            </tr>
            <%   }
               } %>
          </tbody>
        </table>
      </div>
    </section>
    <% } %>
  </div>
</main>
</body>
</html>
