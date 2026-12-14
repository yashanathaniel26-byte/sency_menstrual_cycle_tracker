package com.sency.model;

import java.time.LocalDate;
import org.junit.Test;
import static org.junit.Assert.*;

public class ModelValidationTest {

    @Test
    public void cycleValidationAcceptsValidBoundariesAndRejectsInvalid() {
        CycleRecord validMin = new CycleRecord(1, LocalDate.now().minusDays(5), 1, FlowLevel.LIGHT);
        CycleRecord validMax = new CycleRecord(1, LocalDate.now(), 14, FlowLevel.HEAVY);
        assertTrue(validMin.validate());
        assertTrue(validMax.validate());
        assertEquals(LocalDate.now().minusDays(5), validMin.getEndDate());
        assertTrue(validMax.isExtendedBleeding());
        assertFalse(validMin.isExtendedBleeding());

        CycleRecord zeroDays = new CycleRecord(1, LocalDate.now().minusDays(2), 0, FlowLevel.MEDIUM);
        CycleRecord fifteenDays = new CycleRecord(1, LocalDate.now().minusDays(2), 15, FlowLevel.MEDIUM);
        CycleRecord futureDate = new CycleRecord(1, LocalDate.now().plusDays(1), 5, FlowLevel.MEDIUM);
        assertFalse(zeroDays.validate());
        assertFalse(fifteenDays.validate());
        assertFalse(futureDate.validate());
    }

    @Test
    public void cycleOverlapDetectionWorksProperly() {
        CycleRecord c1 = new CycleRecord(1, LocalDate.of(2026, 10, 1), 5, FlowLevel.MEDIUM); // Oct 1..5
        CycleRecord overlapping = new CycleRecord(1, LocalDate.of(2026, 10, 5), 4, FlowLevel.LIGHT); // Oct 5..8
        CycleRecord nonOverlapping = new CycleRecord(1, LocalDate.of(2026, 10, 6), 4, FlowLevel.LIGHT); // Oct 6..9

        assertTrue(c1.overlapsWith(overlapping));
        assertFalse(c1.overlapsWith(nonOverlapping));
    }

    @Test
    public void symptomValidationChecksSeverityAndFutureDate() {
        SymptomRecord valid = new SymptomRecord(1, LocalDate.now(), SymptomType.CRAMPS, 5, MoodLevel.NEUTRAL);
        assertTrue(valid.validate());

        SymptomRecord lowSev = new SymptomRecord(1, LocalDate.now(), SymptomType.CRAMPS, 0, MoodLevel.HAPPY);
        SymptomRecord highSev = new SymptomRecord(1, LocalDate.now(), SymptomType.CRAMPS, 6, MoodLevel.SAD);
        SymptomRecord future = new SymptomRecord(1, LocalDate.now().plusDays(1), SymptomType.FATIGUE, 3, MoodLevel.NEUTRAL);
        assertFalse(lowSev.validate());
        assertFalse(highSev.validate());
        assertFalse(future.validate());
    }
}
