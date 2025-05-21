package com.efuel.helper;

import com.efuel.util.ImageEncryptionUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;
import java.util.Base64;

@Slf4j
@Component
public class RetrieveImageHelper {


    @Value("${shift.upload.path}")
    private String uploadPath;

    public byte[] getDecryptedImage(String filePath) throws Exception {
        try {
            log.info("Attempting to read file: {}", Paths.get(filePath).toAbsolutePath());

            if (!Files.exists(Paths.get(filePath))) {
                log.error("File not found: {}", Paths.get(filePath).toAbsolutePath());
                throw new Exception("File not found: " + Paths.get(filePath).toAbsolutePath());
            }

            SecretKey key = ImageEncryptionUtil.retrieveStoredKey();
            log.debug("Using key for decryption: {}", Arrays.toString(key.getEncoded()));

            byte[] encryptedData = Files.readAllBytes(Paths.get(filePath));
            log.debug("Encrypted data length: {}", encryptedData.length);

            byte[] decryptedData = ImageEncryptionUtil.decrypt(encryptedData, key);
            String base64Image = new String(decryptedData, StandardCharsets.UTF_8);
            log.info("Decrypted Base64 Image Length: {}", base64Image.length());

            byte[] imageBytes = Base64.getDecoder().decode(base64Image);
            log.info("Decoded Image Bytes Length: {}", imageBytes.length);

            return imageBytes;
        } catch (Exception e) {
            log.error("Error decoding and decrypting image: {}", e.getMessage());
            throw new Exception("Error decoding and decrypting image", e);
        }
    }

    public String encodeFileToBase64(String filePath) {
        if (filePath == null || filePath.isEmpty()) {
            return null;
        }

        try {
            Path path = Paths.get(filePath);
            if (!Files.exists(path)) {
                System.err.println("File not found: " + path.toAbsolutePath());
                return null;
            }

            byte[] fileBytes = Files.readAllBytes(path);


            return Base64.getEncoder().encodeToString(fileBytes);
        } catch (IOException e) {
            e.printStackTrace();
            throw new RuntimeException("Failed to read or encode file: " + filePath, e);
        }
    }

    public byte[] loadAndDecryptImage(String fileName) throws Exception {
        SecretKey key = ImageEncryptionUtil.retrieveStoredKey();
        Path path = Paths.get(uploadPath + fileName);

        if (!Files.exists(path)) {
            throw new FileNotFoundException("Image file not found: " + fileName);
        }

        byte[] encryptedData = Files.readAllBytes(path);
        return ImageEncryptionUtil.decrypt(encryptedData, key);
    }


    public String getDecryptedImageAsBase64(String fileName) throws Exception {
        try {
            byte[] imageData = loadAndDecryptImage(fileName);
            return Base64.getEncoder().encodeToString(imageData);
        } catch (Exception e) {
            log.warn("Decryption failed for file: {}. Falling back to base64 read. Error: {}", fileName, e.getMessage());
            return encodeFileToBase64(uploadPath + fileName);
        }
    }


    public String encodeFileToBase64WithStreaming(String filePath) {
        if (filePath == null || filePath.isEmpty()) {
            return null;
        }

        Path path = Paths.get(filePath);
        if (!Files.exists(path)) {
            System.err.println("File not found at path: " + path.toAbsolutePath());
            return null;
        }

        try (FileInputStream fileInputStream = new FileInputStream(filePath);
             ByteArrayOutputStream byteArrayOutputStream = new ByteArrayOutputStream();
             BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(byteArrayOutputStream)) {

            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = fileInputStream.read(buffer)) != -1) {
                bufferedOutputStream.write(buffer, 0, bytesRead);
            }

            bufferedOutputStream.flush();
            byte[] fileBytes = byteArrayOutputStream.toByteArray();
            return Base64.getEncoder().encodeToString(fileBytes);

        } catch (IOException e) {
            e.printStackTrace();
            throw new RuntimeException("Failed to read or encode file: " + filePath, e);
        }
    }


}
