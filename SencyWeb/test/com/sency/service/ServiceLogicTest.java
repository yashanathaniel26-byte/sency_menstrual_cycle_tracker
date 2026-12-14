package com.sency.service;

import com.sency.analytics.AnalysisResult;
import com.sency.model.CycleRecord;
import com.sency.model.FlowLevel;
import com.sency.model.MoodLevel;
import com.sency.model.SymptomRecord;
import com.sency.model.SymptomType;
import com.sency.model.User;
import com.sency.repository.DataRepository;
import com.sency.service.CycleService.DuplicateCycleException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import org.junit.Before;
import org.junit.Test;
import static org.junit.Assert.*;

public class ServiceLogicTest {

    private static class InMemoryRepo implements DataRepository {
        private final List<User> users = new ArrayList<>();
        private final List<CycleRecord> cycles = new ArrayList<>();
        private final List<SymptomRecord> symptoms = new ArrayList<>();
        private int seq = 1;

        @Override
        public boolean saveUser(User user) {
            user.setId(seq++);
            users.add(user);
            return true;
        }

        @Override
        public User findUserByUsername(String username) {
            for (User u : users) {
                if (u.getUsername().equals(username)) return u;
            }
            return null;
        }

        @Override
        public boolean deleteUser(int userId) {
            deleteAllByUser(userId);
            return users.removeIf(u -> u.getId() == userId);
        }

        @Override
        public boolean saveCycle(CycleRecord cycle) {
            cycle.setId(seq++);
            cycles.add(cycle);
            return true;
        }

        @Override
        public boolean updateCycle(CycleRecord cycle) {
            for (int i = 0; i < cycles.size(); i++) {
                if (cycles.get(i).getId() == cycle.getId() && cycles.get(i).getUserId() == cycle.getUserId()) {
                    cycles.set(i, cycle);
                    return true;
                }
            }
            return false;
        }

        @Override
        public List<CycleRecord> loadCycles(int userId) {
            List<CycleRecord> out = new ArrayList<>();
            for (CycleRecord c : cycles) {
                if (c.getUserId() == userId) out.add(c);
            }
            out.sort(Comparator.comparing(CycleRecord::getStartDate));
            return out;
        }

        @Override
        public CycleRecord findCycleById(int id, int userId) {
            for (CycleRecord c : cycles) {
                if (c.getId() == id && c.getUserId() == userId) return c;
            }
            return null;
        }

        @Override
        public CycleRecord findCycleByStartDate(int userId, LocalDate startDate) {
            for (CycleRecord c : cycles) {
                if (c.getUserId() == userId && c.getStartDate().equals(startDate)) return c;
            }
            return null;
        }

        @Override
        public boolean deleteCycle(int id, int userId) {
            return cycles.removeIf(c -> c.getId() == id && c.getUserId() == userId);
        }

        @Override
        public boolean saveSymptom(SymptomRecord symptom) {
            symptom.setId(seq++);
            symptoms.add(symptom);
            return true;
        }

        @Override
        public boolean updateSymptom(SymptomRecord symptom) {
            for (int i = 0; i < symptoms.size(); i++) {
                if (symptoms.get(i).getId() == symptom.getId() && symptoms.get(i).getUserId() == symptom.getUserId()) {
                    symptoms.set(i, symptom);
                    return true;
                }
            }
            return false;
        }

        @Override
        public List<SymptomRecord> loadSymptoms(int userId) {
            List<SymptomRecord> out = new ArrayList<>();
            for (SymptomRecord s : symptoms) {
                if (s.getUserId() == userId) out.add(s);
            }
            out.sort(Comparator.comparing(SymptomRecord::getDate).reversed());
            return out;
        }

        @Override
        public List<SymptomRecord> loadSymptomsByDateRange(int userId, LocalDate from, LocalDate to) {
            List<SymptomRecord> out = new ArrayList<>();
            for (SymptomRecord s : loadSymptoms(userId)) {
                if (from != null && s.getDate().isBefore(from)) continue;
                if (to != null && s.getDate().isAfter(to)) continue;
                out.add(s);
            }
            return out;
        }

        @Override
        public SymptomRecord findSymptomById(int id, int userId) {
            for (SymptomRecord s : symptoms) {
                if (s.getId() == id && s.getUserId() == userId) return s;
            }
            return null;
        }

