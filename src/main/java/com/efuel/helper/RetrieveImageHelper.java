package com.efuel.helper;

import com.efuel.util.ImageEncryptionUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.io.File;
import java.io.IOException;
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
    private String imagePath;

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
                System.err.println("File not found at path: " + path.toAbsolutePath());
                return null;
            }

            byte[] imageBytes = Files.readAllBytes(path);
            return Base64.getEncoder().encodeToString(imageBytes);
        } catch (IOException e) {
            e.printStackTrace();
            throw new RuntimeException("Failed to read or encode file: " + filePath, e);
        }
    }


}
