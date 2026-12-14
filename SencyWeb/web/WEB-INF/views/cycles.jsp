<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sency.controller.ViewHelper" %>
<%@ page import="com.sency.model.CycleRecord" %>
<%@ page import="com.sency.model.FlowLevel" %>
<%@ page import="com.sency.service.CycleService.CycleViewItem" %>
<%@ page import="java.util.List" %>
<%
    String ctx = request.getContextPath();
    CycleRecord editing = (CycleRecord) request.getAttribute("editingCycle");
    boolean isEdit = (editing != null);
    String todayIso = (String) request.getAttribute("todayIso");
    String startDateVal = isEdit
            ? editing.getStartDate().toString()
            : (request.getAttribute("formStartDate") != null ? (String) request.getAttribute("formStartDate") : todayIso);
    String bleedingDaysVal = isEdit
            ? String.valueOf(editing.getBleedingDays())
            : (request.getAttribute("formBleedingDays") != null ? (String) request.getAttribute("formBleedingDays") : "5");
    String flowVal = isEdit
            ? editing.getFlowLevel().name()
            : (request.getAttribute("formFlowLevel") != null ? (String) request.getAttribute("formFlowLevel") : "MEDIUM");

    @SuppressWarnings("unchecked")
    List<CycleViewItem> cycleItems = (List<CycleViewItem>) request.getAttribute("cycleItems");
    @SuppressWarnings("unchecked")
    List<String> gapWarnings = (List<String>) request.getAttribute("gapWarnings");
    Boolean duplicateConflict = (Boolean) request.getAttribute("duplicateConflict");
    boolean showDupModal = Boolean.TRUE.equals(duplicateConflict);
