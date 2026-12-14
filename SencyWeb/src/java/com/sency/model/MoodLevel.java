package com.sency.model;

public enum MoodLevel {
    HAPPY("Senang"),
    NEUTRAL("Netral"),
    SAD("Sedih");

    private final String label;

    MoodLevel(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
