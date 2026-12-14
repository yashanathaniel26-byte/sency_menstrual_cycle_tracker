package com.sency.model;

public enum FlowLevel {
    LIGHT("Ringan"),
    MEDIUM("Sedang"),
    HEAVY("Berat");

    private final String label;

    FlowLevel(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }

    public String getDisplayLabel() {
        return name() + " (" + label + ")";
    }
}
