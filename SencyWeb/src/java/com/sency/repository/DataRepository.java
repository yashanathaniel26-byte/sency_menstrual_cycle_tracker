package com.sency.repository;

import com.sency.model.CycleRecord;
import com.sency.model.SymptomRecord;
import com.sency.model.SymptomType;
import com.sency.model.User;
import java.time.LocalDate;
import java.util.List;

/**
 * Persistence contract for Sency user, cycle, and symptom records.
 */
public interface DataRepository {
    boolean saveUser(User user);

    User findUserByUsername(String username);

    boolean deleteUser(int userId);

    boolean saveCycle(CycleRecord cycle);

    boolean updateCycle(CycleRecord cycle);

    List<CycleRecord> loadCycles(int userId);

    CycleRecord findCycleById(int id, int userId);

    CycleRecord findCycleByStartDate(int userId, LocalDate startDate);

    boolean deleteCycle(int id, int userId);

    boolean saveSymptom(SymptomRecord symptom);

    boolean updateSymptom(SymptomRecord symptom);

    List<SymptomRecord> loadSymptoms(int userId);

    List<SymptomRecord> loadSymptomsByDateRange(int userId, LocalDate from, LocalDate to);

    SymptomRecord findSymptomById(int id, int userId);

    SymptomRecord findSymptomByDateAndType(int userId, LocalDate date, SymptomType type);

    boolean deleteSymptom(int id, int userId);

    boolean deleteAllByUser(int userId);
}
