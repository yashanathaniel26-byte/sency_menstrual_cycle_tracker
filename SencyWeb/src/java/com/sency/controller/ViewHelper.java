package com.sency.controller;

import com.sency.model.User;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Locale;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;

/**
 * Formatting, escaping, and session flash helpers for JSP views and servlets.
 */
public final class ViewHelper {
    private static final Locale ID_LOCALE = new Locale("id", "ID");
    private static final DateTimeFormatter SHORT_DATE = DateTimeFormatter.ofPattern("d MMM yyyy", ID_LOCALE);
    private static final DateTimeFormatter FULL_DATE = DateTimeFormatter.ofPattern("EEEE, d MMMM yyyy", ID_LOCALE);
    private static final DateTimeFormatter DAY_MONTH = DateTimeFormatter.ofPattern("d", ID_LOCALE);

    private ViewHelper() {
    }

    public static User currentUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return null;
        }
        Object obj = session.getAttribute("currentUser");
        return (obj instanceof User) ? (User) obj : null;
    }

    public static void setFlash(HttpServletRequest req, String type, String message) {
        HttpSession session = req.getSession(true);
        session.setAttribute("flashType", type);
        session.setAttribute("flashMessage", message);
    }

    public static void consumeFlash(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) {
            return;
        }
        Object msg = session.getAttribute("flashMessage");
        Object type = session.getAttribute("flashType");
        if (msg != null) {
            req.setAttribute("flashMessage", msg);
            req.setAttribute("flashType", type != null ? type : "info");
            session.removeAttribute("flashMessage");
            session.removeAttribute("flashType");
        }
    }

    public static String formatDate(LocalDate date) {
        return date == null ? "—" : date.format(SHORT_DATE);
    }

    public static String formatFullDate(LocalDate date) {
        return date == null ? "" : date.format(FULL_DATE);
    }

    public static String formatDateRange(LocalDate start, LocalDate end) {
        if (start == null || end == null) {
            return "—";
        }
        if (start.getMonth() == end.getMonth() && start.getYear() == end.getYear()) {
            return start.format(DAY_MONTH) + " – " + end.format(SHORT_DATE);
        }
        return start.format(SHORT_DATE) + " – " + end.format(SHORT_DATE);
    }

    public static String relativeDaysLabel(LocalDate targetDate) {
        if (targetDate == null) {
            return "";
        }
        long diff = ChronoUnit.DAYS.between(LocalDate.now(), targetDate);
        if (diff > 0) {
            return diff + " hari lagi";
        }
        if (diff == 0) {
            return "Hari ini";
        }
        return Math.abs(diff) + " hari lalu";
    }

    public static String escapeHtml(String input) {
        if (input == null) {
            return "";
        }
        return input
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public static String toJsonStringArray(List<String> items) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < items.size(); i++) {
            if (i > 0) {
                sb.append(',');
            }
            String s = items.get(i).replace("\\", "\\\\").replace("\"", "\\\"");
            sb.append('"').append(s).append('"');
        }
        sb.append(']');
        return sb.toString();
    }

    public static String toJsonIntArray(List<Integer> items) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < items.size(); i++) {
            if (i > 0) {
                sb.append(',');
            }
            sb.append(items.get(i));
        }
        sb.append(']');
        return sb.toString();
    }
}
