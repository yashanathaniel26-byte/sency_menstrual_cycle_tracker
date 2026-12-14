package com.sency.repository;

import com.sency.config.DatabaseConfig;
import com.sency.model.CycleRecord;
import com.sency.model.FlowLevel;
import com.sency.model.MoodLevel;
import com.sency.model.SymptomRecord;
import com.sency.model.SymptomType;
import com.sency.model.User;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * JDBC implementation of DataRepository backed by MySQL/MariaDB (XAMPP).
 */
public class MySqlDataRepository implements DataRepository {

    @Override
    public boolean saveUser(User user) {
        String sql = "INSERT INTO users (username, password_hash, salt) VALUES (?, ?, ?)";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, user.getUsername().trim());
            ps.setString(2, user.getPasswordHash());
            ps.setString(3, user.getSalt());
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        user.setId(keys.getInt(1));
                    }
                }
                return true;
            }
            return false;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menyimpan akun pengguna: " + e.getMessage(), e);
        }
    }

    @Override
    public User findUserByUsername(String username) {
        if (username == null) {
            return null;
        }
        String sql = "SELECT id, username, password_hash, salt, created_at FROM users WHERE username = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapUser(rs);
                }
                return null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal membaca akun pengguna: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean deleteUser(int userId) {
        String sql = "DELETE FROM users WHERE id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menghapus akun pengguna: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean saveCycle(CycleRecord cycle) {
        String sql = "INSERT INTO cycles (user_id, start_date, bleeding_days, flow_level) VALUES (?, ?, ?, ?)";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, cycle.getUserId());
            ps.setDate(2, Date.valueOf(cycle.getStartDate()));
            ps.setInt(3, cycle.getBleedingDays());
            ps.setString(4, cycle.getFlowLevel().name());
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        cycle.setId(keys.getInt(1));
                    }
                }
                return true;
            }
            return false;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menyimpan catatan siklus: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean updateCycle(CycleRecord cycle) {
        String sql = "UPDATE cycles SET start_date = ?, bleeding_days = ?, flow_level = ? WHERE id = ? AND user_id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(cycle.getStartDate()));
            ps.setInt(2, cycle.getBleedingDays());
            ps.setString(3, cycle.getFlowLevel().name());
            ps.setInt(4, cycle.getId());
            ps.setInt(5, cycle.getUserId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memperbarui catatan siklus: " + e.getMessage(), e);
        }
    }

    @Override
    public List<CycleRecord> loadCycles(int userId) {
        String sql = "SELECT id, user_id, start_date, bleeding_days, flow_level, created_at "
                + "FROM cycles WHERE user_id = ? ORDER BY start_date ASC, id ASC";
        List<CycleRecord> list = new ArrayList<>();
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapCycle(rs));
                }
            }
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memuat catatan siklus: " + e.getMessage(), e);
        }
    }

    @Override
    public CycleRecord findCycleById(int id, int userId) {
        String sql = "SELECT id, user_id, start_date, bleeding_days, flow_level, created_at "
                + "FROM cycles WHERE id = ? AND user_id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapCycle(rs) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal mencari catatan siklus: " + e.getMessage(), e);
        }
    }

    @Override
    public CycleRecord findCycleByStartDate(int userId, LocalDate startDate) {
        String sql = "SELECT id, user_id, start_date, bleeding_days, flow_level, created_at "
                + "FROM cycles WHERE user_id = ? AND start_date = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setDate(2, Date.valueOf(startDate));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapCycle(rs) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memeriksa tanggal siklus: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean deleteCycle(int id, int userId) {
        String sql = "DELETE FROM cycles WHERE id = ? AND user_id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menghapus catatan siklus: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean saveSymptom(SymptomRecord symptom) {
        String sql = "INSERT INTO symptoms (user_id, log_date, symptom_type, severity, mood) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, symptom.getUserId());
            ps.setDate(2, Date.valueOf(symptom.getDate()));
            ps.setString(3, symptom.getSymptomType().name());
            ps.setInt(4, symptom.getSeverity());
            ps.setString(5, symptom.getMood().name());
            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        symptom.setId(keys.getInt(1));
                    }
                }
                return true;
            }
            return false;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menyimpan catatan gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean updateSymptom(SymptomRecord symptom) {
        String sql = "UPDATE symptoms SET log_date = ?, symptom_type = ?, severity = ?, mood = ? "
                + "WHERE id = ? AND user_id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, Date.valueOf(symptom.getDate()));
            ps.setString(2, symptom.getSymptomType().name());
            ps.setInt(3, symptom.getSeverity());
            ps.setString(4, symptom.getMood().name());
            ps.setInt(5, symptom.getId());
            ps.setInt(6, symptom.getUserId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memperbarui catatan gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public List<SymptomRecord> loadSymptoms(int userId) {
        String sql = "SELECT id, user_id, log_date, symptom_type, severity, mood, created_at "
                + "FROM symptoms WHERE user_id = ? ORDER BY log_date DESC, id DESC";
        List<SymptomRecord> list = new ArrayList<>();
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapSymptom(rs));
                }
            }
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memuat catatan gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public List<SymptomRecord> loadSymptomsByDateRange(int userId, LocalDate from, LocalDate to) {
        StringBuilder sql = new StringBuilder(
                "SELECT id, user_id, log_date, symptom_type, severity, mood, created_at FROM symptoms WHERE user_id = ?");
        if (from != null) {
            sql.append(" AND log_date >= ?");
        }
        if (to != null) {
            sql.append(" AND log_date <= ?");
        }
        sql.append(" ORDER BY log_date DESC, id DESC");

        List<SymptomRecord> list = new ArrayList<>();
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            ps.setInt(idx++, userId);
            if (from != null) {
                ps.setDate(idx++, Date.valueOf(from));
            }
            if (to != null) {
                ps.setDate(idx, Date.valueOf(to));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapSymptom(rs));
                }
            }
            return list;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memfilter catatan gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public SymptomRecord findSymptomById(int id, int userId) {
        String sql = "SELECT id, user_id, log_date, symptom_type, severity, mood, created_at "
                + "FROM symptoms WHERE id = ? AND user_id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapSymptom(rs) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal mencari catatan gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public SymptomRecord findSymptomByDateAndType(int userId, LocalDate date, SymptomType type) {
        String sql = "SELECT id, user_id, log_date, symptom_type, severity, mood, created_at "
                + "FROM symptoms WHERE user_id = ? AND log_date = ? AND symptom_type = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setDate(2, Date.valueOf(date));
            ps.setString(3, type.name());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapSymptom(rs) : null;
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal memeriksa duplikasi gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean deleteSymptom(int id, int userId) {
        String sql = "DELETE FROM symptoms WHERE id = ? AND user_id = ?";
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menghapus catatan gejala: " + e.getMessage(), e);
        }
    }

    @Override
    public boolean deleteAllByUser(int userId) {
        try (Connection conn = DatabaseConfig.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement ps1 = conn.prepareStatement("DELETE FROM symptoms WHERE user_id = ?");
                 PreparedStatement ps2 = conn.prepareStatement("DELETE FROM cycles WHERE user_id = ?")) {
                ps1.setInt(1, userId);
                ps1.executeUpdate();
                ps2.setInt(1, userId);
                ps2.executeUpdate();
                conn.commit();
                return true;
            } catch (SQLException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (SQLException e) {
            throw new IllegalStateException("Gagal menghapus data pengguna: " + e.getMessage(), e);
        }
    }

    private static User mapUser(ResultSet rs) throws SQLException {
        return new User(
                rs.getInt("id"),
                rs.getString("username"),
                rs.getString("password_hash"),
                rs.getString("salt"),
                toLocalDateTime(rs.getTimestamp("created_at"))
        );
    }

    private static CycleRecord mapCycle(ResultSet rs) throws SQLException {
        return new CycleRecord(
                rs.getInt("id"),
                rs.getInt("user_id"),
                rs.getDate("start_date").toLocalDate(),
                rs.getInt("bleeding_days"),
                FlowLevel.valueOf(rs.getString("flow_level")),
                toLocalDateTime(rs.getTimestamp("created_at"))
        );
    }

    private static SymptomRecord mapSymptom(ResultSet rs) throws SQLException {
        return new SymptomRecord(
                rs.getInt("id"),
                rs.getInt("user_id"),
                rs.getDate("log_date").toLocalDate(),
                SymptomType.valueOf(rs.getString("symptom_type")),
                rs.getInt("severity"),
                MoodLevel.valueOf(rs.getString("mood")),
                toLocalDateTime(rs.getTimestamp("created_at"))
        );
    }

    private static LocalDateTime toLocalDateTime(Timestamp ts) {
        return ts != null ? ts.toLocalDateTime() : LocalDateTime.now();
    }
}
