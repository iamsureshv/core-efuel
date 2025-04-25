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
				System.out.println("✅ Created directory: " + dirPath.toAbsolutePath());
			} else {
				System.out.println("✔️ Directory already exists: " + dirPath.toAbsolutePath());
			}
		} catch (IOException e) {
			System.err.println("❌ Failed to create directory: " + path + " - " + e.getMessage());
		}
	}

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
				String base64Image = Base64.getEncoder().encodeToString(fileData);
				log.info("Base64 Encoded Image: {}", base64Image);
				byte[] encryptedData = ImageEncryptionUtil.encrypt(base64Image.getBytes(StandardCharsets.UTF_8), key);
				log.info("Encrypted Data Length: {}", encryptedData.length);

				Files.write(path, encryptedData);

				log.info("Encoded and encrypted data for file: {}", file.getOriginalFilename());
				uploadedFileNames.add(fileName);

			} catch (Exception e) {
				log.error("Error encoding and encrypting image for file: {}", file.getOriginalFilename(), e);
				failedFileNames.add(file.getOriginalFilename());
			}
		}
		if (uploadedFileNames.isEmpty()) {
			return new MultipleImageResponse(EfuelConstants.ERROR,
					"Image upload failed for the following files: " + String.join(", ", failedFileNames),
					Collections.emptyList());
		}

		return new MultipleImageResponse(EfuelConstants.SUCCESS, "Image upload successful", uploadedFileNames);
	}

}