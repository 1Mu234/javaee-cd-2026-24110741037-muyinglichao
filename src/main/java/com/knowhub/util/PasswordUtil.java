package com.knowhub.util;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * 密码哈希工具（PBKDF2WithHmacSHA256，JDK 内置，零外部依赖）。
 *
 * 存储格式： iterations:salt:hash   （均为 Base64）
 * 注册时 hash，登录时 check；旧明文密码在 UserService.login 中无感升级为哈希。
 */
public class PasswordUtil {

    private static final int ITERATIONS = 120_000;
    private static final int SALT_LENGTH = 16;   // 字节
    private static final int HASH_LENGTH = 256;  // 位

    private static final SecureRandom RANDOM = new SecureRandom();

    public static String hash(String rawPassword) {
        if (rawPassword == null) throw new IllegalArgumentException("密码不能为空");
        try {
            byte[] salt = new byte[SALT_LENGTH];
            RANDOM.nextBytes(salt);

            PBEKeySpec spec = new PBEKeySpec(rawPassword.toCharArray(), salt, ITERATIONS, HASH_LENGTH);
            SecretKeyFactory factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            byte[] hash = factory.generateSecret(spec).getEncoded();

            return ITERATIONS + ":" + Base64.getEncoder().encodeToString(salt)
                    + ":" + Base64.getEncoder().encodeToString(hash);
        } catch (Exception e) {
            throw new RuntimeException("密码哈希失败", e);
        }
    }

    public static boolean check(String rawPassword, String stored) {
        if (rawPassword == null || stored == null || stored.isBlank()) return false;
        try {
            String[] parts = stored.split(":");
            if (parts.length != 3) return false;

            int iterations = Integer.parseInt(parts[0]);
            byte[] salt = Base64.getDecoder().decode(parts[1]);
            byte[] expected = Base64.getDecoder().decode(parts[2]);

            PBEKeySpec spec = new PBEKeySpec(rawPassword.toCharArray(), salt, iterations, expected.length * 8);
            SecretKeyFactory factory = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256");
            byte[] actual = factory.generateSecret(spec).getEncoded();

            return MessageDigest.isEqual(expected, actual); // 常量时间比较，防时序攻击
        } catch (Exception e) {
            return false;
        }
    }
}
