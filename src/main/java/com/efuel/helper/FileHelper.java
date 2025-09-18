package com.efuel.helper;

import org.apache.commons.codec.binary.Base64;

import javax.imageio.ImageIO;
import java.awt.image.BufferedImage;
import java.io.*;

public class FileHelper {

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
}
