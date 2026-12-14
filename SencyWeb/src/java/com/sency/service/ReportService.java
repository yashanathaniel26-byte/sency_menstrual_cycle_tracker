package com.sency.service;

import com.sency.analytics.Analyzable;
import com.sency.analytics.AnalysisResult;
import com.sency.analytics.PatternDetector;
import com.sency.analytics.WeightedMovingAverage;
import com.sency.model.CycleRecord;
import com.sency.model.FlowLevel;
import com.sency.model.MoodLevel;
import com.sency.model.SymptomRecord;
import com.sency.model.SymptomType;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Collections;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Coordinates analytics (WMA prediction, FIGO pattern detection), statistics, and chart series.
 */
public class ReportService {
    private static final Locale ID_LOCALE = new Locale("id", "ID");
    private static final DateTimeFormatter MONTH_LABEL_FMT = DateTimeFormatter.ofPattern("MMM yyyy", ID_LOCALE);

    public static class PhaseSummary {
        private final String phaseName;
        private final String iconName;
        private final String topSymptoms;
        private final String dominantMood;
        private final boolean positiveMood;

        public PhaseSummary(String phaseName, String iconName, String topSymptoms,
                            String dominantMood, boolean positiveMood) {
            this.phaseName = phaseName;
            this.iconName = iconName;
            this.topSymptoms = topSymptoms;
            this.dominantMood = dominantMood;
            this.positiveMood = positiveMood;
        }

        public String getPhaseName() {
            return phaseName;
        }

        public String getIconName() {
            return iconName;
        }

        public String getTopSymptoms() {
            return topSymptoms;
        }

        public String getDominantMood() {
            return dominantMood;
        }

        public boolean isPositiveMood() {
            return positiveMood;
        }
    }

    private final CycleService cycleService;
    private final SymptomService symptomService;
    private final Analyzable predictor;
    private final Analyzable detector;

    public ReportService(CycleService cycleService, SymptomService symptomService) {
        this(cycleService, symptomService, new WeightedMovingAverage(), new PatternDetector());
    }

    public ReportService(CycleService cycleService, SymptomService symptomService,
                         Analyzable predictor, Analyzable detector) {
        this.cycleService = cycleService;
        this.symptomService = symptomService;
        this.predictor = predictor;
        this.detector = detector;
    }

    public AnalysisResult getPrediction(int userId) {
        List<CycleRecord> cycles = cycleService.getCycles(userId);
        List<Integer> lengths = cycleService.getCycleLengths(userId);
        if (predictor instanceof WeightedMovingAverage && !cycles.isEmpty()) {
            LocalDate lastStart = cycles.get(cycles.size() - 1).getStartDate();
            return ((WeightedMovingAverage) predictor).analyze(lengths, lastStart);
        }
        return predictor.analyze(lengths);
    }

    public AnalysisResult getPatternResult(int userId) {
        List<CycleRecord> cycles = cycleService.getCycles(userId);
        List<Integer> lengths = cycleService.getCycleLengths(userId);
        if (detector instanceof PatternDetector) {
            return ((PatternDetector) detector).analyze(lengths, cycles);
        }
        return detector.analyze(lengths);
    }

    public Map<String, Double> getFigoStatistics(int userId) {
        List<CycleRecord> cycles = cycleService.getCycles(userId);
        List<Integer> lengths = cycleService.getCycleLengths(userId);
        Map<String, Double> stats = new LinkedHashMap<>();

        stats.put("totalCycles", (double) cycles.size());
        stats.put("validIntervals", (double) lengths.size());

        if (!cycles.isEmpty()) {
            double totalBleeding = 0;
            for (CycleRecord c : cycles) {
                totalBleeding += c.getBleedingDays();
            }
            stats.put("avgBleedingDays", totalBleeding / cycles.size());
        } else {
            stats.put("avgBleedingDays", 0.0);
        }

        if (!lengths.isEmpty()) {
            double sum = 0;
            for (int len : lengths) {
                sum += len;
            }
            int min = Collections.min(lengths);
            int max = Collections.max(lengths);
            stats.put("avgCycleLength", sum / lengths.size());
            stats.put("minCycleLength", (double) min);
            stats.put("maxCycleLength", (double) max);
            stats.put("cycleVariation", (double) (max - min));
        } else {
            stats.put("avgCycleLength", 0.0);
            stats.put("minCycleLength", 0.0);
            stats.put("maxCycleLength", 0.0);
            stats.put("cycleVariation", 0.0);
        }
        return stats;
    }

    public List<Integer> getCycleLengthSeries(int userId) {
        return cycleService.getCycleLengths(userId);
    }

    public List<String> getCycleLengthLabels(int userId) {
        List<CycleRecord> cycles = cycleService.getCycles(userId);
        List<String> labels = new ArrayList<>();
        for (int i = 0; i < cycles.size() - 1; i++) {
            int gap = cycles.get(i).getCycleLengthTo(cycles.get(i + 1));
            if (CycleService.isValidGap(gap)) {
                labels.add(cycles.get(i).getStartDate().format(MONTH_LABEL_FMT));
            }
        }
        return labels;
    }

