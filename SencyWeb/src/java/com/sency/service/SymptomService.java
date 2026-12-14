package com.sency.service;

import com.sency.model.SymptomRecord;
import com.sency.repository.DataRepository;
import java.time.LocalDate;
import java.util.List;

/**
 * Manages daily symptom and mood records with duplicate and range validation.
 */
public class SymptomService {
    private final DataRepository repository;

    public SymptomService(DataRepository repository) {
        this.repository = repository;
    }

    public boolean addSymptom(SymptomRecord symptom) {
        validateSymptomInput(symptom);
        SymptomRecord duplicate = repository.findSymptomByDateAndType(
                symptom.getUserId(), symptom.getDate(), symptom.getSymptomType());
        if (duplicate != null) {
            throw new IllegalArgumentException(
                    "Gejala " + symptom.getSymptomType().getLabel()
                    + " sudah dicatat pada tanggal tersebut. Pilih gejala lain atau ubah catatan yang ada."
            );
        }
        return repository.saveSymptom(symptom);
    }

    public boolean updateSymptom(SymptomRecord symptom) {
        if (symptom == null || symptom.getId() <= 0) {
            throw new IllegalArgumentException("ID catatan gejala tidak valid.");
        }
        validateSymptomInput(symptom);
        SymptomRecord owned = repository.findSymptomById(symptom.getId(), symptom.getUserId());
        if (owned == null) {
            throw new IllegalArgumentException("Catatan gejala tidak ditemukan.");
        }
        SymptomRecord duplicate = repository.findSymptomByDateAndType(
                symptom.getUserId(), symptom.getDate(), symptom.getSymptomType());
        if (duplicate != null && duplicate.getId() != symptom.getId()) {
            throw new IllegalArgumentException(
                    "Gejala " + symptom.getSymptomType().getLabel()
                    + " sudah dicatat pada tanggal tersebut."
            );
        }
        return repository.updateSymptom(symptom);
    }

    public boolean deleteSymptom(int id, int userId) {
        return repository.deleteSymptom(id, userId);
    }

    public SymptomRecord getById(int id, int userId) {
        return repository.findSymptomById(id, userId);
    }

    public List<SymptomRecord> getAll(int userId) {
        return repository.loadSymptoms(userId);
    }

    public List<SymptomRecord> getByDateRange(int userId, LocalDate from, LocalDate to) {
        if (from == null && to == null) {
            return getAll(userId);
        }
        return repository.loadSymptomsByDateRange(userId, from, to);
    }

    private void validateSymptomInput(SymptomRecord symptom) {
        if (symptom == null) {
            throw new IllegalArgumentException("Data gejala tidak boleh kosong.");
        }
        if (symptom.getDate() == null) {
            throw new IllegalArgumentException("Tanggal pencatatan wajib diisi.");
        }
        if (symptom.getDate().isAfter(LocalDate.now())) {
            throw new IllegalArgumentException("Tanggal pencatatan tidak boleh di masa depan.");
        }
        if (symptom.getSymptomType() == null) {
            throw new IllegalArgumentException("Jenis gejala wajib dipilih.");
        }
        if (symptom.getSeverity() < SymptomRecord.MIN_SEVERITY
                || symptom.getSeverity() > SymptomRecord.MAX_SEVERITY) {
            throw new IllegalArgumentException("Tingkat keparahan harus bernilai 1 sampai 5.");
        }
        if (symptom.getMood() == null) {
            throw new IllegalArgumentException("Suasana hati wajib dipilih.");
        }
        if (!symptom.validate()) {
            throw new IllegalArgumentException("Data gejala tidak valid.");
        }
    }
}
