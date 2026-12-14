package com.sency.analytics;

import java.time.LocalDate;
import java.util.List;

/**
 * Predicts next cycle length and date window using Linear Weighted Moving Average (WMA).
 */
public class WeightedMovingAverage implements Analyzable {
    private int maxWindow = 10;
    private int minHistory = 3;
    private double bandFactor = 1.5;

    public WeightedMovingAverage() {
    }

    public WeightedMovingAverage(int maxWindow, int minHistory, double bandFactor) {
        this.maxWindow = maxWindow;
        this.minHistory = minHistory;
        this.bandFactor = bandFactor;
    }

    @Override
    public String getName() {
        return "Weighted Moving Average (WMA)";
    }

    public int getMaxWindow() {
        return maxWindow;
    }

    public int getMinHistory() {
        return minHistory;
    }

    @Override
    public AnalysisResult analyze(List<Integer> lengths) {
        AnalysisResult result = new AnalysisResult();
        if (lengths == null || lengths.size() < minHistory) {
            result.setAvailable(false);
            result.addMessage("Data belum cukup untuk estimasi WMA (dibutuhkan minimal 4 catatan siklus dengan 3 jarak valid 15–90 hari).");
            return result;
        }

        List<Integer> windowList = sliceWindow(lengths, maxWindow);
        double estimate = calculate(windowList, maxWindow);
        result.setAvailable(true);
        result.setEstimatedLength(estimate);
        result.setCyclesUsed(windowList.size());
        result.addMessage("Dihitung dari " + windowList.size() + " panjang siklus valid (jendela maks. " + maxWindow + " siklus).");
        return result;
    }

    /**
     * Overloaded analyze method that also computes predicted dates from the latest start date.
     */
    public AnalysisResult analyze(List<Integer> lengths, LocalDate lastStartDate) {
        AnalysisResult result = analyze(lengths);
        if (result.isAvailable() && lastStartDate != null) {
            int roundedDays = result.getRoundedEstimatedLength();
            LocalDate nextDate = lastStartDate.plusDays(roundedDays);
            int margin = computeRange(lengths, result.getEstimatedLength());
            result.setEstimatedNextDate(nextDate);
            result.setRangeStart(nextDate.minusDays(margin));
            result.setRangeEnd(nextDate.plusDays(margin));
        }
        return result;
    }

    public double calculate(List<Integer> lengths) {
        return calculate(lengths, maxWindow);
    }

    /**
     * Overloaded calculation allowing explicit window size.
     */
    public double calculate(List<Integer> lengths, int window) {
        if (lengths == null || lengths.isEmpty()) {
            return 0.0;
        }
        List<Integer> windowList = sliceWindow(lengths, window);
        double weightedSum = 0.0;
        double weightTotal = 0.0;
        for (int i = 0; i < windowList.size(); i++) {
            int weight = i + 1;
            weightedSum += weight * windowList.get(i);
            weightTotal += weight;
        }
        return weightTotal == 0 ? 0.0 : weightedSum / weightTotal;
    }

    public int computeRange(List<Integer> lengths, double estimate) {
        List<Integer> windowList = sliceWindow(lengths, maxWindow);
        if (windowList.size() < 2) {
            return 1;
        }
        double mean = 0.0;
        for (int len : windowList) {
            mean += len;
        }
        mean /= windowList.size();

        double variance = 0.0;
        for (int len : windowList) {
            double diff = len - mean;
            variance += diff * diff;
        }
        double stdDev = Math.sqrt(variance / windowList.size());
        return Math.max(1, (int) Math.round(bandFactor * stdDev));
    }

    private List<Integer> sliceWindow(List<Integer> lengths, int window) {
        int size = lengths.size();
        int from = Math.max(0, size - Math.max(1, window));
        return lengths.subList(from, size);
    }
}
