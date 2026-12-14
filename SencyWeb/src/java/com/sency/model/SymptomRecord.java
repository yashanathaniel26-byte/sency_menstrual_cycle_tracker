package com.sency.model;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * Domain model representing a daily symptom and mood entry.
 */
public class SymptomRecord extends BaseEntity {
    public static final int MIN_SEVERITY = 1;
    public static final int MAX_SEVERITY = 5;

    private int userId;
    private LocalDate date;
    private SymptomType symptomType;
    private int severity;
    private MoodLevel mood;

    public SymptomRecord() {
        super();
    }

    public SymptomRecord(int userId, LocalDate date, SymptomType symptomType,
                         int severity, MoodLevel mood) {
        super();
        this.userId = userId;
        this.date = date;
        this.symptomType = symptomType;
        this.severity = severity;
        this.mood = mood;
    }

    public SymptomRecord(int id, int userId, LocalDate date, SymptomType symptomType,
                         int severity, MoodLevel mood, LocalDateTime createdAt) {
        super(id, createdAt);
        this.userId = userId;
        this.date = date;
        this.symptomType = symptomType;
        this.severity = severity;
        this.mood = mood;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public LocalDate getDate() {
        return date;
    }

    public void setDate(LocalDate date) {
        this.date = date;
    }

    public SymptomType getSymptomType() {
        return symptomType;
    }

    public void setSymptomType(SymptomType symptomType) {
        this.symptomType = symptomType;
    }

    public int getSeverity() {
        return severity;
    }

    public void setSeverity(int severity) {
        this.severity = severity;
    }

    public MoodLevel getMood() {
        return mood;
    }

    public void setMood(MoodLevel mood) {
        this.mood = mood;
    }

    @Override
    public boolean validate() {
        return userId > 0
                && date != null
                && !date.isAfter(LocalDate.now())
                && symptomType != null
                && severity >= MIN_SEVERITY
                && severity <= MAX_SEVERITY
                && mood != null;
    }
}