    public Map<SymptomType, Integer> getSymptomFrequency(int userId) {
        List<SymptomRecord> symptoms = symptomService.getAll(userId);
        Map<SymptomType, Integer> counts = new EnumMap<>(SymptomType.class);
        for (SymptomRecord s : symptoms) {
            counts.put(s.getSymptomType(), counts.getOrDefault(s.getSymptomType(), 0) + 1);
        }
        List<Map.Entry<SymptomType, Integer>> entries = new ArrayList<>(counts.entrySet());
        entries.sort((a, b) -> Integer.compare(b.getValue(), a.getValue()));
        Map<SymptomType, Integer> sorted = new LinkedHashMap<>();
        for (Map.Entry<SymptomType, Integer> e : entries) {
            sorted.put(e.getKey(), e.getValue());
        }
        return sorted;
    }

    public Map<FlowLevel, Integer> getFlowDistribution(int userId) {
        List<CycleRecord> cycles = cycleService.getCycles(userId);
        Map<FlowLevel, Integer> dist = new EnumMap<>(FlowLevel.class);
        for (FlowLevel f : FlowLevel.values()) {
            dist.put(f, 0);
        }
        for (CycleRecord c : cycles) {
            dist.put(c.getFlowLevel(), dist.get(c.getFlowLevel()) + 1);
        }
        return dist;
    }

    public Map<MoodLevel, Integer> getMoodDistribution(int userId) {
        List<SymptomRecord> symptoms = symptomService.getAll(userId);
        Map<MoodLevel, Integer> dist = new EnumMap<>(MoodLevel.class);
        for (MoodLevel m : MoodLevel.values()) {
            dist.put(m, 0);
        }
        for (SymptomRecord s : symptoms) {
            dist.put(s.getMood(), dist.get(s.getMood()) + 1);
        }
        return dist;
    }

    /**
     * Groups user symptoms into 4 cycle phases based on cycle history (Feature F8).
     */
    public List<PhaseSummary> getPhaseSummaries(int userId) {
        List<CycleRecord> cycles = cycleService.getCycles(userId);
        List<SymptomRecord> symptoms = symptomService.getAll(userId);

        String[] phaseNames = {
                "Fase Menstruasi", "Fase Folikuler", "Fase Pertengahan Siklus", "Fase Luteal"
        };
        String[] phaseIcons = {
                "water_drop", "wb_sunny", "flare", "nights_stay"
        };

        List<Map<SymptomType, Integer>> phaseSymptoms = new ArrayList<>();
        List<Map<MoodLevel, Integer>> phaseMoods = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            phaseSymptoms.add(new EnumMap<>(SymptomType.class));
            phaseMoods.add(new EnumMap<>(MoodLevel.class));
        }

        if (!cycles.isEmpty() && !symptoms.isEmpty()) {
            for (SymptomRecord s : symptoms) {
                int phaseIdx = resolvePhaseIndex(s.getDate(), cycles);
                if (phaseIdx >= 0) {
                    Map<SymptomType, Integer> sm = phaseSymptoms.get(phaseIdx);
                    sm.put(s.getSymptomType(), sm.getOrDefault(s.getSymptomType(), 0) + 1);
                    Map<MoodLevel, Integer> mm = phaseMoods.get(phaseIdx);
                    mm.put(s.getMood(), mm.getOrDefault(s.getMood(), 0) + 1);
                }
            }
        }

        List<PhaseSummary> summaries = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            String topSym = formatTopSymptoms(phaseSymptoms.get(i));
            MoodLevel domMood = resolveDominantMood(phaseMoods.get(i));
            String moodLabel = domMood != null ? domMood.getLabel() : "Belum ada data";
            boolean positive = domMood == MoodLevel.HAPPY;
            summaries.add(new PhaseSummary(phaseNames[i], phaseIcons[i], topSym, moodLabel, positive));
        }
        return summaries;
    }

    private int resolvePhaseIndex(LocalDate date, List<CycleRecord> cycles) {
        CycleRecord owner = null;
        CycleRecord next = null;
        for (int i = 0; i < cycles.size(); i++) {
            CycleRecord c = cycles.get(i);
            if (!date.isBefore(c.getStartDate())) {
                owner = c;
                next = (i + 1 < cycles.size()) ? cycles.get(i + 1) : null;
            }
        }
        if (owner == null) {
            return -1;
        }
        long dayInCycle = ChronoUnit.DAYS.between(owner.getStartDate(), date) + 1;
        if (dayInCycle <= owner.getBleedingDays()) {
            return 0; // Menstruasi
        }
        int cycleLen = (next != null && CycleService.isValidGap(owner.getCycleLengthTo(next)))
                ? owner.getCycleLengthTo(next)
                : 28;
        if (dayInCycle > cycleLen) {
            return 3; // Luteal / late
        }
        int mid = cycleLen / 2;
        if (dayInCycle < mid - 2) {
            return 1; // Folikuler
        }
        if (dayInCycle <= mid + 2) {
            return 2; // Pertengahan Siklus
        }
        return 3; // Luteal
    }

    private String formatTopSymptoms(Map<SymptomType, Integer> map) {
        if (map.isEmpty()) {
            return "Belum ada catatan";
        }
        List<Map.Entry<SymptomType, Integer>> list = new ArrayList<>(map.entrySet());
        list.sort((a, b) -> Integer.compare(b.getValue(), a.getValue()));
        List<String> top = new ArrayList<>();
        for (int i = 0; i < Math.min(2, list.size()); i++) {
            top.add(list.get(i).getKey().getLabel());
        }
        return String.join(", ", top);
    }

    private MoodLevel resolveDominantMood(Map<MoodLevel, Integer> map) {
        MoodLevel best = null;
        int max = 0;
        for (Map.Entry<MoodLevel, Integer> e : map.entrySet()) {
            if (e.getValue() > max) {
                max = e.getValue();
                best = e.getKey();
            }
        }
        return best;
    }
}
