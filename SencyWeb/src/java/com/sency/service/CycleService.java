package com.sency.service;

import com.sency.model.CycleRecord;
import com.sency.repository.DataRepository;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Manages menstrual cycle records, overlap/duplicate validation, and cycle length intervals.
 */
public class CycleService {
    public static final int MIN_VALID_GAP = 15;
    public static final int MAX_VALID_GAP = 90;

    public static class DuplicateCycleException extends RuntimeException {
        private final CycleRecord existingCycle;

        public DuplicateCycleException(CycleRecord existingCycle, String message) {
            super(message);
            this.existingCycle = existingCycle;
        }

        public CycleRecord getExistingCycle() {
            return existingCycle;
        }
    }

    public static class CycleViewItem {
        private final CycleRecord cycle;
        private final Integer cycleLengthDays;
        private final boolean gapOutOfRange;
        private final String gapNote;

        public CycleViewItem(CycleRecord cycle, Integer cycleLengthDays, boolean gapOutOfRange, String gapNote) {
            this.cycle = cycle;
            this.cycleLengthDays = cycleLengthDays;
            this.gapOutOfRange = gapOutOfRange;
            this.gapNote = gapNote;
        }

        public CycleRecord getCycle() {
            return cycle;
        }

        public Integer getCycleLengthDays() {
            return cycleLengthDays;
        }

        public boolean isGapOutOfRange() {
            return gapOutOfRange;
        }

        public String getGapNote() {
            return gapNote;
        }
    }

    private final DataRepository repository;

    public CycleService(DataRepository repository) {
        this.repository = repository;
    }

    public boolean addCycle(CycleRecord cycle) {
        validateCycleInput(cycle);
        CycleRecord existingSameDate = repository.findCycleByStartDate(cycle.getUserId(), cycle.getStartDate());
        if (existingSameDate != null) {
            throw new DuplicateCycleException(
                    existingSameDate,
                    "Catatan siklus pada tanggal mulai " + cycle.getStartDate() + " sudah ada."
            );
        }
        if (isOverlapping(cycle)) {
            throw new IllegalArgumentException(
                    "Periode menstruasi tidak boleh tumpang tindih dengan catatan siklus sebelumnya."
            );
        }
        return repository.saveCycle(cycle);
    }

    public boolean overwriteCycleByDate(CycleRecord cycle) {
        validateCycleInput(cycle);
        CycleRecord existing = repository.findCycleByStartDate(cycle.getUserId(), cycle.getStartDate());
        if (existing == null) {
            return addCycle(cycle);
        }
        cycle.setId(existing.getId());
        if (isOverlapping(cycle)) {
            throw new IllegalArgumentException(
                    "Periode menstruasi hasil pembaruan tumpang tindih dengan catatan siklus lain."
            );
        }
        return repository.updateCycle(cycle);
    }

    public boolean updateCycle(CycleRecord cycle) {
        if (cycle == null || cycle.getId() <= 0) {
            throw new IllegalArgumentException("ID catatan siklus tidak valid.");
        }
        validateCycleInput(cycle);
        CycleRecord owned = repository.findCycleById(cycle.getId(), cycle.getUserId());
        if (owned == null) {
            throw new IllegalArgumentException("Catatan siklus tidak ditemukan.");
        }
        CycleRecord sameDate = repository.findCycleByStartDate(cycle.getUserId(), cycle.getStartDate());
        if (sameDate != null && sameDate.getId() != cycle.getId()) {
            throw new IllegalArgumentException(
                    "Tanggal mulai " + cycle.getStartDate() + " sudah digunakan oleh catatan lain."
            );
        }
        if (isOverlapping(cycle)) {
            throw new IllegalArgumentException(
                    "Periode menstruasi tidak boleh tumpang tindih dengan catatan siklus lain."
            );
        }
        return repository.updateCycle(cycle);
    }

    public boolean deleteCycle(int id, int userId) {
        return repository.deleteCycle(id, userId);
    }

    public CycleRecord getCycleById(int id, int userId) {
        return repository.findCycleById(id, userId);
    }

    public List<CycleRecord> getCycles(int userId) {
        return repository.loadCycles(userId);
    }

    public List<CycleRecord> getCyclesFiltered(int userId, LocalDate from, LocalDate to) {
        List<CycleRecord> all = getCycles(userId);
        List<CycleRecord> filtered = new ArrayList<>();
        for (CycleRecord c : all) {
            if (from != null && c.getStartDate().isBefore(from)) {
                continue;
            }
            if (to != null && c.getStartDate().isAfter(to)) {
                continue;
            }
            filtered.add(c);
        }
        return filtered;
    }