%>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title>Sency — Catat Siklus Menstruasi</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
</head>
<body class="bg-background text-on-surface font-body-md text-body-md antialiased">
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="ml-60 min-h-screen p-8">
  <div class="max-w-7xl mx-auto space-y-6">
    <%@ include file="/WEB-INF/views/partials/flash.jsp" %>

    <header class="flex flex-col gap-1">
      <h2 class="font-headline-lg text-headline-lg text-on-surface">Catat Siklus Menstruasi</h2>
      <p class="font-body-md text-body-md text-on-surface-variant">Tambahkan atau perbarui catatan periode menstruasi Anda.</p>
    </header>

    <div class="grid grid-cols-12 gap-6 items-start">
      <!-- Left Card: Formulir Catatan Siklus -->
      <section class="col-span-12 lg:col-span-5 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-5">
        <div class="flex items-center justify-between border-b border-outline-variant pb-4">
          <h3 class="font-title-lg text-title-lg text-on-surface">Formulir Catatan Siklus</h3>
          <span class="inline-flex items-center px-2.5 py-0.5 rounded-full bg-primary-fixed font-label-sm text-label-sm text-primary">
            <%= isEdit ? "Mode Ubah" : "Input Baru" %>
          </span>
        </div>

        <form action="<%= ctx %>/cycles" method="post" class="space-y-5">
          <input type="hidden" name="action" value="<%= isEdit ? "update" : "create" %>"/>
          <% if (isEdit) { %>
          <input type="hidden" name="id" value="<%= editing.getId() %>"/>
          <% } %>

          <div class="space-y-1.5">
            <label class="block font-label-lg text-label-lg text-on-surface" for="tanggal-mulai">Tanggal Mulai</label>
            <input class="w-full px-3.5 py-2.5 bg-surface-container-lowest border border-outline-variant rounded-lg font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary-fixed transition-colors"
                   id="tanggal-mulai" name="startDate" max="<%= ViewHelper.escapeHtml(todayIso) %>" type="date"
                   value="<%= ViewHelper.escapeHtml(startDateVal) %>" required/>
            <p class="font-label-md text-label-md text-on-surface-variant">Tidak boleh tanggal di masa depan</p>
          </div>

          <div class="space-y-2">
            <label class="block font-label-lg text-label-lg text-on-surface" for="durasi-menstruasi">Durasi Menstruasi (Hari)</label>
            <div class="flex items-center gap-3">
              <button aria-label="Kurangi durasi" class="w-10 h-10 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-center text-on-surface hover:bg-primary-fixed hover:text-primary transition-colors" id="btn-minus" type="button">
                <span class="material-symbols-outlined text-[18px]">remove</span>
              </button>
              <input class="w-20 text-center py-2 bg-surface-container-lowest border border-outline-variant rounded-lg font-title-md text-title-md text-on-surface focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary-fixed"
                     id="durasi-menstruasi" name="bleedingDays" max="14" min="1" type="number"
                     value="<%= ViewHelper.escapeHtml(bleedingDaysVal) %>" required/>
              <button aria-label="Tambah durasi" class="w-10 h-10 rounded-lg bg-surface-container-low border border-outline-variant flex items-center justify-center text-on-surface hover:bg-primary-fixed hover:text-primary transition-colors" id="btn-plus" type="button">
                <span class="material-symbols-outlined text-[18px]">add</span>
              </button>
              <span class="font-body-sm text-body-sm text-on-surface-variant">Rentang 1–14 hari</span>
            </div>
            <div id="figo-banner" class="hidden flex items-start gap-2.5 p-3 rounded-lg bg-secondary-fixed border border-outline-variant text-on-secondary-fixed">
              <span class="material-symbols-outlined text-[18px] text-primary shrink-0 mt-0.5">info</span>
              <p class="font-body-sm text-body-sm">Catatan: Durasi lebih dari 8 hari melewati batas umum acuan FIGO.</p>
            </div>
          </div>

          <div class="space-y-2">
            <span class="block font-label-lg text-label-lg text-on-surface">Tingkat Aliran</span>
            <input type="hidden" id="flow-input" name="flowLevel" value="<%= ViewHelper.escapeHtml(flowVal) %>"/>
            <div aria-label="Tingkat Aliran" class="grid grid-cols-3 gap-2.5" role="radiogroup">
              <% for (FlowLevel fl : FlowLevel.values()) {
                   boolean active = fl.name().equals(flowVal);
              %>
              <button type="button" data-flow="<%= fl.name() %>"
                      class="flow-pill flex flex-col items-center justify-center gap-1.5 py-3 px-2 rounded-xl border transition-colors <%= active ? "bg-primary-fixed border-primary text-primary font-semibold" : "bg-surface-container-lowest border-outline-variant text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
                <span class="material-symbols-outlined text-[20px]" style="<%= active ? "font-variation-settings: 'FILL' 1;" : "" %>">water_drop</span>
                <span class="font-label-md text-label-md text-center"><%= ViewHelper.escapeHtml(fl.getDisplayLabel()) %></span>
              </button>
              <% } %>
            </div>
          </div>

          <div class="flex items-center gap-3 pt-1">
            <button class="flex-1 py-2.5 px-5 rounded-lg bg-primary text-on-primary font-label-lg text-label-lg hover:bg-primary-container transition-colors" type="submit">
              <%= isEdit ? "Perbarui Catatan" : "Simpan Catatan" %>
            </button>
            <a href="<%= ctx %>/cycles" class="py-2.5 px-4 rounded-lg bg-surface-container-lowest border border-outline-variant text-on-surface-variant font-label-lg text-label-lg hover:bg-primary-fixed hover:text-primary transition-colors">
              <%= isEdit ? "Batal" : "Reset" %>
            </a>
          </div>
        </form>

        <div class="flex items-start gap-2.5 p-3 rounded-lg bg-secondary-fixed border border-outline-variant text-on-secondary-fixed">
          <span class="material-symbols-outlined text-[18px] text-primary shrink-0 mt-0.5">warning</span>
          <p class="font-body-sm text-body-sm">
            Peringatan: Jarak siklus &lt; 15 atau &gt; 90 hari tetap tersimpan, namun tidak dipakai dalam perhitungan estimasi WMA.
          </p>
        </div>

        <% if (gapWarnings != null && !gapWarnings.isEmpty()) { %>
        <div class="space-y-1.5 p-3 rounded-lg bg-error-container/40 border border-error/20 text-on-error-container">
          <% for (String w : gapWarnings) { %>
          <p class="font-body-sm text-body-sm">• <%= ViewHelper.escapeHtml(w) %></p>
          <% } %>
        </div>
        <% } %>
      </section>

      <!-- Right Card: Daftar Catatan Siklus -->
      <section class="col-span-12 lg:col-span-7 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-4">
        <div class="flex items-center justify-between border-b border-outline-variant pb-4">
          <div>
            <h3 class="font-title-lg text-title-lg text-on-surface">Daftar Catatan Siklus</h3>
            <p class="font-body-sm text-body-sm text-on-surface-variant">Urutan terbaru hingga terlama beserta hasil hitung otomatis</p>
          </div>
          <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-surface-container-low border border-outline-variant font-label-md text-label-md text-on-surface-variant">
            <span class="material-symbols-outlined text-[15px]">event_note</span>
            <%= cycleItems != null ? cycleItems.size() : 0 %> Catatan
          </span>
        </div>

        <div class="overflow-x-auto">
          <table class="w-full text-left border-collapse">
            <thead>
              <tr class="border-b border-outline-variant text-on-surface-variant">
                <th class="py-3 pr-3 font-label-md text-label-md">Tanggal Mulai</th>
                <th class="py-3 px-3 font-label-md text-label-md">Tanggal Selesai</th>
                <th class="py-3 px-3 font-label-md text-label-md">Durasi</th>
                <th class="py-3 px-3 font-label-md text-label-md">Tingkat Aliran</th>
                <th class="py-3 px-3 font-label-md text-label-md">Panjang Siklus</th>
                <th class="py-3 pl-3 font-label-md text-label-md text-right">Aksi</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-outline-variant font-body-sm text-body-sm">
              <% if (cycleItems == null || cycleItems.isEmpty()) { %>
              <tr>
                <td colspan="6" class="py-8 text-center text-on-surface-variant">Belum ada catatan siklus tersimpan.</td>
              </tr>
              <% } else {
                   for (CycleViewItem item : cycleItems) {
                     CycleRecord c = item.getCycle();
                     String flowPill = "bg-primary-fixed text-primary";
                     if (c.getFlowLevel() == FlowLevel.HEAVY) {
                       flowPill = "bg-error-container text-on-error-container";
                     } else if (c.getFlowLevel() == FlowLevel.LIGHT) {
                       flowPill = "bg-tertiary-fixed text-on-tertiary-fixed-variant";
                     }
              %>
              <tr class="hover:bg-surface-container-low transition-colors">
                <td class="py-3.5 pr-3 font-medium text-on-surface whitespace-nowrap"><%= ViewHelper.formatDate(c.getStartDate()) %></td>
                <td class="py-3.5 px-3 text-on-surface-variant whitespace-nowrap"><%= ViewHelper.formatDate(c.getEndDate()) %></td>
                <td class="py-3.5 px-3 text-on-surface whitespace-nowrap">
                  <%= c.getBleedingDays() %> Hari
                  <% if (c.isExtendedBleeding()) { %>
                  <span class="ml-1 inline-flex items-center px-1.5 py-0.5 rounded bg-secondary-fixed text-primary font-label-sm text-label-sm">&gt;8h</span>
                  <% } %>
                </td>
                <td class="py-3.5 px-3 whitespace-nowrap">
                  <span class="inline-flex items-center px-2.5 py-0.5 rounded-full <%= flowPill %> font-label-sm text-label-sm"><%= c.getFlowLevel().name() %></span>
                </td>
                <td class="py-3.5 px-3 text-on-surface whitespace-nowrap">
                  <% if (item.getCycleLengthDays() == null) { %>
                    <span class="text-on-surface-variant">Terbaru</span>
                  <% } else if (item.isGapOutOfRange()) { %>
                    <span><%= item.getCycleLengthDays() %> Hari</span>
                    <span class="ml-1 inline-flex items-center px-2 py-0.5 rounded-full bg-secondary-fixed text-on-primary-fixed-variant font-label-sm text-label-sm"><%= ViewHelper.escapeHtml(item.getGapNote()) %></span>
                  <% } else { %>
                    <%= item.getCycleLengthDays() %> Hari
                  <% } %>
                </td>
                <td class="py-3.5 pl-3 text-right whitespace-nowrap">
                  <div class="inline-flex items-center gap-1">
                    <a href="<%= ctx %>/cycles?editId=<%= c.getId() %>" class="p-1.5 rounded-lg text-on-surface-variant hover:bg-primary-fixed hover:text-primary transition-colors" title="Ubah">
                      <span class="material-symbols-outlined text-[18px]">edit</span>
                    </a>
                    <form action="<%= ctx %>/cycles" method="post" onsubmit="return confirm('Hapus catatan siklus ini?');" class="inline">
                      <input type="hidden" name="action" value="delete"/>
                      <input type="hidden" name="id" value="<%= c.getId() %>"/>
                      <button class="p-1.5 rounded-lg text-on-surface-variant hover:bg-error-container hover:text-error transition-colors" title="Hapus" type="submit">
                        <span class="material-symbols-outlined text-[18px]">delete</span>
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
    </div>
  </div>
</main>

<% if (showDupModal) {
     String cStart = (String) request.getAttribute("conflictStartDate");
     String cDateFmt = (String) request.getAttribute("conflictDateFormatted");
     String cDays = (String) request.getAttribute("conflictBleedingDays");
     String cFlow = (String) request.getAttribute("conflictFlowLevel");
%>
<div aria-labelledby="modal-title" class="fixed bottom-6 right-6 w-96 bg-surface-container-lowest border border-outline-variant rounded-xl p-5 shadow-lg z-40 space-y-4" id="duplicate-modal" role="dialog">
  <div class="flex items-start justify-between gap-3">
    <div class="flex items-center gap-2.5">
      <div class="w-8 h-8 rounded-full bg-primary-fixed text-primary flex items-center justify-center shrink-0">
        <span class="material-symbols-outlined text-[18px]">event_repeat</span>
      </div>
      <h4 class="font-title-md text-title-md text-on-surface" id="modal-title">Konfirmasi Tanggal Duplikat</h4>
    </div>
    <button aria-label="Tutup dialog" onclick="document.getElementById('duplicate-modal').remove()" class="text-on-surface-variant hover:text-on-surface transition-colors" type="button">
      <span class="material-symbols-outlined text-[18px]">close</span>
    </button>
  </div>
  <p class="font-body-sm text-body-sm text-on-surface-variant">
    Catatan siklus pada tanggal <span class="font-medium text-on-surface"><%= ViewHelper.escapeHtml(cDateFmt) %></span> sudah ada. Pilih <strong>Perbarui</strong> untuk menimpa catatan atau <strong>Batal</strong>.
  </p>
  <div class="flex items-center justify-end gap-2.5 pt-1">
    <button onclick="document.getElementById('duplicate-modal').remove()" class="py-2 px-4 rounded-lg bg-surface-container-lowest border border-outline-variant text-on-surface-variant font-label-lg text-label-lg hover:bg-primary-fixed hover:text-primary transition-colors" type="button">
      Batal
    </button>
    <form action="<%= ctx %>/cycles" method="post">
      <input type="hidden" name="action" value="overwrite"/>
      <input type="hidden" name="startDate" value="<%= ViewHelper.escapeHtml(cStart) %>"/>
      <input type="hidden" name="bleedingDays" value="<%= ViewHelper.escapeHtml(cDays) %>"/>
      <input type="hidden" name="flowLevel" value="<%= ViewHelper.escapeHtml(cFlow) %>"/>
      <button class="py-2 px-4 rounded-lg bg-primary text-on-primary font-label-lg text-label-lg hover:bg-primary-container transition-colors" type="submit">
        Perbarui
      </button>
    </form>
  </div>
</div>
<% } %>

<script>
  (function () {
    const durInput = document.getElementById('durasi-menstruasi');
    const figoBanner = document.getElementById('figo-banner');
    const btnMinus = document.getElementById('btn-minus');
    const btnPlus = document.getElementById('btn-plus');
    const flowInput = document.getElementById('flow-input');
    const flowPills = document.querySelectorAll('.flow-pill');

    function syncFigoBanner() {
      const val = parseInt(durInput.value || '0', 10);
      if (val > 8) {
        figoBanner.classList.remove('hidden');
      } else {
        figoBanner.classList.add('hidden');
      }
    }

    if (btnMinus && btnPlus && durInput) {
      btnMinus.addEventListener('click', () => {
        const current = parseInt(durInput.value || '5', 10);
        if (current > 1) {
          durInput.value = current - 1;
          syncFigoBanner();
        }
      });
      btnPlus.addEventListener('click', () => {
        const current = parseInt(durInput.value || '5', 10);
        if (current < 14) {
          durInput.value = current + 1;
          syncFigoBanner();
        }
      });
      durInput.addEventListener('input', syncFigoBanner);
      syncFigoBanner();
    }

    flowPills.forEach(pill => {
      pill.addEventListener('click', () => {
        const flow = pill.getAttribute('data-flow');
        flowInput.value = flow;
        flowPills.forEach(p => {
          const isSel = p === pill;
          p.className = 'flow-pill flex flex-col items-center justify-center gap-1.5 py-3 px-2 rounded-xl border transition-colors ' +
            (isSel ? 'bg-primary-fixed border-primary text-primary font-semibold'
                   : 'bg-surface-container-lowest border-outline-variant text-on-surface-variant hover:bg-primary-fixed hover:text-primary');
          const icon = p.querySelector('.material-symbols-outlined');
          if (icon) icon.style.fontVariationSettings = isSel ? "'FILL' 1" : "'FILL' 0";
        });
      });
    });
  })();
</script>
</body>
</html>
