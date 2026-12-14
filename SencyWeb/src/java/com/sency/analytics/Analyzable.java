package com.sency.analytics;

import java.util.List;

/**
 * Polymorphic contract for cycle data analyzers (prediction and pattern detection).
 */
public interface Analyzable {
    AnalysisResult analyze(List<Integer> lengths);

    String getName();
}
