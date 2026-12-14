package com.sency.analytics;

import com.sency.model.CycleRecord;
import com.sency.model.FlowLevel;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.Collections;
import org.junit.Test;
import static org.junit.Assert.*;

public class PatternDetectorTest {

    @Test
    public void normalCyclesAreNotFlagged() {
        PatternDetector detector = new PatternDetector();
        AnalysisResult res = detector.analyze(Arrays.asList(28, 29, 30));
        assertTrue(res.isAvailable());
        assertFalse(res.isFlagged());
    }

    @Test
    public void outOfRangeCycleIsFlagged() {
        PatternDetector detector = new PatternDetector();
        AnalysisResult res = detector.analyze(Arrays.asList(28, 29, 45));
        assertTrue(res.isAvailable());
        assertTrue(res.isFlagged());
    }

    @Test
    public void wideSpreadOrExtendedBleedingIsFlagged() {
        PatternDetector detector = new PatternDetector();
        AnalysisResult spreadRes = detector.analyze(Arrays.asList(24, 34, 28)); // spread 10 > 9
        assertTrue(spreadRes.isFlagged());

        CycleRecord longBleed = new CycleRecord(1, LocalDate.of(2026, 10, 1), 9, FlowLevel.HEAVY);
        AnalysisResult bleedRes = detector.analyze(
                Arrays.asList(28, 29, 28),
                Collections.singletonList(longBleed)
        );
        assertTrue(bleedRes.isFlagged());
    }
}