    public boolean isDuplicate(CycleRecord cycle) {
        if (cycle == null || cycle.getStartDate() == null) {
            return false;
        }
        CycleRecord existing = repository.findCycleByStartDate(cycle.getUserId(), cycle.getStartDate());
        return existing != null && existing.getId() != cycle.getId();
    }

    public boolean isOverlapping(CycleRecord candidate) {
        List<CycleRecord> existing = repository.loadCycles(candidate.getUserId());
        for (CycleRecord other : existing) {
            if (candidate.getId() > 0 && other.getId() == candidate.getId()) {
                continue;
            }
            if (candidate.overlapsWith(other)) {
                return true;
            }
        }
        return false;
    }

    /**
     * Returns valid cycle lengths (15..90 days) in chronological order for WMA and FIGO analysis.
     */
    public List<Integer> getCycleLengths(int userId) {
        List<CycleRecord> cycles = getCycles(userId);
        List<Integer> lengths = new ArrayList<>();
        for (int i = 0; i < cycles.size() - 1; i++) {
            int gap = cycles.get(i).getCycleLengthTo(cycles.get(i + 1));
            if (isValidGap(gap)) {
                lengths.add(gap);
            }
        }
        return lengths;
    }

    public List<String> getSkippedGapWarnings(int userId) {
        List<CycleRecord> cycles = getCycles(userId);
        List<String> warnings = new ArrayList<>();
        for (int i = 0; i < cycles.size() - 1; i++) {
            CycleRecord current = cycles.get(i);
            CycleRecord next = cycles.get(i + 1);
            int gap = current.getCycleLengthTo(next);
            if (!isValidGap(gap)) {
                warnings.add(String.format(
                        "Jarak antara %s dan %s adalah %d hari (%s), sehingga tidak dipakai dalam estimasi WMA.",
                        current.getStartDate(), next.getStartDate(), gap,
                        gap < MIN_VALID_GAP ? "< 15 hari" : "> 90 hari"
                ));
            }
        }
        return warnings;
    }

    public List<CycleViewItem> getCycleViewItemsDesc(int userId, LocalDate from, LocalDate to) {
        List<CycleRecord> all = getCycles(userId);
        List<CycleViewItem> ascending = new ArrayList<>();
        for (int i = 0; i < all.size(); i++) {
            CycleRecord current = all.get(i);
            Integer length = null;
            boolean outOfRange = false;
            String note = null;
            if (i < all.size() - 1) {
                int gap = current.getCycleLengthTo(all.get(i + 1));
                length = gap;
                if (!isValidGap(gap)) {
                    outOfRange = true;
                    note = gap < MIN_VALID_GAP
                            ? "Jarak < 15 hari (diabaikan di WMA)"
                            : "Jarak > 90 hari (diabaikan di WMA)";
                }
            }
            if (from != null && current.getStartDate().isBefore(from)) {
                continue;
            }
            if (to != null && current.getStartDate().isAfter(to)) {
                continue;
            }
            ascending.add(new CycleViewItem(current, length, outOfRange, note));
        }
        Collections.reverse(ascending);
        return ascending;
    }

    public static boolean isValidGap(int gap) {
        return gap >= MIN_VALID_GAP && gap <= MAX_VALID_GAP;
    }

    private void validateCycleInput(CycleRecord cycle) {
        if (cycle == null) {
            throw new IllegalArgumentException("Data siklus tidak boleh kosong.");
        }
        if (cycle.getStartDate() == null) {
            throw new IllegalArgumentException("Tanggal mulai menstruasi wajib diisi.");
        }
        if (cycle.getStartDate().isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("Tanggal mulai tidak boleh di masa depan.");
        }
        if (cycle.getBleedingDays() < CycleRecord.MIN_BLEEDING_DAYS
                || cycle.getBleedingDays() > CycleRecord.MAX_BLEEDING_DAYS) {
            throw new IllegalArgumentException("Durasi menstruasi harus berada di antara 1 sampai 14 hari.");
        }
        if (cycle.getFlowLevel() == null) {
            throw new IllegalArgumentException("Tingkat aliran wajib dipilih.");
        }
        if (!cycle.validate()) {
            throw new IllegalArgumentException("Data siklus tidak valid.");
        }
    }
}
