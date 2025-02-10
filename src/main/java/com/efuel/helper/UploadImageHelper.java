package com.efuel.helper;

import com.efuel.constants.EfuelConstants;
import com.efuel.response.MultipleImageResponse;
import com.efuel.util.ImageEncryptionUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.multipart.MultipartFile;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;
@Slf4j
@Component
public class UploadImageHelper {

    @Value("${shift.upload.path}")
    private String uploadPath;

    public MultipleImageResponse uploadImages(List<MultipartFile> pictures) throws Exception {
        List<String> uploadedFileNames = new ArrayList<>();
        List<String> failedFileNames = new ArrayList<>();

        if (pictures == null || pictures.isEmpty()) {
            return new MultipleImageResponse(EfuelConstants.ERROR, "No files provided", Collections.emptyList());
        }

        SecretKey key = ImageEncryptionUtil.retrieveStoredKey();
        log.info("Using key for encryption: {}", Arrays.toString(key.getEncoded()));

        for (MultipartFile file : pictures) {
            if (file == null || file.isEmpty()) {
                failedFileNames.add(file.getOriginalFilename());
                continue;
            }

            String fileName = System.currentTimeMillis() + "_" + file.getOriginalFilename();
            Path path = Paths.get(uploadPath + fileName);

            byte[] fileData = file.getBytes();

            try {
                // Encoding the image to Base64
                String base64Image = Base64.getEncoder().encodeToString(fileData);
                log.info("Base64 Encoded Image: {}", base64Image);

                // Encrypting the image
                byte[] encryptedData = ImageEncryptionUtil.encrypt(base64Image.getBytes(StandardCharsets.UTF_8), key);
                log.info("Encrypted Data Length: {}", encryptedData.length);

                // Writing the encrypted image to the disk
                Files.write(path, encryptedData);

                log.info("Encoded and encrypted data for file: {}", file.getOriginalFilename());
                uploadedFileNames.add(fileName);

            } catch (Exception e) {
                log.error("Error encoding and encrypting image for file: {}", file.getOriginalFilename(), e);
                failedFileNames.add(file.getOriginalFilename());
            }
        }

        // If no files were successfully uploaded
        if (uploadedFileNames.isEmpty()) {
            return new MultipleImageResponse(EfuelConstants.ERROR, "Image upload failed for the following files: " + String.join(", ", failedFileNames), Collections.emptyList());
        }

        return new MultipleImageResponse(EfuelConstants.SUCCESS, "Image upload successful", uploadedFileNames);
    }
}
