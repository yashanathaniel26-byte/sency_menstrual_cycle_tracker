package com.sency.model;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

/**
 * Domain model representing a menstrual cycle entry.
 */
public class CycleRecord extends BaseEntity {
    public static final int MIN_BLEEDING_DAYS = 1;
    public static final int MAX_BLEEDING_DAYS = 14;
    public static final int FIGO_MAX_BLEEDING_DAYS = 8;

    private int userId;
    private LocalDate startDate;
    private int bleedingDays;
    private FlowLevel flowLevel;

    public CycleRecord() {
        super();
    }

    public CycleRecord(int userId, LocalDate startDate, int bleedingDays, FlowLevel flowLevel) {
        super();
        this.userId = userId;
        this.startDate = startDate;
        this.bleedingDays = bleedingDays;
        this.flowLevel = flowLevel;
    }

    public CycleRecord(int id, int userId, LocalDate startDate, int bleedingDays,
                       FlowLevel flowLevel, LocalDateTime createdAt) {
        super(id, createdAt);
        this.userId = userId;
        this.startDate = startDate;
        this.bleedingDays = bleedingDays;
        this.flowLevel = flowLevel;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public LocalDate getStartDate() {
        return startDate;
    }

    public void setStartDate(LocalDate startDate) {
        this.startDate = startDate;
    }

    public int getBleedingDays() {
        return bleedingDays;
    }

    public void setBleedingDays(int bleedingDays) {
        this.bleedingDays = bleedingDays;
    }

    public FlowLevel getFlowLevel() {
        return flowLevel;
    }

    public void setFlowLevel(FlowLevel flowLevel) {
        this.flowLevel = flowLevel;
    }

    public LocalDate getEndDate() {
        if (startDate == null || bleedingDays < 1) {
            return startDate;
        }
        return startDate.plusDays(bleedingDays - 1L);
    }

    public int getCycleLengthTo(CycleRecord next) {
        if (startDate == null || next == null || next.getStartDate() == null) {
            return -1;
        }
        return (int) ChronoUnit.DAYS.between(this.startDate, next.getStartDate());
    }

    public boolean overlapsWith(CycleRecord other) {
        if (other == null || this.startDate == null || other.getStartDate() == null) {
            return false;
        }
        LocalDate thisEnd = this.getEndDate();
        LocalDate otherEnd = other.getEndDate();
        return !this.startDate.isAfter(otherEnd) && !other.getStartDate().isAfter(thisEnd);
    }

    public boolean isExtendedBleeding() {
        return bleedingDays > FIGO_MAX_BLEEDING_DAYS;
    }

    @Override
    public boolean validate() {
        return userId > 0
                && startDate != null
                && !startDate.isAfter(LocalDate.now())
                && bleedingDays >= MIN_BLEEDING_DAYS
                && bleedingDays <= MAX_BLEEDING_DAYS
                && flowLevel != null;
    }
}
