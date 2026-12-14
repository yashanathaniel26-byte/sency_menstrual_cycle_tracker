package com.sency.analytics;

import java.time.LocalDate;
import java.util.Arrays;
import java.util.Collections;
import org.junit.Test;
import static org.junit.Assert.*;

public class WeightedMovingAverageTest {

    @Test
    public void returnsUnavailableWhenHistoryInsufficient() {
        WeightedMovingAverage wma = new WeightedMovingAverage();
        AnalysisResult res = wma.analyze(Arrays.asList(28, 29));
        assertFalse(res.isAvailable());
        assertTrue(res.getSummary().contains("Data belum cukup"));
    }

    @Test
    public void calculatesWeightedAverageAndNextDateAccurately() {
        WeightedMovingAverage wma = new WeightedMovingAverage();
        // (1*28 + 2*29 + 3*28 + 4*30) / (1+2+3+4) = 290 / 10 = 29.0
        AnalysisResult res = wma.analyze(Arrays.asList(28, 29, 28, 30), LocalDate.of(2026, 11, 1));
        assertTrue(res.isAvailable());
        assertEquals(29.0, res.getEstimatedLength(), 0.0001);
        assertEquals(29, res.getRoundedEstimatedLength());
        assertEquals(LocalDate.of(2026, 11, 30), res.getEstimatedNextDate());
        assertNotNull(res.getRangeStart());
        assertNotNull(res.getRangeEnd());
        assertFalse(res.getRangeStart().isAfter(res.getEstimatedNextDate()));
        assertFalse(res.getRangeEnd().isBefore(res.getEstimatedNextDate()));
    }

    @Test
    public void respectsOverloadedWindowSize() {
        WeightedMovingAverage wma = new WeightedMovingAverage();
        double val = wma.calculate(Arrays.asList(24, 28, 30, 32), 2);
        // Last 2 values: 30, 32 -> (1*30 + 2*32) / 3 = 94 / 3 = 31.3333
        assertEquals(94.0 / 3.0, val, 0.0001);
        assertEquals(0.0, wma.calculate(Collections.emptyList()), 0.0001);
    }
}
