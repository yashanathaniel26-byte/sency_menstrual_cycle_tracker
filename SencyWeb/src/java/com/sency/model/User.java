package com.sency.model;

import java.time.LocalDateTime;

/**
 * Domain model representing a Sency user account.
 */
public class User extends BaseEntity {
    private String username;
    private String passwordHash;
    private String salt;

    public User() {
        super();
    }

    public User(String username, String passwordHash, String salt) {
        super();
        this.username = username;
        this.passwordHash = passwordHash;
        this.salt = salt;
    }

    public User(int id, String username, String passwordHash, String salt, LocalDateTime createdAt) {
        super(id, createdAt);
        this.username = username;
        this.passwordHash = passwordHash;
        this.salt = salt;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getSalt() {
        return salt;
    }

    public void setSalt(String salt) {
        this.salt = salt;
    }

    @Override
    public boolean validate() {
        return username != null
                && username.trim().length() >= 4
                && username.trim().length() <= 50
                && passwordHash != null && !passwordHash.isEmpty()
                && salt != null && !salt.isEmpty();
    }
}
