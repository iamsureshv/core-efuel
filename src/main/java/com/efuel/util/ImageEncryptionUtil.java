package com.efuel.util;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.Arrays;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.IvParameterSpec;
import lombok.extern.slf4j.Slf4j;
/*
This util class contains the implementation of decryption and encryption, during this process it will help to generate the
secret key.
 */
@Slf4j
public class ImageEncryptionUtil {
    private static final String KEY_FILE_PATH = "encryptionKey.key";

    public static SecretKey generateKey() throws NoSuchAlgorithmException {
        KeyGenerator keyGen = KeyGenerator.getInstance("AES");
        keyGen.init(256);
        SecretKey key = keyGen.generateKey();
        log.info("Generated Key: " + Arrays.toString(key.getEncoded()));
        return key;
    }

    public static SecretKey retrieveStoredKey() throws Exception {
        Path keyPath = Paths.get(KEY_FILE_PATH);
        if (!Files.exists(keyPath)) {
            SecretKey newKey = generateKey();
            Files.write(keyPath, newKey.getEncoded());
            log.info("Generated new encryption key: " + Arrays.toString(newKey.getEncoded()));
            return newKey;
        } else {
            byte[] keyBytes = Files.readAllBytes(keyPath);
            SecretKey key = new javax.crypto.spec.SecretKeySpec(keyBytes, "AES");
            log.info("Retrieved existing encryption key: " + Arrays.toString(key.getEncoded()));
            return key;
        }
    }

    public static byte[] encrypt(byte[] data, SecretKey key) throws Exception {
        Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5Padding");
        byte[] iv = generateIv();
        IvParameterSpec ivSpec = new IvParameterSpec(iv);
        cipher.init(Cipher.ENCRYPT_MODE, key, ivSpec);

        byte[] encryptedData = cipher.doFinal(data);
        byte[] ivAndEncryptedData = combineIvAndEncryptedData(iv, encryptedData);

        log.info("Encrypted data with IV: {} and key: {}", Arrays.toString(iv), Arrays.toString(key.getEncoded()));
        log.info("IV and Encrypted data length: {}", ivAndEncryptedData.length);
        return ivAndEncryptedData;
    }

    private static byte[] combineIvAndEncryptedData(byte[] iv, byte[] encryptedData) {
        byte[] combined = new byte[iv.length + encryptedData.length];
        System.arraycopy(iv, 0, combined, 0, iv.length);
        System.arraycopy(encryptedData, 0, combined, iv.length, encryptedData.length);
        return combined;
    }

    public static byte[] decrypt(byte[] ivAndEncryptedData, SecretKey key) throws Exception {
        if (ivAndEncryptedData.length < 16) {
            throw new IllegalArgumentException("Invalid IV and encrypted data length");
        }

        byte[] iv = Arrays.copyOfRange(ivAndEncryptedData, 0, 16);
        byte[] encryptedData = Arrays.copyOfRange(ivAndEncryptedData, 16, ivAndEncryptedData.length);

        log.info("Decrypting data with IV: {} and key: {}", Arrays.toString(iv), Arrays.toString(key.getEncoded()));
        log.info("Encrypted data length: {}", encryptedData.length);
        log.info("Total IV + encrypted data length: {}", ivAndEncryptedData.length);

        Cipher cipher = Cipher.getInstance("AES/CBC/PKCS5Padding");
        IvParameterSpec ivSpec = new IvParameterSpec(iv);
        cipher.init(Cipher.DECRYPT_MODE, key, ivSpec);

        // Ensure the encrypted data length is a multiple of 16 for valid decryption.
        if (encryptedData.length % 16 != 0) {
            log.error("Encrypted data length is not a multiple of 16, decryption will fail.");
            throw new Exception("Encrypted data length must be a multiple of 16 for proper decryption");
        }

        try {
            byte[] decryptedData = cipher.doFinal(encryptedData);
            log.info("Decryption successful, decrypted data length: {}", decryptedData.length);
            return decryptedData;
        } catch (javax.crypto.BadPaddingException e) {
            log.error("Error during decryption: Incorrect padding or corrupted data");
            throw new Exception("Error during decryption", e);
        }
    }

    private static byte[] generateIv() {
        byte[] iv = new byte[16];
        new SecureRandom().nextBytes(iv);
        return iv;
    }
}
