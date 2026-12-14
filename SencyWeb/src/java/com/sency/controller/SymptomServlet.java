package com.sency.controller;

import com.sency.model.MoodLevel;
import com.sency.model.SymptomRecord;
import com.sency.model.SymptomType;
import com.sency.model.User;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "SymptomServlet", urlPatterns = {"/symptoms"})
public class SymptomServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = ViewHelper.currentUser(req);
        ViewHelper.consumeFlash(req);

        String editIdParam = req.getParameter("editId");
        if (editIdParam != null && !editIdParam.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdParam.trim());
                SymptomRecord editing = AppServices.symptoms().getById(editId, user.getId());
                if (editing != null) {
                    req.setAttribute("editingSymptom", editing);
                }
            } catch (NumberFormatException ignored) {
            }
        }

        populateSymptomPageAttributes(req, user.getId());
        req.getRequestDispatcher("/WEB-INF/views/symptoms.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = ViewHelper.currentUser(req);
        String action = req.getParameter("action");
        String redirectTarget = req.getParameter("redirectTo");

        if ("delete".equals(action)) {
            handleDelete(req, resp, user.getId(), redirectTarget);
            return;
        }

        String dateStr = req.getParameter("date");
        String typeStr = req.getParameter("symptomType");
        String severityStr = req.getParameter("severity");
        String moodStr = req.getParameter("mood");
        String idStr = req.getParameter("id");

        try {
            LocalDate date = parseDate(dateStr);
            SymptomType type = parseSymptomType(typeStr);
            int severity = parseInt(severityStr, "Tingkat keparahan harus bernilai 1–5.");
            MoodLevel mood = parseMood(moodStr);

            SymptomRecord record = new SymptomRecord(user.getId(), date, type, severity, mood);
            if ("update".equals(action)) {
                record.setId(parseInt(idStr, "ID catatan gejala tidak valid."));
                AppServices.symptoms().updateSymptom(record);
                ViewHelper.setFlash(req, "success", "Catatan gejala berhasil diperbarui.");
                resp.sendRedirect(req.getContextPath() + ("history".equals(redirectTarget) ? "/history" : "/symptoms"));
                return;
            }

            AppServices.symptoms().addSymptom(record);
            ViewHelper.setFlash(req, "success", "Catatan gejala " + type.getLabel() + " berhasil disimpan.");
            resp.sendRedirect(req.getContextPath() + "/symptoms");
        } catch (IllegalArgumentException e) {
            req.setAttribute("errorMessage", e.getMessage());
            req.setAttribute("formDate", dateStr);
            req.setAttribute("formSymptomType", typeStr);
            req.setAttribute("formSeverity", severityStr);
            req.setAttribute("formMood", moodStr);
            if ("update".equals(action) && idStr != null && !idStr.isEmpty()) {
                try {
                    SymptomRecord editing = AppServices.symptoms().getById(Integer.parseInt(idStr), user.getId());
                    req.setAttribute("editingSymptom", editing);
                } catch (NumberFormatException ignored) {
                }
            }
            populateSymptomPageAttributes(req, user.getId());
            req.getRequestDispatcher("/WEB-INF/views/symptoms.jsp").forward(req, resp);
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp, int userId, String redirectTarget)
            throws IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            if (AppServices.symptoms().deleteSymptom(id, userId)) {
                ViewHelper.setFlash(req, "success", "Catatan gejala berhasil dihapus.");
            } else {
                ViewHelper.setFlash(req, "error", "Catatan gejala tidak ditemukan.");
            }
        } catch (Exception e) {
            ViewHelper.setFlash(req, "error", "Gagal menghapus catatan gejala.");
        }
        resp.sendRedirect(req.getContextPath() + ("history".equals(redirectTarget) ? "/history" : "/symptoms"));
    }

    private void populateSymptomPageAttributes(HttpServletRequest req, int userId) {
        List<SymptomRecord> symptoms = AppServices.symptoms().getAll(userId);
        req.setAttribute("activeNav", "symptoms");
        req.setAttribute("symptoms", symptoms);
        req.setAttribute("todayIso", LocalDate.now().toString());
        req.setAttribute("symptomTypes", SymptomType.values());
        req.setAttribute("moodLevels", MoodLevel.values());
    }

    private static LocalDate parseDate(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            throw new IllegalArgumentException("Tanggal pencatatan wajib diisi.");
        }
        try {
            return LocalDate.parse(raw.trim());
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("Format tanggal pencatatan tidak valid.");
        }
    }

    private static int parseInt(String raw, String errMsg) {
        if (raw == null || raw.trim().isEmpty()) {
            throw new IllegalArgumentException(errMsg);
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException(errMsg);
        }
    }

    private static SymptomType parseSymptomType(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            throw new IllegalArgumentException("Jenis gejala wajib dipilih.");
        }
        try {
            return SymptomType.valueOf(raw.trim());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Jenis gejala tidak valid.");
        }
    }

    private static MoodLevel parseMood(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            throw new IllegalArgumentException("Suasana hati wajib dipilih.");
        }
        try {
            return MoodLevel.valueOf(raw.trim());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Suasana hati tidak valid.");
        }
    }
}
