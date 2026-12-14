<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sency.controller.ViewHelper" %>
<%@ page import="com.sency.model.MoodLevel" %>
<%@ page import="com.sency.model.SymptomRecord" %>
<%@ page import="com.sency.model.SymptomType" %>
<%@ page import="java.util.List" %>
<%
    String ctx = request.getContextPath();
    SymptomRecord editing = (SymptomRecord) request.getAttribute("editingSymptom");
    boolean isEdit = (editing != null);
    String todayIso = (String) request.getAttribute("todayIso");

    String dateVal = isEdit
            ? editing.getDate().toString()
            : (request.getAttribute("formDate") != null ? (String) request.getAttribute("formDate") : todayIso);
    String typeVal = isEdit
            ? editing.getSymptomType().name()
            : (request.getAttribute("formSymptomType") != null ? (String) request.getAttribute("formSymptomType") : SymptomType.CRAMPS.name());
    String severityVal = isEdit
            ? String.valueOf(editing.getSeverity())
            : (request.getAttribute("formSeverity") != null ? (String) request.getAttribute("formSeverity") : "3");
    String moodVal = isEdit
            ? editing.getMood().name()
            : (request.getAttribute("formMood") != null ? (String) request.getAttribute("formMood") : MoodLevel.NEUTRAL.name());

    @SuppressWarnings("unchecked")
    List<SymptomRecord> symptoms = (List<SymptomRecord>) request.getAttribute("symptoms");
