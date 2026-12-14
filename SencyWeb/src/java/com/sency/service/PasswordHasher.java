package com.sency.service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.security.spec.InvalidKeySpecException;
import java.util.Base64;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;

/**
 * Hashes and verifies user passwords using PBKDF2WithHmacSHA256 and random salts.
 */
public class PasswordHasher {
    private static final int SALT_BYTES = 16;
    private static final int KEY_LENGTH = 256;
    private final int iterations;
    private final SecureRandom secureRandom = new SecureRandom();

    public PasswordHasher() {
        this(10000);
    }

    public PasswordHasher(int iterations) {
        this.iterations = iterations;
    }

    public String generateSalt() {
        byte[] salt = new byte[SALT_BYTES];
        secureRandom.nextBytes(salt);
        return Base64.getEncoder().encodeToString(salt);
    }

    public String hash(String plain, String salt) {
        if (plain == null || salt == null) {
            throw new IllegalArgumentException("Password dan salt tidak boleh kosong.");
        }
        try {
            byte[] saltBytes = Base64.getDecoder().decode(salt);
            PBEKeySpec spec = new PBEKeySpec(plain.toCharArray(), saltBytes, iterations, KEY_LENGTH);
            SecretKeyFactory skf = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            byte[] hash = skf.generateSecret(spec).getEncoded();
            return Base64.getEncoder().encodeToString(hash);
        } catch (NoSuchAlgorithmException | InvalidKeySpecException e) {
            throw new IllegalStateException("Gagal melakukan hash password: " + e.getMessage(), e);
        }
    }

    public boolean verify(String plain, String salt, String expectedHash) {
        if (plain == null || salt == null || expectedHash == null) {
            return false;
        }
        String computed = hash(plain, salt);
        return MessageDigest.isEqual(
                computed.getBytes(StandardCharsets.UTF_8),
                expectedHash.getBytes(StandardCharsets.UTF_8)
        );
    }
}
