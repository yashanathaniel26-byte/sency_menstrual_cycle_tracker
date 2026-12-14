<%@ page import="com.sency.controller.ViewHelper" %>
<%
    String fMsg = (String) request.getAttribute("flashMessage");
    String fType = (String) request.getAttribute("flashType");
    String fErrMsg = (String) request.getAttribute("errorMessage");
    if (fMsg != null && !fMsg.isEmpty()) {
        boolean fIsErr = "error".equals(fType);
%>
<div class="rounded-xl px-4 py-3 flex items-center gap-2.5 border <%= fIsErr ? "bg-error-container text-on-error-container border-error/20" : "bg-tertiary-fixed/50 text-on-tertiary-fixed-variant border-tertiary/20" %>" role="alert">
  <span class="material-symbols-outlined text-[20px] shrink-0"><%= fIsErr ? "error" : "check_circle" %></span>
  <span class="font-label-lg text-label-lg"><%= ViewHelper.escapeHtml(fMsg) %></span>
</div>
<%
    }
    if (fErrMsg != null && !fErrMsg.isEmpty()) {
%>
<div class="rounded-xl px-4 py-3 flex items-center gap-2.5 border bg-error-container text-on-error-container border-error/20" role="alert">
  <span class="material-symbols-outlined text-[20px] shrink-0">error</span>
  <span class="font-label-lg text-label-lg"><%= ViewHelper.escapeHtml(fErrMsg) %></span>
</div>
<%
    }
%>