%>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title>Sency — Catat Gejala &amp; Suasana Hati</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
</head>
<body class="bg-background text-on-background font-body-md text-body-md antialiased min-h-screen">
<%@ include file="/WEB-INF/views/partials/sidebar.jsp" %>
<main class="ml-60 min-h-screen p-8">
  <div class="max-w-[1160px] mx-auto space-y-6">
    <%@ include file="/WEB-INF/views/partials/flash.jsp" %>

    <header class="flex flex-col gap-1">
      <h2 class="font-headline-lg text-headline-lg text-on-surface">Catat Gejala &amp; Suasana Hati</h2>
      <p class="font-body-md text-body-md text-on-surface-variant">Pantau gejala fisik harian dan perubahan suasana hati Anda.</p>
    </header>

    <div class="grid grid-cols-12 gap-gutter items-start">
      <!-- Left Card: Formulir Gejala Harian -->
      <section class="col-span-12 lg:col-span-5 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-5">
        <div class="flex items-center justify-between border-b border-outline-variant pb-4">
          <h3 class="font-title-lg text-title-lg text-on-surface">Formulir Gejala Harian</h3>
          <span class="font-label-md text-label-md text-primary bg-primary-fixed px-2.5 py-0.5 rounded-full">
            <%= isEdit ? "Mode Ubah" : "Check-in Harian" %>
          </span>
        </div>

        <form action="<%= ctx %>/symptoms" method="post" class="space-y-5" id="symptom-form">
          <input type="hidden" name="action" value="<%= isEdit ? "update" : "create" %>"/>
          <% if (isEdit) { %>
          <input type="hidden" name="id" value="<%= editing.getId() %>"/>
          <% } %>

          <div class="space-y-1.5">
            <label class="block font-label-lg text-label-lg text-on-surface" for="tanggal-pencatatan">Tanggal Pencatatan</label>
            <input class="w-full bg-surface-container-lowest border border-outline-variant rounded-lg px-3.5 py-2.5 font-body-md text-body-md text-on-surface focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary/20 transition-colors"
                   id="tanggal-pencatatan" name="date" max="<%= ViewHelper.escapeHtml(todayIso) %>" type="date"
                   value="<%= ViewHelper.escapeHtml(dateVal) %>" required/>
            <p class="font-body-sm text-body-sm text-on-surface-variant">Tidak boleh tanggal di masa depan</p>
          </div>

          <div class="space-y-2">
            <label class="block font-label-lg text-label-lg text-on-surface">Jenis Gejala</label>
            <input type="hidden" id="symptom-type-input" name="symptomType" value="<%= ViewHelper.escapeHtml(typeVal) %>"/>
            <div class="grid grid-cols-2 gap-2" id="symptom-chips">
              <% for (SymptomType st : SymptomType.values()) {
                   boolean active = st.name().equals(typeVal);
              %>
              <button type="button" data-symptom="<%= st.name() %>"
                      class="symptom-chip px-3 py-2 rounded-full border text-left font-label-md text-label-md transition-colors duration-150 <%= active ? "border-primary bg-primary-fixed text-primary font-semibold" : "border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary hover:bg-primary-fixed/40" %>">
                <%= ViewHelper.escapeHtml(st.getLabel()) %>
              </button>
              <% } %>
            </div>
            <p class="font-body-sm text-body-sm text-on-surface-variant">Boleh mencatat lebih dari satu gejala berbeda pada tanggal yang sama.</p>
          </div>

          <div class="space-y-2">
            <label class="block font-label-lg text-label-lg text-on-surface">Tingkat Keparahan</label>
            <input type="hidden" id="severity-input" name="severity" value="<%= ViewHelper.escapeHtml(severityVal) %>"/>
            <div class="grid grid-cols-5 gap-2" id="severity-scale">
              <% for (int sev = 1; sev <= 5; sev++) {
                   boolean active = String.valueOf(sev).equals(severityVal);
              %>
              <button type="button" data-severity="<%= sev %>"
                      class="severity-btn py-2 rounded-full border font-label-lg text-label-lg transition-colors <%= active ? "border-primary bg-primary text-on-primary font-semibold" : "border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary" %>">
                <%= sev %>
              </button>
              <% } %>
            </div>
            <div class="flex items-center justify-between font-label-sm text-label-sm text-on-surface-variant">
              <span>1 (Sangat Ringan)</span>
              <span>5 (Sangat Berat)</span>
            </div>
          </div>

          <div class="space-y-2">
            <label class="block font-label-lg text-label-lg text-on-surface">Suasana Hati</label>
            <input type="hidden" id="mood-input" name="mood" value="<%= ViewHelper.escapeHtml(moodVal) %>"/>
            <div class="grid grid-cols-3 gap-2.5" id="mood-selector">
              <% for (MoodLevel ml : MoodLevel.values()) {
                   boolean active = ml.name().equals(moodVal);
                   String icon = ml == MoodLevel.HAPPY ? "sentiment_satisfied"
                               : (ml == MoodLevel.SAD ? "sentiment_dissatisfied" : "sentiment_neutral");
              %>
              <button type="button" data-mood="<%= ml.name() %>"
                      class="mood-btn flex flex-col items-center justify-center gap-1.5 py-3 px-2 rounded-xl border transition-colors <%= active ? "border-primary bg-primary-fixed text-primary font-semibold" : "border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary" %>">
                <span class="material-symbols-outlined text-[24px]"><%= icon %></span>
                <span class="font-label-md text-label-md"><%= ViewHelper.escapeHtml(ml.getLabel()) %></span>
              </button>
              <% } %>
            </div>
          </div>

          <div class="flex items-center gap-3 pt-1">
            <button class="flex-1 bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg py-2.5 px-5 rounded-lg transition-colors duration-200" type="submit">
              <%= isEdit ? "Perbarui Gejala" : "Simpan Gejala" %>
            </button>
            <a href="<%= ctx %>/symptoms" class="px-5 py-2.5 rounded-lg border border-outline-variant bg-surface-container-lowest text-on-surface-variant hover:bg-primary-fixed hover:text-primary font-label-lg text-label-lg transition-colors duration-200">
              <%= isEdit ? "Batal" : "Reset" %>
            </a>
          </div>
        </form>
      </section>

      <!-- Right Card: Daftar Gejala Tercatat -->
      <section class="col-span-12 lg:col-span-7 bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-5">
        <div class="flex items-center justify-between border-b border-outline-variant pb-4">
          <div>
            <h3 class="font-title-lg text-title-lg text-on-surface">Daftar Gejala Tercatat</h3>
            <p class="font-body-sm text-body-sm text-on-surface-variant mt-0.5">
              <%= symptoms != null ? symptoms.size() : 0 %> catatan gejala tersimpan
            </p>
          </div>
          <a href="<%= ctx %>/history?tab=symptoms" class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-surface-container-low border border-outline-variant font-label-md text-label-md text-primary hover:bg-primary-fixed">
            <span class="material-symbols-outlined text-[16px]">filter_list</span>
            <span>Filter Tanggal</span>
          </a>
        </div>

        <div class="overflow-x-auto">
          <table class="w-full text-left border-collapse">
            <thead>
              <tr class="border-b border-outline-variant text-on-surface-variant font-label-md text-label-md">
                <th class="py-3 pr-3 font-medium">Tanggal</th>
                <th class="py-3 px-3 font-medium">Jenis Gejala</th>
                <th class="py-3 px-3 font-medium">Keparahan</th>
                <th class="py-3 px-3 font-medium">Suasana Hati</th>
                <th class="py-3 pl-3 text-right font-medium">Aksi</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-outline-variant font-body-md text-body-md">
              <% if (symptoms == null || symptoms.isEmpty()) { %>
              <tr>
                <td colspan="5" class="py-8 text-center text-on-surface-variant">Belum ada catatan gejala tersimpan.</td>
              </tr>
              <% } else {
                   for (SymptomRecord s : symptoms) {
                     int pct = s.getSeverity() * 20;
                     String moodCls = "bg-secondary-container text-on-secondary-fixed-variant";
                     String moodIcon = "sentiment_neutral";
                     if (s.getMood() == MoodLevel.HAPPY) {
                       moodCls = "bg-tertiary-fixed text-on-tertiary-fixed-variant";
                       moodIcon = "sentiment_satisfied";
                     } else if (s.getMood() == MoodLevel.SAD) {
                       moodCls = "bg-error-container text-on-error-container";
                       moodIcon = "sentiment_dissatisfied";
                     }
              %>
              <tr class="hover:bg-surface-container-low/60 transition-colors">
                <td class="py-3.5 pr-3 whitespace-nowrap text-on-surface font-medium"><%= ViewHelper.formatDate(s.getDate()) %></td>
                <td class="py-3.5 px-3 text-on-surface"><%= ViewHelper.escapeHtml(s.getSymptomType().getLabel()) %></td>
                <td class="py-3.5 px-3">
                  <div class="flex items-center gap-2.5">
                    <div class="w-20 h-2 rounded-full bg-surface-container overflow-hidden">
                      <div class="h-full bg-primary rounded-full" style="width: <%= pct %>%;"></div>
                    </div>
                    <span class="font-label-md text-label-md text-on-surface-variant"><%= s.getSeverity() %>/5</span>
                  </div>
                </td>
                <td class="py-3.5 px-3">
                  <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-full <%= moodCls %> font-label-md text-label-md">
                    <span class="material-symbols-outlined text-[15px]"><%= moodIcon %></span>
                    <span><%= ViewHelper.escapeHtml(s.getMood().getLabel()) %></span>
                  </span>
                </td>
                <td class="py-3.5 pl-3 text-right whitespace-nowrap">
                  <div class="inline-flex items-center gap-1">
                    <a href="<%= ctx %>/symptoms?editId=<%= s.getId() %>" class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-on-surface-variant hover:bg-primary-fixed hover:text-primary font-label-md text-label-md transition-colors" title="Ubah">
                      <span class="material-symbols-outlined text-[16px]">edit</span>
                      <span>Ubah</span>
                    </a>
                    <form action="<%= ctx %>/symptoms" method="post" onsubmit="return confirm('Hapus catatan gejala ini?');" class="inline">
                      <input type="hidden" name="action" value="delete"/>
                      <input type="hidden" name="id" value="<%= s.getId() %>"/>
                      <button class="inline-flex items-center gap-1 px-2 py-1 rounded-lg text-on-surface-variant hover:bg-error-container hover:text-on-error-container font-label-md text-label-md transition-colors" title="Hapus" type="submit">
                        <span class="material-symbols-outlined text-[16px]">delete</span>
                        <span>Hapus</span>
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

<script>
  (function () {
    const symInput = document.getElementById('symptom-type-input');
    const symChips = document.querySelectorAll('.symptom-chip');
    symChips.forEach(chip => {
      chip.addEventListener('click', () => {
        symInput.value = chip.getAttribute('data-symptom');
        symChips.forEach(c => {
          const active = c === chip;
          c.className = 'symptom-chip px-3 py-2 rounded-full border text-left font-label-md text-label-md transition-colors duration-150 ' +
            (active ? 'border-primary bg-primary-fixed text-primary font-semibold'
                    : 'border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary hover:bg-primary-fixed/40');
        });
      });
    });

    const sevInput = document.getElementById('severity-input');
    const sevBtns = document.querySelectorAll('.severity-btn');
    sevBtns.forEach(btn => {
      btn.addEventListener('click', () => {
        sevInput.value = btn.getAttribute('data-severity');
        sevBtns.forEach(b => {
          const active = b === btn;
          b.className = 'severity-btn py-2 rounded-full border font-label-lg text-label-lg transition-colors ' +
            (active ? 'border-primary bg-primary text-on-primary font-semibold'
                    : 'border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary');
        });
      });
    });

    const moodInput = document.getElementById('mood-input');
    const moodBtns = document.querySelectorAll('.mood-btn');
    moodBtns.forEach(btn => {
      btn.addEventListener('click', () => {
        moodInput.value = btn.getAttribute('data-mood');
        moodBtns.forEach(b => {
          const active = b === btn;
          b.className = 'mood-btn flex flex-col items-center justify-center gap-1.5 py-3 px-2 rounded-xl border transition-colors ' +
            (active ? 'border-primary bg-primary-fixed text-primary font-semibold'
                    : 'border-outline-variant bg-surface-container-lowest text-on-surface hover:border-primary');
        });
      });
    });
  })();
</script>
</body>
</html>
