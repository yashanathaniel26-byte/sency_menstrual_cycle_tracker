package com.sency.analytics;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

/**
 * Encapsulates prediction or pattern analysis results.
 */
public class AnalysisResult {
    public static final String DEFAULT_DISCLAIMER =
            "Hasil estimasi WMA, statistik parameter FIGO, dan penanda pola bersifat informatif "
            + "berdasarkan catatan pribadi Anda—bukan diagnosis medis, rekomendasi pengobatan, "
            + "atau penentuan masa subur/kontrasepsi.";

    private boolean available;
    private double estimatedLength;
    private LocalDate estimatedNextDate;
    private LocalDate rangeStart;
    private LocalDate rangeEnd;
    private int cyclesUsed;
    private boolean flagged;
    private final List<String> messages = new ArrayList<>();
    private String disclaimer = DEFAULT_DISCLAIMER;

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean available) {
        this.available = available;
    }

    public double getEstimatedLength() {
        return estimatedLength;
    }

    public void setEstimatedLength(double estimatedLength) {
        this.estimatedLength = estimatedLength;
    }

    public int getRoundedEstimatedLength() {
        return (int) Math.round(estimatedLength);
    }

    public LocalDate getEstimatedNextDate() {
        return estimatedNextDate;
    }

    public void setEstimatedNextDate(LocalDate estimatedNextDate) {
        this.estimatedNextDate = estimatedNextDate;
    }

    public LocalDate getRangeStart() {
        return rangeStart;
    }

    public void setRangeStart(LocalDate rangeStart) {
        this.rangeStart = rangeStart;
    }

    public LocalDate getRangeEnd() {
        return rangeEnd;
    }

    public void setRangeEnd(LocalDate rangeEnd) {
        this.rangeEnd = rangeEnd;
    }

    public int getCyclesUsed() {
        return cyclesUsed;
    }

    public void setCyclesUsed(int cyclesUsed) {
        this.cyclesUsed = cyclesUsed;
    }

    public boolean isFlagged() {
        return flagged;
    }

    public void setFlagged(boolean flagged) {
        this.flagged = flagged;
    }

    public List<String> getMessages() {
        return Collections.unmodifiableList(messages);
    }

    public void addMessage(String message) {
        if (message != null && !message.trim().isEmpty()) {
            messages.add(message.trim());
        }
    }

    public String getDisclaimer() {
        return disclaimer;
    }

    public void setDisclaimer(String disclaimer) {
        if (disclaimer != null && !disclaimer.trim().isEmpty()) {
            this.disclaimer = disclaimer;
        }
    }

    public String getSummary() {
        if (!available && !messages.isEmpty()) {
            return messages.get(0);
        }
        if (estimatedNextDate != null) {
            return String.format("Estimasi panjang siklus: %.1f hari, perkiraan tanggal: %s (%s s.d. %s)",
                    estimatedLength, estimatedNextDate, rangeStart, rangeEnd);
        }
        return messages.isEmpty() ? "Dalam Rentang" : String.join("; ", messages);
    }
}
