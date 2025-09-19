package com.efuel.helper;

import com.efuel.constants.EfuelConstants;
import com.efuel.response.MultipleImageResponse;
import com.efuel.util.ImageEncryptionUtil;

import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import javax.crypto.SecretKey;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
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

	@Value("${upload.user.profile.path}")
	private String userProfilePath;

	@Value("${upload.efuel.file.path}")
	private String efuelFilePath;

	@Value("${upload.invoices.path}")
	private String invoicesPath;

	@Value("${upload.grn.file.path}")
	private String grnFilePath;

	@PostConstruct
	public void initUploadDirectories() {
		createDirectoryIfNotExists(uploadPath);
		createDirectoryIfNotExists(userProfilePath);
		createDirectoryIfNotExists(efuelFilePath);
		createDirectoryIfNotExists(invoicesPath);
		createDirectoryIfNotExists(grnFilePath);
	}

	private void createDirectoryIfNotExists(String path) {
		try {
			Path dirPath = Paths.get(path.trim());
			if (!Files.exists(dirPath)) {
				Files.createDirectories(dirPath);
				System.out.println("Created directory: " + dirPath.toAbsolutePath());
			} else {
				System.out.println("✔ Directory already exists: " + dirPath.toAbsolutePath());
			}
		} catch (IOException e) {
			System.err.println(" Failed to create directory: " + path + " - " + e.getMessage());
		}
	}

    public MultipleImageResponse uploadImages(List<MultipartFile> pictures) throws Exception {
        List<String> uploadedFileNames = new ArrayList<>();
        List<String> failedFileNames = new ArrayList<>();

        if (pictures == null || pictures.isEmpty()) {
            return new MultipleImageResponse(EfuelConstants.ERROR, "No files provided", Collections.emptyList());
        }

        for (MultipartFile file : pictures) {
            if (file == null || file.isEmpty()) {
                failedFileNames.add(file != null ? file.getOriginalFilename() : "Unknown file");
                continue;
            }

            String fileName = System.currentTimeMillis() + "_"+file.getOriginalFilename();
            // Optional: sanitize file name
            // fileName = fileName.replaceAll("[^a-zA-Z0-9.\\-]", "_");

            // Ensure upload directory exists
            if (!uploadPath.endsWith(File.separator)) {
                uploadPath += File.separator;
            }

            File directory = new File(uploadPath);
            if (!directory.exists()) {
                boolean created = directory.mkdirs();
                if (created) {
                    log.info("Directory created at: {}", uploadPath);
                } else {
                    log.error("Failed to create directory at: {}", uploadPath);
                }
            }

            Path path = Paths.get(uploadPath + fileName);
            byte[] fileData = file.getBytes();

            try {
                // ✅ Save file in original (non-encrypted) format
                Files.write(path, fileData);

                log.info("File saved successfully: {}", fileName);
                uploadedFileNames.add(fileName);

            } catch (Exception e) {
                log.error("Error saving file: {}, error: {}", fileName, e.getMessage(), e);
                failedFileNames.add(fileName);
            }
        }

        if (uploadedFileNames.isEmpty()) {
            String failedFilesMessage = "Image upload failed for the following files: " + String.join(", ", failedFileNames);
            return new MultipleImageResponse(EfuelConstants.ERROR, failedFilesMessage, Collections.emptyList());
        }

        return new MultipleImageResponse(EfuelConstants.SUCCESS, "Image upload successful", uploadedFileNames);
    }



    public String uploadVideo(MultipartFile videoFile) throws Exception {
		if (videoFile == null || videoFile.isEmpty()) {
			throw new IllegalArgumentException("Video file is empty or null.");
		}

		String fileName = System.currentTimeMillis() + "_" + videoFile.getOriginalFilename();
		Path path = Paths.get(uploadPath + fileName);

		try (var inputStream = videoFile.getInputStream()) {
			Files.copy(inputStream, path);
			log.info("Saved video file (using stream): {}", fileName);
			return fileName;
		} catch (Exception e) {
			log.error("Error saving video file: {}", videoFile.getOriginalFilename(), e);
			throw new RuntimeException("Failed to save video");
		}
	}
}