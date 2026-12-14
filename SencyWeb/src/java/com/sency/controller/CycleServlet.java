package com.sency.controller;

import com.sency.model.CycleRecord;
import com.sency.model.FlowLevel;
import com.sency.model.User;
import com.sency.service.CycleService;
import com.sency.service.CycleService.CycleViewItem;
import com.sency.service.CycleService.DuplicateCycleException;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "CycleServlet", urlPatterns = {"/cycles"})
public class CycleServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = ViewHelper.currentUser(req);
        ViewHelper.consumeFlash(req);

        String editIdParam = req.getParameter("editId");
        if (editIdParam != null && !editIdParam.trim().isEmpty()) {
            try {
                int editId = Integer.parseInt(editIdParam.trim());
                CycleRecord editing = AppServices.cycles().getCycleById(editId, user.getId());
                if (editing != null) {
                    req.setAttribute("editingCycle", editing);
                }
            } catch (NumberFormatException ignored) {
            }
        }

        populateCyclePageAttributes(req, user.getId());
        req.getRequestDispatcher("/WEB-INF/views/cycles.jsp").forward(req, resp);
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

        String startDateStr = req.getParameter("startDate");
        String bleedingDaysStr = req.getParameter("bleedingDays");
        String flowLevelStr = req.getParameter("flowLevel");
        String idStr = req.getParameter("id");

        try {
            LocalDate startDate = parseDate(startDateStr, "Tanggal mulai tidak valid.");
            int bleedingDays = parseInt(bleedingDaysStr, "Durasi menstruasi harus berupa angka.");
            FlowLevel flowLevel = parseFlow(flowLevelStr);

            CycleRecord record = new CycleRecord(user.getId(), startDate, bleedingDays, flowLevel);

            if ("overwrite".equals(action)) {
                AppServices.cycles().overwriteCycleByDate(record);
                ViewHelper.setFlash(req, "success", "Catatan siklus pada tanggal " + ViewHelper.formatDate(startDate) + " berhasil diperbarui.");
                resp.sendRedirect(req.getContextPath() + "/cycles");
                return;
            }

            if ("update".equals(action)) {
                record.setId(parseInt(idStr, "ID catatan siklus tidak valid."));
                AppServices.cycles().updateCycle(record);
                ViewHelper.setFlash(req, "success", "Catatan siklus berhasil diperbarui.");
                resp.sendRedirect(req.getContextPath() + ("history".equals(redirectTarget) ? "/history" : "/cycles"));
                return;
            }

            AppServices.cycles().addCycle(record);
            String note = record.isExtendedBleeding()
                    ? " Catatan: durasi > 8 hari melewati batas umum acuan FIGO."
                    : "";
            ViewHelper.setFlash(req, "success", "Catatan siklus berhasil disimpan." + note);
            resp.sendRedirect(req.getContextPath() + "/cycles");
        } catch (DuplicateCycleException dup) {
            req.setAttribute("duplicateConflict", Boolean.TRUE);
            req.setAttribute("conflictStartDate", startDateStr);
            req.setAttribute("conflictDateFormatted", ViewHelper.formatDate(dup.getExistingCycle().getStartDate()));
            req.setAttribute("conflictBleedingDays", bleedingDaysStr);
            req.setAttribute("conflictFlowLevel", flowLevelStr);
            req.setAttribute("formStartDate", startDateStr);
            req.setAttribute("formBleedingDays", bleedingDaysStr);
            req.setAttribute("formFlowLevel", flowLevelStr);
            populateCyclePageAttributes(req, user.getId());
            req.getRequestDispatcher("/WEB-INF/views/cycles.jsp").forward(req, resp);
        } catch (IllegalArgumentException e) {
            req.setAttribute("errorMessage", e.getMessage());
            req.setAttribute("formStartDate", startDateStr);
            req.setAttribute("formBleedingDays", bleedingDaysStr);
            req.setAttribute("formFlowLevel", flowLevelStr);
            if ("update".equals(action) && idStr != null && !idStr.isEmpty()) {
                try {
                    CycleRecord editing = AppServices.cycles().getCycleById(Integer.parseInt(idStr), user.getId());
                    req.setAttribute("editingCycle", editing);
                } catch (NumberFormatException ignored) {
                }
            }
            populateCyclePageAttributes(req, user.getId());
            req.getRequestDispatcher("/WEB-INF/views/cycles.jsp").forward(req, resp);
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp, int userId, String redirectTarget)
            throws IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            if (AppServices.cycles().deleteCycle(id, userId)) {
                ViewHelper.setFlash(req, "success", "Catatan siklus berhasil dihapus.");
            } else {
                ViewHelper.setFlash(req, "error", "Catatan siklus tidak ditemukan.");
            }
        } catch (Exception e) {
            ViewHelper.setFlash(req, "error", "Gagal menghapus catatan siklus.");
        }
        resp.sendRedirect(req.getContextPath() + ("history".equals(redirectTarget) ? "/history" : "/cycles"));
    }

    private void populateCyclePageAttributes(HttpServletRequest req, int userId) {
        List<CycleViewItem> items = AppServices.cycles().getCycleViewItemsDesc(userId, null, null);
        List<String> gapWarnings = AppServices.cycles().getSkippedGapWarnings(userId);
        req.setAttribute("activeNav", "cycles");
        req.setAttribute("cycleItems", items);
        req.setAttribute("gapWarnings", gapWarnings);
        req.setAttribute("todayIso", LocalDate.now().toString());
        req.setAttribute("flowLevels", FlowLevel.values());
    }

    private static LocalDate parseDate(String raw, String errMsg) {
        if (raw == null || raw.trim().isEmpty()) {
            throw new IllegalArgumentException(errMsg);
        }
        try {
            return LocalDate.parse(raw.trim());
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException(errMsg);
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

    private static FlowLevel parseFlow(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            throw new IllegalArgumentException("Tingkat aliran wajib dipilih.");
        }
        try {
            return FlowLevel.valueOf(raw.trim());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException("Tingkat aliran tidak valid.");
        }
    }
}
