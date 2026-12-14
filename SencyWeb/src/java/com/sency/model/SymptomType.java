package com.sency.model;

public enum SymptomType {
    CRAMPS("Kram Perut"),
    HEADACHE("Sakit Kepala"),
    FATIGUE("Lelah"),
    BLOATING("Kembung"),
    BACK_PAIN("Nyeri Punggung"),
    NAUSEA("Mual"),
    ACNE("Jerawat"),
    BREAST_TENDERNESS("Nyeri Payudara");

    private final String label;

    SymptomType(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
