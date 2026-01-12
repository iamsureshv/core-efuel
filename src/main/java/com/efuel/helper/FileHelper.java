package com.efuel.helper;

import org.apache.commons.codec.binary.Base64;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Component;
import org.springframework.stereotype.Service;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

@Component
public class FileHelper {

    @Value("${shift.upload.path}")
    private String uploadPath;

    public static byte[] findDecodedImage(File directory, String fileName, boolean isEncodedString) throws IOException {
        String actualFile = directory.getAbsolutePath() + File.separator + fileName;
        String fileType = "jpg";
        File imageFile = new File(actualFile);

        if (isEncodedString) {
            try (BufferedReader bfro = new BufferedReader(new FileReader(imageFile))) {
                StringBuilder stringBuffer = new StringBuilder(1000);
                String st;
                while ((st = bfro.readLine()) != null) {
                    stringBuffer.append(st);
                }
                String encodedData = stringBuffer.toString();
                if (encodedData.length() > 0) {
                    if (encodedData.contains(".pdf")) encodedData = encodedData.replace(".pdf", "");
                    if (encodedData.contains(".jpg")) encodedData = encodedData.replace(".jpg", "");
                    if (encodedData.contains(".jpeg")) encodedData = encodedData.replace(".jpeg", "");
                    if (encodedData.contains(".png")) encodedData = encodedData.replace(".png", "");
                }
                return Base64.decodeBase64(encodedData);
            } catch (Exception e) {
                e.printStackTrace();
                return null;
            }
        } else {
            BufferedImage bufferedImage = ImageIO.read(imageFile);
            return toByteArray(bufferedImage, fileType);
        }
    }

    private static byte[] toByteArray(BufferedImage bi, String format) throws IOException {
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(bi, format, baos);
        return baos.toByteArray();
    }



    private String resolveFolderPath(String folderName) {
        return switch (folderName.toLowerCase()) {
            case "pictures" -> uploadPath;
            default -> throw new IllegalArgumentException("Invalid folder name: " + folderName);
        };
    }

    public Resource fetchImage(String folderName, String fileName) {
        if (folderName == null || folderName.isBlank() || fileName == null || fileName.isBlank()) {
            throw new IllegalArgumentException("Folder name and file name must be provided.");
        }

        String folderPath = resolveFolderPath(folderName);

        File file = new File(folderPath, fileName);
        if (!file.exists()) {
            throw new RuntimeException("File not found: " + file.getAbsolutePath());
        }

        return new FileSystemResource(file);
    }


    public byte[] getFileAsBytes(String fileName, String baseDirectory) throws IOException {
        if (fileName == null || fileName.isBlank()) {
            throw new IllegalArgumentException("File name cannot be null or empty.");
        }
        if (baseDirectory == null || baseDirectory.isBlank()) {
            throw new IllegalArgumentException("Base directory cannot be null or empty.");
        }

        // Normalize the path and prevent directory traversal attacks
        Path filePath = Paths.get(baseDirectory).resolve(fileName).normalize();

        // Check if file exists
        if (!Files.exists(filePath)) {
            throw new IOException("File not found: " + filePath);
        }

        // Read file bytes
        return Files.readAllBytes(filePath);
    }
}
