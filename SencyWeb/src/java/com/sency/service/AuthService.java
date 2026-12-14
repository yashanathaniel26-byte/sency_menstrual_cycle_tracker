package com.sency.service;

import com.sency.model.User;
import com.sency.repository.DataRepository;

/**
 * Handles user registration, authentication, and account deletion.
 */
public class AuthService {
    public static final int MIN_USERNAME_LENGTH = 4;
    public static final int MIN_PASSWORD_LENGTH = 8;

    private final DataRepository repository;
    private final PasswordHasher hasher;

    public AuthService(DataRepository repository) {
        this(repository, new PasswordHasher());
    }

    public AuthService(DataRepository repository, PasswordHasher hasher) {
        this.repository = repository;
        this.hasher = hasher;
    }

    public User register(String username, String password) {
        String cleanUsername = (username == null) ? "" : username.trim();
        if (cleanUsername.length() < MIN_USERNAME_LENGTH) {
            throw new IllegalArgumentException("Username minimal " + MIN_USERNAME_LENGTH + " karakter.");
        }
        if (cleanUsername.length() > 50 || !cleanUsername.matches("^[a-zA-Z0-9_.-]+$")) {
            throw new IllegalArgumentException("Username hanya boleh berisi huruf, angka, titik, garis bawah, atau tanda hubung (maks. 50 karakter).");
        }
        if (password == null || password.length() < MIN_PASSWORD_LENGTH) {
            throw new IllegalArgumentException("Password minimal " + MIN_PASSWORD_LENGTH + " karakter.");
        }
        if (repository.findUserByUsername(cleanUsername) != null) {
            throw new IllegalArgumentException("Username sudah digunakan. Silakan pilih username lain.");
        }

        String salt = hasher.generateSalt();
        String hash = hasher.hash(password, salt);
        User user = new User(cleanUsername, hash, salt);
        if (!user.validate()) {
            throw new IllegalArgumentException("Data akun tidak valid.");
        }
        if (!repository.saveUser(user)) {
            throw new IllegalStateException("Gagal menyimpan akun baru.");
        }
        return user;
    }

    public User login(String username, String password) {
        if (username == null || password == null || username.trim().isEmpty() || password.isEmpty()) {
            return null;
        }
        User user = repository.findUserByUsername(username.trim());
        if (user == null) {
            return null;
        }
        if (!hasher.verify(password, user.getSalt(), user.getPasswordHash())) {
            return null;
        }
        return user;
    }

    public boolean deleteAccount(int userId) {
        if (userId <= 0) {
            return false;
        }
        return repository.deleteUser(userId);
    }
}