        @Override
        public SymptomRecord findSymptomByDateAndType(int userId, LocalDate date, SymptomType type) {
            for (SymptomRecord s : symptoms) {
                if (s.getUserId() == userId && s.getDate().equals(date) && s.getSymptomType() == type) return s;
            }
            return null;
        }

        @Override
        public boolean deleteSymptom(int id, int userId) {
            return symptoms.removeIf(s -> s.getId() == id && s.getUserId() == userId);
        }

        @Override
        public boolean deleteAllByUser(int userId) {
            cycles.removeIf(c -> c.getUserId() == userId);
            symptoms.removeIf(s -> s.getUserId() == userId);
            return true;
        }
    }

    private InMemoryRepo repo;
    private AuthService authService;
    private CycleService cycleService;
    private SymptomService symptomService;
    private ReportService reportService;

    @Before
    public void setUp() {
        repo = new InMemoryRepo();
        authService = new AuthService(repo, new PasswordHasher(1000));
        cycleService = new CycleService(repo);
        symptomService = new SymptomService(repo);
        reportService = new ReportService(cycleService, symptomService);
    }

    @Test
    public void authHashesPasswordAndIsolatesInvalidLogin() {
        User u = authService.register("anindya", "rahasia123");
        assertNotEquals("rahasia123", u.getPasswordHash());
        assertNotNull(authService.login("anindya", "rahasia123"));
        assertNull(authService.login("anindya", "salah1234"));
        assertNull(authService.login("unknown", "rahasia123"));
    }

    @Test(expected = DuplicateCycleException.class)
    public void duplicateStartDateThrowsDuplicateException() {
        User u = authService.register("anindya", "rahasia123");
        cycleService.addCycle(new CycleRecord(u.getId(), LocalDate.of(2026, 10, 1), 5, FlowLevel.MEDIUM));
        cycleService.addCycle(new CycleRecord(u.getId(), LocalDate.of(2026, 10, 1), 4, FlowLevel.LIGHT));
    }

    @Test
    public void skipsOutOfRangeGapsAndCalculatesReport() {
        User u = authService.register("anindya", "rahasia123");
        // Cycle gaps: 100 days (ignored), 28, 29, 28 -> valid lengths [28, 29, 28]
        LocalDate d1 = LocalDate.of(2026, 4, 1);
        LocalDate d2 = d1.plusDays(100); // Jul 10
        LocalDate d3 = d2.plusDays(28);  // Aug 7
        LocalDate d4 = d3.plusDays(29);  // Sep 5
        LocalDate d5 = d4.plusDays(28);  // Oct 3

        for (LocalDate d : Arrays.asList(d1, d2, d3, d4, d5)) {
            cycleService.addCycle(new CycleRecord(u.getId(), d, 5, FlowLevel.MEDIUM));
        }

        assertEquals(Arrays.asList(28, 29, 28), cycleService.getCycleLengths(u.getId()));
        assertEquals(1, cycleService.getSkippedGapWarnings(u.getId()).size());

        AnalysisResult pred = reportService.getPrediction(u.getId());
        assertTrue(pred.isAvailable());
        // (1*28 + 2*29 + 3*28) / 6 = 170 / 6 = 28.333
        assertEquals(28.3333, pred.getEstimatedLength(), 0.01);
        assertEquals(d5.plusDays(28), pred.getEstimatedNextDate());

        AnalysisResult pattern = reportService.getPatternResult(u.getId());
        assertTrue(pattern.isAvailable());
        assertFalse(pattern.isFlagged());
    }

    @Test
    public void preventsDuplicateSymptomOnSameDate() {
        User u = authService.register("yaser123", "password123");
        LocalDate today = LocalDate.now();
        symptomService.addSymptom(new SymptomRecord(u.getId(), today, SymptomType.CRAMPS, 4, MoodLevel.NEUTRAL));
        symptomService.addSymptom(new SymptomRecord(u.getId(), today, SymptomType.FATIGUE, 2, MoodLevel.HAPPY));
        try {
            symptomService.addSymptom(new SymptomRecord(u.getId(), today, SymptomType.CRAMPS, 5, MoodLevel.SAD));
            fail("Expected duplicate symptom error");
        } catch (IllegalArgumentException expected) {
            assertTrue(expected.getMessage().contains("sudah dicatat"));
        }
    }
}
