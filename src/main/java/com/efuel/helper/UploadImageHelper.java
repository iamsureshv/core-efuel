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

//	public String saveBase64Image(String base64Image) {
//		try {
//			base64Image = base64Image.replaceAll("[^A-Za-z0-9+/=]", "");
//
//			byte[] imageBytes = Base64.getDecoder().decode(base64Image);
//
//			File directory = new File(uploadPath);
//			if (!directory.exists()) directory.mkdirs();
//
//			String fileName = UUID.randomUUID().toString() + ".png";
//			Path filePath = Paths.get(uploadPath, fileName);
//			Files.write(filePath, imageBytes);
//
//			return fileName;
//		} catch (IOException e) {
//			throw new RuntimeException("Failed to store base64 image: " + e.getMessage());
//		}
//	}

//	public String saveBase64Image(String base64Image) {
//		try {
//			String extension = "png"; // default extension
//
//			// Check if FE sent data URI (data:image/png;base64,...)
//			if (base64Image.startsWith("data:image/")) {
//				// Extract extension and actual base64
//				int slashIndex = base64Image.indexOf('/');
//				int semicolonIndex = base64Image.indexOf(';');
//				if (slashIndex > 0 && semicolonIndex > slashIndex) {
//					extension = base64Image.substring(slashIndex + 1, semicolonIndex);
//				}
//				base64Image = base64Image.substring(base64Image.indexOf(",") + 1);
//			}
//
//			// Clean any non-base64 characters
//			base64Image = base64Image.replaceAll("[^A-Za-z0-9+/=]", "");
//			byte[] imageBytes = Base64.getDecoder().decode(base64Image);
//
//			// Detect image type from bytes if raw base64
//			if (imageBytes.length >= 4) {
//				if (imageBytes[0] == (byte) 0xFF && imageBytes[1] == (byte) 0xD8) {
//					extension = "jpg";
//				} else if (imageBytes[0] == (byte) 0x89 && imageBytes[1] == (byte) 0x50) {
//					extension = "png";
//				} else if (imageBytes[0] == (byte) 0x47 && imageBytes[1] == (byte) 0x49) {
//					extension = "gif";
//				}
//			}
//
//			// Create upload directory if not exists
//			File directory = new File(uploadPath);
//			if (!directory.exists()) directory.mkdirs();
//
//			// Generate unique filename
//			String fileName = UUID.randomUUID().toString() + "." + extension;
//			Path filePath = Paths.get(uploadPath, fileName);
//			Files.write(filePath, imageBytes);
//
//			return fileName;
//
//		} catch (IOException e) {
//			throw new RuntimeException("Failed to store base64 image: " + e.getMessage(), e);
//		}
//	}


	public String saveBase64Image(String base64Data) {
		try {
			String extension = "bin"; // default fallback extension

			// If FE sends data URI (like data:image/png;base64,...)
			if (base64Data.startsWith("data:")) {
				int slashIndex = base64Data.indexOf('/');
				int semicolonIndex = base64Data.indexOf(';');
				if (slashIndex > 0 && semicolonIndex > slashIndex) {
					extension = base64Data.substring(slashIndex + 1, semicolonIndex);
				}
				base64Data = base64Data.substring(base64Data.indexOf(",") + 1);
			}

			// Clean and decode base64
			base64Data = base64Data.replaceAll("[^A-Za-z0-9+/=]", "");
			byte[] fileBytes = Base64.getDecoder().decode(base64Data);

			// Detect common file types from magic numbers
			if (fileBytes.length >= 4) {
				if (fileBytes[0] == (byte) 0xFF && fileBytes[1] == (byte) 0xD8) {
					extension = "jpg";
				} else if (fileBytes[0] == (byte) 0x89 && fileBytes[1] == (byte) 0x50) {
					extension = "png";
				} else if (fileBytes[0] == (byte) 0x47 && fileBytes[1] == (byte) 0x49) {
					extension = "gif";
				} else if (fileBytes[0] == (byte) 0x25 && fileBytes[1] == (byte) 0x50) {
					extension = "pdf";
				} else if (fileBytes[0] == (byte) 0x50 && fileBytes[1] == (byte) 0x4B) {
					extension = "zip"; // includes docx, xlsx, etc.
				}
			}

			// Optionally: restrict only to allowed types
			List<String> allowedTypes = List.of("jpg","jpeg","png","gif","pdf");
			if (!allowedTypes.contains(extension.toLowerCase())) {
				throw new RuntimeException("Unsupported file type: " + extension);
			}

			// Create upload directory if not exists
			File directory = new File(uploadPath);
			if (!directory.exists()) directory.mkdirs();

			// Generate unique filename
			String fileName = UUID.randomUUID().toString() + "." + extension;
			Path filePath = Paths.get(uploadPath, fileName);
			Files.write(filePath, fileBytes);

			return fileName;

		} catch (IOException e) {
			throw new RuntimeException("Failed to store base64 file: " + e.getMessage(), e);
		}
	}


}