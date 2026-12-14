package com.sency.controller;

import com.sency.repository.DataRepository;
import com.sency.repository.MySqlDataRepository;
import com.sency.service.AuthService;
import com.sency.service.CycleService;
import com.sency.service.ReportService;
import com.sency.service.SymptomService;

/**
 * Shared service wiring for Sency servlets.
 */
public final class AppServices {
    private static final DataRepository REPOSITORY = new MySqlDataRepository();
    private static final AuthService AUTH_SERVICE = new AuthService(REPOSITORY);
    private static final CycleService CYCLE_SERVICE = new CycleService(REPOSITORY);
    private static final SymptomService SYMPTOM_SERVICE = new SymptomService(REPOSITORY);
    private static final ReportService REPORT_SERVICE = new ReportService(CYCLE_SERVICE, SYMPTOM_SERVICE);

    private AppServices() {
    }

    public static AuthService auth() {
        return AUTH_SERVICE;
    }

    public static CycleService cycles() {
        return CYCLE_SERVICE;
    }

    public static SymptomService symptoms() {
        return SYMPTOM_SERVICE;
    }

    public static ReportService reports() {
        return REPORT_SERVICE;
    }
}
