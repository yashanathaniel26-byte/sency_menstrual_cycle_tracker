package com.sency.controller;

import com.sency.analytics.AnalysisResult;
import com.sency.model.CycleRecord;
import com.sency.model.SymptomRecord;
import com.sency.model.User;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "DashboardServlet", urlPatterns = {"/dashboard"})
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = ViewHelper.currentUser(req);
        ViewHelper.consumeFlash(req);

        List<CycleRecord> cycles = AppServices.cycles().getCycles(user.getId());
        CycleRecord latestCycle = cycles.isEmpty() ? null : cycles.get(cycles.size() - 1);
        AnalysisResult prediction = AppServices.reports().getPrediction(user.getId());
        AnalysisResult pattern = AppServices.reports().getPatternResult(user.getId());

        List<SymptomRecord> allSymptoms = AppServices.symptoms().getAll(user.getId());
        List<SymptomRecord> recentSymptoms = allSymptoms.size() > 5
                ? allSymptoms.subList(0, 5)
                : allSymptoms;

        req.setAttribute("activeNav", "dashboard");
        req.setAttribute("todayFullLabel", ViewHelper.formatFullDate(LocalDate.now()));
        req.setAttribute("latestCycle", latestCycle);
        req.setAttribute("totalCycles", cycles.size());
        req.setAttribute("prediction", prediction);
        req.setAttribute("pattern", pattern);
        req.setAttribute("recentSymptoms", recentSymptoms);

        req.getRequestDispatcher("/WEB-INF/views/dashboard.jsp").forward(req, resp);
    }
}
