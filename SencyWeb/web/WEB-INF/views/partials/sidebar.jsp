<%@ page import="com.sency.controller.ViewHelper" %>
<%@ page import="com.sency.model.User" %>
<%
    User navUser = ViewHelper.currentUser(request);
    String navCtx = request.getContextPath();
    String navActive = (String) request.getAttribute("activeNav");
    if (navActive == null) navActive = "";
    String usernameDisplay = (navUser != null) ? navUser.getUsername() : "pengguna";
    String avatarChar = usernameDisplay.isEmpty() ? "S" : usernameDisplay.substring(0, 1).toUpperCase();
%>
<aside class="fixed left-0 top-0 h-screen w-60 bg-surface-container-low border-r border-outline-variant z-30">
  <div class="flex flex-col justify-between h-full px-4 py-6">
    <div class="space-y-8">
      <div class="px-2">
        <a href="<%= navCtx %>/dashboard" class="flex items-center gap-2.5">
          <div class="w-8 h-8 rounded-lg bg-primary flex items-center justify-center text-on-primary">
            <span class="material-symbols-outlined text-[20px]" style="font-variation-settings: 'FILL' 1;">spa</span>
          </div>
          <div>
            <h1 class="text-headline-sm font-headline-sm text-primary leading-none">Sency</h1>
            <p class="text-label-sm font-label-sm text-on-surface-variant mt-0.5">Cycle &amp; Symptom Tracker</p>
          </div>
        </a>
      </div>
      <nav aria-label="Navigasi Utama" class="space-y-1">
        <a href="<%= navCtx %>/dashboard"
           class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-label-lg font-label-lg transition-colors duration-200 <%= "dashboard".equals(navActive) ? "bg-primary-fixed/70 text-primary font-semibold" : "text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
          <span class="material-symbols-outlined text-[20px]" style="<%= "dashboard".equals(navActive) ? "font-variation-settings: 'FILL' 1;" : "" %>">home</span>
          <span>Beranda</span>
        </a>
        <a href="<%= navCtx %>/cycles"
           class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-label-lg font-label-lg transition-colors duration-200 <%= "cycles".equals(navActive) ? "bg-primary-fixed/70 text-primary font-semibold" : "text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
          <span class="material-symbols-outlined text-[20px]" style="<%= "cycles".equals(navActive) ? "font-variation-settings: 'FILL' 1;" : "" %>">calendar_month</span>
          <span>Catat Siklus</span>
        </a>
        <a href="<%= navCtx %>/symptoms"
           class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-label-lg font-label-lg transition-colors duration-200 <%= "symptoms".equals(navActive) ? "bg-primary-fixed/70 text-primary font-semibold" : "text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
          <span class="material-symbols-outlined text-[20px]" style="<%= "symptoms".equals(navActive) ? "font-variation-settings: 'FILL' 1;" : "" %>">medical_services</span>
          <span>Catat Gejala</span>
        </a>
        <a href="<%= navCtx %>/history"
           class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-label-lg font-label-lg transition-colors duration-200 <%= "history".equals(navActive) ? "bg-primary-fixed/70 text-primary font-semibold" : "text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
          <span class="material-symbols-outlined text-[20px]" style="<%= "history".equals(navActive) ? "font-variation-settings: 'FILL' 1;" : "" %>">history</span>
          <span>Riwayat</span>
        </a>
        <a href="<%= navCtx %>/analysis"
           class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-label-lg font-label-lg transition-colors duration-200 <%= "analysis".equals(navActive) ? "bg-primary-fixed/70 text-primary font-semibold" : "text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
          <span class="material-symbols-outlined text-[20px]" style="<%= "analysis".equals(navActive) ? "font-variation-settings: 'FILL' 1;" : "" %>">bar_chart</span>
          <span>Analisis &amp; Statistik</span>
        </a>
        <a href="<%= navCtx %>/education"
           class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-label-lg font-label-lg transition-colors duration-200 <%= "education".equals(navActive) ? "bg-primary-fixed/70 text-primary font-semibold" : "text-on-surface-variant hover:bg-primary-fixed hover:text-primary" %>">
          <span class="material-symbols-outlined text-[20px]" style="<%= "education".equals(navActive) ? "font-variation-settings: 'FILL' 1;" : "" %>">menu_book</span>
          <span>Edukasi</span>
        </a>
      </nav>
    </div>

    <div class="space-y-3 pt-4 border-t border-outline-variant">
      <div class="p-3 rounded-xl bg-surface-container-lowest border border-outline-variant">
        <div class="flex items-center gap-2.5">
          <div class="w-9 h-9 rounded-full bg-primary-fixed flex items-center justify-center text-primary font-title-md text-title-md shrink-0">
            <%= ViewHelper.escapeHtml(avatarChar) %>
          </div>
          <div class="min-w-0">
            <p class="text-label-lg font-label-lg text-on-surface truncate">@<%= ViewHelper.escapeHtml(usernameDisplay) %></p>
            <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-surface-container text-on-surface-variant text-label-sm font-label-sm mt-0.5">
              <span class="w-1.5 h-1.5 rounded-full bg-tertiary"></span>
              Penyimpanan Lokal (MySQL)
            </span>
          </div>
        </div>
      </div>

      <div class="space-y-1">
        <form action="<%= navCtx %>/logout" method="post">
          <button class="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-on-surface-variant hover:bg-primary-fixed hover:text-primary text-label-lg font-label-lg transition-colors duration-200" type="submit">
            <span class="material-symbols-outlined text-[20px]">logout</span>
            <span>Logout</span>
          </button>
        </form>
        <button onclick="document.getElementById('delete-account-modal').classList.remove('hidden')"
                class="w-full flex items-center gap-3 px-3 py-2 rounded-lg text-on-surface-variant/80 hover:bg-error-container/50 hover:text-error text-label-md font-label-md transition-colors duration-200" type="button">
          <span class="material-symbols-outlined text-[18px]">delete_outline</span>
          <span>Hapus Akun</span>
        </button>
      </div>
    </div>
  </div>
</aside>

<div id="delete-account-modal" class="hidden fixed inset-0 bg-on-surface/40 z-50 flex items-center justify-center p-4" role="dialog" aria-modal="true">
  <div class="w-full max-w-md bg-surface-container-lowest border border-outline-variant rounded-xl p-6 space-y-4">
    <div class="flex items-center gap-2.5">
      <div class="w-9 h-9 rounded-full bg-error-container text-on-error-container flex items-center justify-center">
        <span class="material-symbols-outlined text-[20px]">warning</span>
      </div>
      <h3 class="font-title-md text-title-md text-on-surface">Hapus Akun Permanen?</h3>
    </div>
    <p class="font-body-sm text-body-sm text-on-surface-variant">
      Seluruh catatan siklus menstruasi, gejala, dan suasana hati milik akun <strong>@<%= ViewHelper.escapeHtml(usernameDisplay) %></strong> akan dihapus permanen dari database.
    </p>
    <div class="flex items-center justify-end gap-2.5 pt-2">
      <button type="button" onclick="document.getElementById('delete-account-modal').classList.add('hidden')"
              class="py-2 px-4 rounded-lg border border-outline-variant bg-surface-container-lowest text-on-surface-variant font-label-lg text-label-lg hover:bg-surface-container-low">
        Batal
      </button>
      <form action="<%= navCtx %>/account/delete" method="post">
        <button type="submit"
                class="py-2 px-4 rounded-lg bg-error text-on-error font-label-lg text-label-lg hover:opacity-90">
          Ya, Hapus Akun
        </button>
      </form>
    </div>
  </div>
</div>
