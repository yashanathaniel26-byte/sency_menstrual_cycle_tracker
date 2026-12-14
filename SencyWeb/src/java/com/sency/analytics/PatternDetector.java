package com.sency.analytics;

import com.sency.model.CycleRecord;
import java.util.Collections;
import java.util.List;

/**
 * Evaluates cycle regularity and bleeding duration against FIGO reference parameters.
 */
public class PatternDetector implements Analyzable {
    private int minCycle = 24;
    private int maxCycle = 38;
    private int maxSpread = 9;
    private int maxBleedingDays = 8;

    public PatternDetector() {
    }

    public PatternDetector(int minCycle, int maxCycle, int maxSpread, int maxBleedingDays) {
        this.minCycle = minCycle;
        this.maxCycle = maxCycle;
        this.maxSpread = maxSpread;
        this.maxBleedingDays = maxBleedingDays;
    }

    @Override
    public String getName() {
        return "Deteksi Pola FIGO";
    }

    @Override
    public AnalysisResult analyze(List<Integer> lengths) {
        return analyze(lengths, Collections.emptyList());
    }

    /**
     * Overloaded analyze method including cycle records to verify bleeding duration <= 8 days.
     */
    public AnalysisResult analyze(List<Integer> lengths, List<CycleRecord> cycles) {
        AnalysisResult result = new AnalysisResult();
        if (lengths == null || lengths.size() < 3) {
            result.setAvailable(false);
            result.setFlagged(false);
            result.addMessage("Evaluasi penanda pola berdasarkan parameter FIGO akan muncul otomatis setelah minimal 3 panjang siklus valid tersedia.");
            return result;
        }

        result.setAvailable(true);
        result.setCyclesUsed(lengths.size());

        boolean outOfRange = isOutOfRange(lengths);
        boolean wideSpread = isSpreadTooWide(lengths);
        int extendedCount = countExtendedBleeding(cycles);

        if (outOfRange) {
            int min = Collections.min(lengths);
            int max = Collections.max(lengths);
            result.addMessage(String.format(
                    "Terdapat panjang siklus di luar rentang acuan FIGO %d–%d hari (tercatat min %d hari, maks %d hari).",
                    minCycle, maxCycle, min, max));
        }

        if (wideSpread) {
            int spread = Collections.max(lengths) - Collections.min(lengths);
            result.addMessage(String.format(
                    "Variasi (spread) panjang siklus tercatat %d hari (acuan FIGO ≤ %d hari).",
                    spread, maxSpread));
        }

        if (extendedCount > 0) {
            result.addMessage(String.format(
                    "%d catatan siklus memiliki durasi menstruasi lebih dari %d hari (acuan FIGO ≤ %d hari).",
                    extendedCount, maxBleedingDays, maxBleedingDays));
        }

        boolean flagged = outOfRange || wideSpread || extendedCount > 0;
        result.setFlagged(flagged);
        if (!flagged) {
            result.addMessage("Panjang, variasi, dan durasi siklus berada dalam rentang acuan normal FIGO.");
        }
        return result;
    }

    public boolean isOutOfRange(List<Integer> lengths) {
        if (lengths == null || lengths.isEmpty()) {
            return false;
        }
        for (int len : lengths) {
            if (len < minCycle || len > maxCycle) {
                return true;
            }
        }
        return false;
    }

    public boolean isSpreadTooWide(List<Integer> lengths) {
        if (lengths == null || lengths.size() < 2) {
            return false;
        }
        int min = Collections.min(lengths);
        int max = Collections.max(lengths);
        return (max - min) > maxSpread;
    }

    private int countExtendedBleeding(List<CycleRecord> cycles) {
        if (cycles == null || cycles.isEmpty()) {
            return 0;
        }
        int count = 0;
        for (CycleRecord c : cycles) {
            if (c.getBleedingDays() > maxBleedingDays) {
                count++;
            }
        }
        return count;
    }
}
