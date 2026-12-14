package com.sency.controller;

import com.sency.analytics.AnalysisResult;
import com.sency.model.FlowLevel;
import com.sency.model.MoodLevel;
import com.sency.model.SymptomType;
import com.sency.model.User;
import com.sency.service.ReportService.PhaseSummary;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "AnalysisServlet", urlPatterns = {"/analysis"})
public class AnalysisServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = ViewHelper.currentUser(req);
        int userId = user.getId();

        AnalysisResult prediction = AppServices.reports().getPrediction(userId);
        AnalysisResult pattern = AppServices.reports().getPatternResult(userId);
        Map<String, Double> stats = AppServices.reports().getFigoStatistics(userId);
        List<Integer> cycleSeries = AppServices.reports().getCycleLengthSeries(userId);
        List<String> cycleLabels = AppServices.reports().getCycleLengthLabels(userId);

        Map<SymptomType, Integer> symptomFreq = AppServices.reports().getSymptomFrequency(userId);
        Map<FlowLevel, Integer> flowDist = AppServices.reports().getFlowDistribution(userId);
        Map<MoodLevel, Integer> moodDist = AppServices.reports().getMoodDistribution(userId);
        List<PhaseSummary> phaseSummaries = AppServices.reports().getPhaseSummaries(userId);
        List<String> gapWarnings = AppServices.cycles().getSkippedGapWarnings(userId);

        List<String> symptomLabels = new ArrayList<>();
        List<Integer> symptomCounts = new ArrayList<>();
        int symLimit = 0;
        for (Map.Entry<SymptomType, Integer> e : symptomFreq.entrySet()) {
            if (symLimit++ >= 6) {
                break;
            }
            symptomLabels.add(e.getKey().getLabel());
            symptomCounts.add(e.getValue());
        }

        int totalCycles = stats.get("totalCycles").intValue();
        int lightCount = flowDist.getOrDefault(FlowLevel.LIGHT, 0);
        int mediumCount = flowDist.getOrDefault(FlowLevel.MEDIUM, 0);
        int heavyCount = flowDist.getOrDefault(FlowLevel.HEAVY, 0);

        int happyCount = moodDist.getOrDefault(MoodLevel.HAPPY, 0);
        int neutralCount = moodDist.getOrDefault(MoodLevel.NEUTRAL, 0);
        int sadCount = moodDist.getOrDefault(MoodLevel.SAD, 0);
        int totalMoods = happyCount + neutralCount + sadCount;

        req.setAttribute("activeNav", "analysis");
        req.setAttribute("prediction", prediction);
        req.setAttribute("pattern", pattern);
        req.setAttribute("stats", stats);
        req.setAttribute("totalCycles", totalCycles);
        req.setAttribute("validIntervals", stats.get("validIntervals").intValue());
        req.setAttribute("cycleSeriesJson", ViewHelper.toJsonIntArray(cycleSeries));
        req.setAttribute("cycleLabelsJson", ViewHelper.toJsonStringArray(cycleLabels));
        req.setAttribute("symptomLabelsJson", ViewHelper.toJsonStringArray(symptomLabels));
        req.setAttribute("symptomCountsJson", ViewHelper.toJsonIntArray(symptomCounts));
        req.setAttribute("hasSymptomData", !symptomCounts.isEmpty());
        req.setAttribute("hasCycleChart", cycleSeries.size() >= 2);
        req.setAttribute("hasFlowData", totalCycles > 0);
        req.setAttribute("lightPct", totalCycles > 0 ? Math.round(lightCount * 100.0 / totalCycles) : 0);
        req.setAttribute("mediumPct", totalCycles > 0 ? Math.round(mediumCount * 100.0 / totalCycles) : 0);
        req.setAttribute("heavyPct", totalCycles > 0 ? Math.round(heavyCount * 100.0 / totalCycles) : 0);
        req.setAttribute("flowCountsJson", "[" + lightCount + "," + mediumCount + "," + heavyCount + "]");
        req.setAttribute("happyPct", totalMoods > 0 ? Math.round(happyCount * 100.0 / totalMoods) : 0);
        req.setAttribute("neutralPct", totalMoods > 0 ? Math.round(neutralCount * 100.0 / totalMoods) : 0);
        req.setAttribute("sadPct", totalMoods > 0 ? Math.round(sadCount * 100.0 / totalMoods) : 0);
        req.setAttribute("phaseSummaries", phaseSummaries);
        req.setAttribute("gapWarnings", gapWarnings);

        req.getRequestDispatcher("/WEB-INF/views/analysis.jsp").forward(req, resp);
    }
}
