<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.sency.controller.ViewHelper" %>
<%
    String ctx = request.getContextPath();
    String authMode = (String) request.getAttribute("authMode");
    boolean isRegister = "register".equals(authMode);
    String usernameVal = (String) request.getAttribute("usernameValue");
    if (usernameVal == null) usernameVal = "";
    String errorMsg = (String) request.getAttribute("errorMessage");
    String successMsg = (String) request.getAttribute("successMessage");
    String flashMsg = (String) request.getAttribute("flashMessage");
    if (successMsg == null && "success".equals(request.getAttribute("flashType"))) {
        successMsg = flashMsg;
    }
%>
<!DOCTYPE html>
<html class="light" lang="id">
<head>
  <title><%= isRegister ? "Daftar Akun" : "Masuk" %> — Sency</title>
  <%@ include file="/WEB-INF/views/partials/head-assets.jspf" %>
</head>
<body class="bg-surface text-on-surface min-h-screen flex items-center justify-center p-4 md:p-8 antialiased">
<main class="w-full max-w-[1040px] bg-surface-container-lowest border border-outline-variant rounded-xl overflow-hidden grid grid-cols-1 md:grid-cols-12">
  <section class="md:col-span-6 bg-primary-fixed/40 border-b md:border-b-0 md:border-r border-outline-variant p-8 lg:p-10 flex flex-col justify-between gap-8">
    <div class="flex items-center gap-3">
      <div class="w-10 h-10 rounded-xl bg-primary flex items-center justify-center text-on-primary">
        <span class="material-symbols-outlined" style="font-variation-settings: 'FILL' 1;">spa</span>
      </div>
      <div>
        <span class="font-headline-sm text-headline-sm text-primary block">Sency</span>
        <span class="font-label-sm text-label-sm text-on-surface-variant block">Cycle &amp; Symptom Tracker</span>
      </div>
    </div>

    <div class="flex flex-col items-center text-center md:items-start md:text-left gap-6 my-auto">
      <div class="w-full flex justify-center">
        <div class="w-60 h-48 rounded-xl bg-surface-container-lowest border border-outline-variant p-5 flex flex-col justify-between">
          <div class="flex items-center justify-between">
            <span class="font-title-md text-title-md text-primary">Kalender Siklus</span>
            <span class="material-symbols-outlined text-primary">calendar_month</span>
          </div>
          <div class="grid grid-cols-7 gap-1.5 text-center font-label-sm text-label-sm">
            <span class="py-1 rounded bg-primary text-on-primary">12</span>
            <span class="py-1 rounded bg-primary text-on-primary">13</span>
            <span class="py-1 rounded bg-primary text-on-primary">14</span>
            <span class="py-1 rounded bg-primary-fixed text-primary">15</span>
            <span class="py-1 rounded bg-primary-fixed text-primary">16</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">17</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">18</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">19</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">20</span>
            <span class="py-1 rounded bg-tertiary-fixed/50 text-on-tertiary-fixed-variant">21</span>
            <span class="py-1 rounded bg-tertiary-fixed/50 text-on-tertiary-fixed-variant">22</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">23</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">24</span>
            <span class="py-1 rounded bg-surface-container-low text-on-surface-variant">25</span>
          </div>
          <p class="font-label-sm text-label-sm text-on-surface-variant">Estimasi WMA &amp; Acuan FIGO</p>
        </div>
      </div>
      <h1 class="font-headline-md text-headline-md text-on-surface">
        Pantau Siklus &amp; Kondisi Tubuhmu Secara Mandiri
      </h1>
    </div>

    <div class="bg-surface-container-lowest/90 border border-outline-variant rounded-xl p-4 flex items-start gap-3">
      <span class="material-symbols-outlined text-primary shrink-0 mt-0.5">lock</span>
      <p class="font-body-sm text-body-sm text-on-surface-variant">
        Seluruh catatan disimpan di database lokal akun Anda dan terpisah antar pengguna. Tidak ada data dikirim ke luar perangkat.
      </p>
    </div>
  </section>

  <section class="md:col-span-6 bg-surface-container-lowest p-8 lg:p-12 flex flex-col justify-center">
    <div class="w-full max-w-[400px] mx-auto flex flex-col gap-6">
      <div aria-label="Autentikasi" class="bg-surface-container-low border border-outline-variant p-1 rounded-xl grid grid-cols-2 gap-1" role="tablist">
        <a href="<%= ctx %>/login" role="tab" aria-selected="<%= !isRegister %>"
           class="text-center py-2.5 px-4 rounded-lg font-label-lg text-label-lg transition-colors <%= !isRegister ? "bg-surface-container-lowest text-primary border border-outline-variant/60 font-semibold" : "text-on-surface-variant hover:text-primary" %>">
          Masuk
        </a>
        <a href="<%= ctx %>/register" role="tab" aria-selected="<%= isRegister %>"
           class="text-center py-2.5 px-4 rounded-lg font-label-lg text-label-lg transition-colors <%= isRegister ? "bg-surface-container-lowest text-primary border border-outline-variant/60 font-semibold" : "text-on-surface-variant hover:text-primary" %>">
          Daftar Akun
        </a>
      </div>

      <% if (successMsg != null && !successMsg.isEmpty()) { %>
      <div class="bg-tertiary-fixed/50 text-on-tertiary-fixed-variant border border-tertiary/20 rounded-xl px-4 py-3 flex items-center gap-2.5" role="status">
        <span class="material-symbols-outlined text-[20px] shrink-0">check_circle</span>
        <span class="font-label-md text-label-md"><%= ViewHelper.escapeHtml(successMsg) %></span>
      </div>
      <% } %>

      <form action="<%= ctx %><%= isRegister ? "/register" : "/login" %>" method="post" class="flex flex-col gap-5" novalidate>
        <div class="flex flex-col gap-1.5">
          <label class="font-label-lg text-label-lg text-on-surface" for="username">Username</label>
          <input autocomplete="username"
                 class="w-full bg-surface-container-lowest border border-outline-variant rounded-xl px-4 py-3 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant/70 focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary/15 transition-colors"
                 id="username" name="username" placeholder="Masukkan username Anda" type="text"
                 value="<%= ViewHelper.escapeHtml(usernameVal) %>" required/>
          <span class="font-body-sm text-body-sm text-on-surface-variant">Minimal 4 karakter dan harus unik</span>
        </div>

        <div class="flex flex-col gap-1.5">
          <label class="font-label-lg text-label-lg text-on-surface" for="password">Password</label>
          <div class="relative">
            <input autocomplete="<%= isRegister ? "new-password" : "current-password" %>"
                   class="w-full bg-surface-container-lowest border border-outline-variant rounded-xl pl-4 pr-11 py-3 font-body-md text-body-md text-on-surface placeholder:text-on-surface-variant/70 focus:outline-none focus:border-primary focus:ring-2 focus:ring-primary/15 transition-colors"
                   id="password" name="password" placeholder="Masukkan password Anda" type="password" required/>
            <button aria-label="Tampilkan atau sembunyikan password"
                    class="absolute right-3 top-1/2 -translate-y-1/2 text-on-surface-variant hover:text-primary p-1 rounded-lg transition-colors flex items-center justify-center"
                    id="toggle-password" type="button">
              <span class="material-symbols-outlined text-[20px]" id="toggle-password-icon">visibility</span>
            </button>
          </div>
          <span class="font-body-sm text-body-sm text-on-surface-variant">Minimal 8 karakter</span>
        </div>

        <% if (errorMsg != null && !errorMsg.isEmpty()) { %>
        <div class="bg-error-container text-on-error-container border border-error/20 rounded-xl px-4 py-3 flex items-center gap-2.5" role="alert">
          <span class="material-symbols-outlined text-[20px] shrink-0">error</span>
          <span class="font-label-md text-label-md"><%= ViewHelper.escapeHtml(errorMsg) %></span>
        </div>
        <% } %>

        <button class="w-full bg-primary hover:bg-primary-container text-on-primary font-label-lg text-label-lg py-3 px-5 rounded-xl transition-colors" type="submit">
          <%= isRegister ? "Daftar Akun" : "Masuk" %>
        </button>
      </form>

      <p class="text-center font-body-md text-body-md text-on-surface-variant">
        <% if (isRegister) { %>
          Sudah punya akun?
          <a class="text-primary hover:text-primary-container font-label-lg text-label-lg transition-colors" href="<%= ctx %>/login">Masuk sekarang</a>
        <% } else { %>
          Belum punya akun?
          <a class="text-primary hover:text-primary-container font-label-lg text-label-lg transition-colors" href="<%= ctx %>/register">Daftar sekarang</a>
        <% } %>
      </p>
    </div>
  </section>
</main>
<script>
  const toggleBtn = document.getElementById('toggle-password');
  const passwordInput = document.getElementById('password');
  const toggleIcon = document.getElementById('toggle-password-icon');
  if (toggleBtn && passwordInput && toggleIcon) {
    toggleBtn.addEventListener('click', () => {
      const isPassword = passwordInput.type === 'password';
      passwordInput.type = isPassword ? 'text' : 'password';
      toggleIcon.textContent = isPassword ? 'visibility_off' : 'visibility';
    });
  }
</script>
</body>
</html>
