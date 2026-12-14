package com.sency.controller;

import com.sency.model.SymptomRecord;
import com.sency.model.User;
import com.sency.service.CycleService.CycleViewItem;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "HistoryServlet", urlPatterns = {"/history"})
public class HistoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = ViewHelper.currentUser(req);
        ViewHelper.consumeFlash(req);

        String fromParam = req.getParameter("from");
        String toParam = req.getParameter("to");
        String activeTab = req.getParameter("tab");
        if (activeTab == null || (!"cycles".equals(activeTab) && !"symptoms".equals(activeTab))) {
            activeTab = "all";
        }

        LocalDate from = parseOptionalDate(fromParam);
        LocalDate to = parseOptionalDate(toParam);
        if (from != null && to != null && from.isAfter(to)) {
            req.setAttribute("errorMessage", "Tanggal 'Dari' tidak boleh lebih akhir dari tanggal 'Sampai'.");
            from = null;
            to = null;
        }

        List<CycleViewItem> cycleItems = AppServices.cycles().getCycleViewItemsDesc(user.getId(), from, to);
        List<SymptomRecord> symptoms = AppServices.symptoms().getByDateRange(user.getId(), from, to);

        req.setAttribute("activeNav", "history");
        req.setAttribute("activeTab", activeTab);
        req.setAttribute("fromValue", from != null ? from.toString() : "");
        req.setAttribute("toValue", to != null ? to.toString() : "");
        req.setAttribute("cycleItems", cycleItems);
        req.setAttribute("symptoms", symptoms);

        req.getRequestDispatcher("/WEB-INF/views/history.jsp").forward(req, resp);
    }

    private LocalDate parseOptionalDate(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return null;
        }
        try {
            return LocalDate.parse(raw.trim());
        } catch (DateTimeParseException e) {
            return null;
        }
    }
}
