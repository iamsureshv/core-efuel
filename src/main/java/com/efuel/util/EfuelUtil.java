/**
 *
 */
package com.efuel.util;

import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.IOException;
import java.lang.reflect.Field;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.SecureRandom;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

import javax.imageio.ImageIO;

import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellType;
import org.apache.tomcat.util.codec.binary.Base64;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.core.io.FileSystemResource;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.ResourceAccessException;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.util.UriComponentsBuilder;

import com.fasterxml.jackson.databind.ObjectMapper;

import lombok.extern.slf4j.Slf4j;

/**
 * @author Ksnalabs
 *
 */
@Slf4j
@Component
public class EfuelUtil {
    @Autowired
    private AmazonClientFileStorageS3Service amazonClientFileStorage;
    @Value("${upload.invoices.path}")
    private String uploadInvoicesPath;

    @Value("${upload.grn.file.path}")
    private String localFileUpload;

    public static File checkOrCreateDirectory(String directoryPath) {
        File directory = new File(directoryPath);
        if (!directory.exists()) {
            directory.mkdirs();
        }
        return directory;
    }

    public static String saveImageFiles(List<MultipartFile> files, String uploadFilePath) throws IOException {
        String savedFileName = null;
        try {
            if (files != null && !files.isEmpty() && files.size() > 0) {
                MultipartFile pictureFile = files.get(0);
                if (!pictureFile.isEmpty()) {
                    File directory = checkOrCreateDirectory(uploadFilePath);
                    savedFileName = saveFiles(directory, pictureFile);
                } else {
                    return "Error: No Image file provided";
                }
            } else {
                return "Error: No Image file provided";
            }
        } catch (Exception e) {
            log.error(e.getMessage());
        }
        return savedFileName;
    }

    public String removeImageFiles(List<MultipartFile> files, String uploadFilePath, String fileName)
            throws IOException {
        String savedFileName = null;
        try {
            if (files != null && !files.isEmpty() && files.size() > 0) {
                MultipartFile pictureFile = files.get(0);

                if (!pictureFile.isEmpty() && fileName != null) {
                    File existingImage = new File(
                            uploadFilePath.concat(String.valueOf(File.separatorChar).concat(fileName)));
                    if (existingImage.exists() && existingImage.isFile()) {
                        existingImage.delete();
                    }

                } else {
                    return "Error: No Image file provided";
                }
            } else {
                return "Error: No Image file provided";
            }
        } catch (Exception e) {
            log.error(e.getMessage());
        }
        return savedFileName;
    }

    public void removeImageForDeleteOperation(String uploadFilePath, String fileName) throws IOException {
        try {

            if (fileName != null) {
                File existingImage = new File(
                        uploadFilePath.concat(String.valueOf(File.separatorChar).concat(fileName)));
                if (existingImage.exists() && existingImage.isFile()) {
                    existingImage.delete();
                }
            } else {
                log.error("Error: Not able to remove the file from disk with file name {}",
                        uploadFilePath.concat(String.valueOf(File.separatorChar).concat(fileName)));
            }
        } catch (Exception e) {
            log.error(e.getMessage());
        }
    }

    public static String saveFiles(File directory, MultipartFile uploadedFile) throws IOException {

        if (uploadedFile != null && directory.isDirectory() && directory.exists()) {
            LocalDateTime now = LocalDateTime.now();
            DateTimeFormatter dtf = DateTimeFormatter.ofPattern("yyyy_MM_dd_HH_mm_ss");
            String fileName = Objects.requireNonNull(uploadedFile.getOriginalFilename()).replace(" ", "");
            fileName = dtf.format(now) + "_" + fileName;

            byte[] bytes = uploadedFile.getBytes();
            Path path = Paths
                    .get(directory.getAbsolutePath().concat(String.valueOf(File.separatorChar).concat(fileName)));
            Files.write(path, bytes);
            log.info("Image file uploaded to disk successfully in path {}", path);
            return fileName;
        }
        return null;
    }

    // Used to view images only
    public static byte[] findDecodedImage(File directory, String fileName) throws IOException {
        String actualfile = directory.getAbsolutePath().concat(String.valueOf(File.separatorChar)).concat(fileName);
        String fileTypeSplitValue[] = fileName.split(".");
        String fileType = "jpg";

        if (fileTypeSplitValue.length >= 2) {
            fileType = fileTypeSplitValue[1];
        }

        File imageFile = new File(actualfile);
        BufferedImage bufferedImage = ImageIO.read(imageFile);

        byte[] bytes = toByteArray(bufferedImage, fileType);

        String bytesBase64 = Base64.encodeBase64String(bytes);

        byte[] bytesFromDecode = Base64.decodeBase64(bytesBase64);
        return bytesFromDecode;
    }

    public static byte[] toByteArray(BufferedImage bi, String format) throws IOException {

        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        ImageIO.write(bi, format, baos);
        byte[] bytes = baos.toByteArray();
        return bytes;

    }

    public static String changeCurrentTimeToDateFromGmtToIST() {
        return dateToISTConvertedDate(new Date());
    }

    public static Date getDateFromStringDate(String expiryDate) {
        if (expiryDate != null && expiryDate.length() > 0) {
            ZoneId defaultZoneId = ZoneId.systemDefault();
            LocalDate localDate = LocalDate.parse(expiryDate);
            return Date.from(localDate.atStartOfDay(defaultZoneId).toInstant());
        }
        return new Date();
    }

    public static String getTodaysDate() {
        LocalDateTime now = LocalDateTime.now();
        ZoneId istZone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime istDateTime = now.atZone(istZone);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
        return istDateTime.format(formatter);
    }

    public static String getTodaysDateWithoutTime() {
        LocalDateTime now = LocalDateTime.now();
        ZoneId istZone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime istDateTime = now.atZone(istZone);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        return istDateTime.format(formatter);
    }

    public static String dateToISTConvertedDate(Date date) {
        LocalDateTime localDate = Instant.ofEpochMilli(date.getTime()).atZone(ZoneId.of("Asia/Kolkata"))
                .toLocalDateTime();
        ZoneId istZone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime istDateTime = localDate.atZone(istZone);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        return istDateTime.format(formatter);
    }

    public static String dateStringToISTConvertedDate(String dateString) {
        SimpleDateFormat dateFormat = new SimpleDateFormat("dd-MM-yyyy");
        LocalDateTime localDate;
        try {
            localDate = Instant.ofEpochMilli(dateFormat.parse(dateString).getTime()).atZone(ZoneId.of("Asia/Kolkata"))
                    .toLocalDateTime();
            ZoneId istZone = ZoneId.of("Asia/Kolkata");
            ZonedDateTime istDateTime = localDate.atZone(istZone);
            DateTimeFormatter dateTimeFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            return istDateTime.format(dateTimeFormatter);
        } catch (ParseException e) {
            e.printStackTrace();
        }
        return dateString;
    }

    public static LocalDate getDateString(String dateInString) {
        Instant inputDateInstant = Instant.parse(dateInString);
        ZoneId.of("Asia/Kolkata");
        LocalDateTime l = LocalDateTime.ofInstant(inputDateInstant, ZoneId.of("Asia/Kolkata"));
        return l.toLocalDate();
    }

    public static String getTodaysDateWithDifferentFormat() {
        LocalDateTime now = LocalDateTime.now();
        ZoneId istZone = ZoneId.of("Asia/Kolkata");
        ZonedDateTime istDateTime = now.atZone(istZone);
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd HH-mm-ss");
        return istDateTime.format(formatter);
    }
    public static LocalDateTime changeCurrentTimeToLocalDateTimeFromGmtToIST() {
        LocalDateTime gmtTime = LocalDateTime.now(ZoneOffset.UTC);
        ZoneId istZone = ZoneId.of("Asia/Kolkata");
        LocalDateTime istTime = gmtTime.atZone(ZoneOffset.UTC).withZoneSameInstant(istZone).toLocalDateTime();

        return istTime;
    }

    public static String changeCurrentTimeToLocalDateFromGmtToISTInString() {
        LocalDateTime gmtTime = LocalDateTime.now(ZoneOffset.UTC);
        ZoneId istZone = ZoneId.of("Asia/Kolkata");
        LocalDateTime istTime = gmtTime.atZone(ZoneOffset.UTC).withZoneSameInstant(istZone).toLocalDateTime();

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        return istTime.format(formatter);
    }




    public static <T> T convertToJson(String jsonString, Class<T> cls) {
        try {
            ObjectMapper objectMapper = new ObjectMapper();
            return objectMapper.readValue(jsonString, cls);
        } catch (IOException err) {
            err.printStackTrace();
            return null;
        }
    }

//    public static Map<String, Object> buildMonthDateList(Set<String> dates) {
//        // Formatters
//        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
//        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//
//        // Parse dates into LocalDate
//        List<LocalDate> parsedDates = dates.stream()
//                .map(dateStr -> LocalDateTime.parse(dateStr, inputFormatter).toLocalDate())
//                .sorted()
//                .toList();
//
//        if (parsedDates.isEmpty()) {
//            return Map.of("months", Collections.emptyList());
//        }
//
//        // Group by Month-Year, but use SET to remove duplicates
//        Map<String, Set<LocalDate>> grouped = parsedDates.stream()
//                .collect(Collectors.groupingBy(
//                        d -> d.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + d.getYear(),
//                        LinkedHashMap::new,
//                        Collectors.toCollection(TreeSet::new) // TreeSet keeps unique + sorted
//                ));
//
//        // Build list of months with date_list
//        List<Map<String, Object>> monthsList = new ArrayList<>();
//        for (Map.Entry<String, Set<LocalDate>> entry : grouped.entrySet()) {
//            Map<String, Object> monthData = new HashMap<>();
//            monthData.put("month", entry.getKey());
//
//            List<Map<String, String>> dateList = entry.getValue().stream()
//                    .map(d -> Map.of("date", d.format(outputFormatter)))
//                    .toList();
//
//            monthData.put("date_list", dateList);
//            monthsList.add(monthData);
//        }
//
//        return Map.of("months", monthsList);
//    }

//    public static Map<String, Object> buildMonthDateList(Set<String> dates) {
//        // Formatters
//        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
//        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//
//        // Parse dates into LocalDate
//        List<LocalDate> parsedDates = dates.stream()
//                .map(dateStr -> LocalDateTime.parse(dateStr, inputFormatter).toLocalDate())
//                .sorted()
//                .toList();
//
//        if (parsedDates.isEmpty()) {
//            return Map.of("months", Collections.emptyList());
//        }
//
//        // Group by Month-Year, but use SET to remove duplicates
//        Map<String, Set<LocalDate>> grouped = parsedDates.stream()
//                .collect(Collectors.groupingBy(
//                        d -> d.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + d.getYear(),
//                        HashMap::new,
//                        Collectors.toCollection(TreeSet::new) // TreeSet keeps unique + sorted
//                ));
//
//        // ✅ Sort months in descending order (Year then Month)
//        List<Map.Entry<String, Set<LocalDate>>> sortedMonths = grouped.entrySet().stream()
//                .sorted((e1, e2) -> {
//                    // Parse back year + month for comparison
//                    String[] p1 = e1.getKey().split("-");
//                    String[] p2 = e2.getKey().split("-");
//                    int year1 = Integer.parseInt(p1[1]);
//                    int year2 = Integer.parseInt(p2[1]);
//
//                    if (year1 != year2) {
//                        return Integer.compare(year2, year1); // Desc year
//                    }
//
//                    // Month descending
//                    Month m1 = Month.valueOf(p1[0].toUpperCase(Locale.ENGLISH));
//                    Month m2 = Month.valueOf(p2[0].toUpperCase(Locale.ENGLISH));
//                    return Integer.compare(m2.getValue(), m1.getValue());
//                })
//                .toList();
//
//        // Build list of months with date_list
//        List<Map<String, Object>> monthsList = new ArrayList<>();
//        for (Map.Entry<String, Set<LocalDate>> entry : sortedMonths) {
//            Map<String, Object> monthData = new HashMap<>();
//            monthData.put("month", entry.getKey());
//
//            List<Map<String, String>> dateList = entry.getValue().stream()
//                    .map(d -> Map.of("date", d.format(outputFormatter)))
//                    .toList();
//
//            monthData.put("date_list", dateList);
//            monthsList.add(monthData);
//        }
//
//        return Map.of("months", monthsList);
//    }

    public static Map<String, Object> buildMonthDateList(Set<String> dates) {
        DateTimeFormatter formatterWithTime = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        DateTimeFormatter formatterWithoutTime = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        List<LocalDate> parsedDates = dates.stream()
                .filter(Objects::nonNull)
                .map(dateStr -> {
                    try {
                        // Try with time
                        return LocalDateTime.parse(dateStr, formatterWithTime).toLocalDate();
                    } catch (Exception e1) {
                        try {
                            // Try without time
                            return LocalDate.parse(dateStr, formatterWithoutTime);
                        } catch (Exception e2) {
                            System.err.println("⚠️ Skipping invalid date: " + dateStr);
                            return null;
                        }
                    }
                })
                .filter(Objects::nonNull)
                .sorted()
                .toList();

        if (parsedDates.isEmpty()) {
            return Map.of("months", Collections.emptyList());
        }

        // Group by Month-Year
        Map<String, Set<LocalDate>> grouped = parsedDates.stream()
                .collect(Collectors.groupingBy(
                        d -> d.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + d.getYear(),
                        HashMap::new,
                        Collectors.toCollection(TreeSet::new)
                ));

        // Sort months descending
        List<Map.Entry<String, Set<LocalDate>>> sortedMonths = grouped.entrySet().stream()
                .sorted((e1, e2) -> {
                    String[] p1 = e1.getKey().split("-");
                    String[] p2 = e2.getKey().split("-");
                    int year1 = Integer.parseInt(p1[1]);
                    int year2 = Integer.parseInt(p2[1]);

                    if (year1 != year2) return Integer.compare(year2, year1);

                    Month m1 = Month.valueOf(p1[0].toUpperCase(Locale.ENGLISH));
                    Month m2 = Month.valueOf(p2[0].toUpperCase(Locale.ENGLISH));
                    return Integer.compare(m2.getValue(), m1.getValue());
                })
                .toList();

        // Build response
        List<Map<String, Object>> monthsList = new ArrayList<>();
        for (Map.Entry<String, Set<LocalDate>> entry : sortedMonths) {
            Map<String, Object> monthData = new HashMap<>();
            monthData.put("month", entry.getKey());

            List<Map<String, String>> dateList = entry.getValue().stream()
                    .map(d -> Map.of("date", d.format(outputFormatter)))
                    .toList();

            monthData.put("date_list", dateList);
            monthsList.add(monthData);
        }

        return Map.of("months", monthsList);
    }







    public static Map<String, Object> buildMonthDateListSlashPattern(Set<String> dates) {
        // Formatter based on your actual input/output format
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        // Parse and sort dates
        Set<LocalDate> sortedDates = dates.stream()
                .map(dateStr -> LocalDate.parse(dateStr, formatter))
                .sorted()
                .collect(Collectors.toCollection(LinkedHashSet::new));

        // Handle empty input
        if (sortedDates.isEmpty()) {
            return Collections.emptyMap();
        }

        // Get month and year from first date
        LocalDate referenceDate = sortedDates.iterator().next();
        String monthYear = referenceDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH)
                + "-" + referenceDate.getYear();

        // Build date_list
        List<Map<String, String>> dateList = sortedDates.stream()
                .map(d -> {
                    Map<String, String> map = new HashMap<>();
                    map.put("date", d.format(formatter)); // Output stays as dd/MM/yyyy
                    return map;
                })
                .collect(Collectors.toList());

        // Final response
        Map<String, Object> response = new HashMap<>();
        response.put("month", monthYear);
        response.put("date_list", dateList);

        return response;
    }


    /**
     * Deletes an image file from the file system based on the provided file path.
     */
    public static void deleteImageFromFileSystem(String fullImagePath) {
        try {
            File file = new File(fullImagePath);
            if (file.exists()) {
                if (!file.delete()) {
                    log.warn("Failed to delete existing image file: {}", fullImagePath);
                } else {
                    log.info("Successfully deleted existing image file: {}", fullImagePath);
                }
            }
        } catch (Exception ex) {
            log.error("Error deleting file: {}", ex.getMessage(), ex);
        }
    }


    public static String getMonthNameFromDate(String date) {
        // Assumes date is in "dd-MM-yyyy" format
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        LocalDate localDate = LocalDate.parse(date, formatter);
       // return localDate.getMonth().name().substring(0, 1) + localDate.getMonth().name().substring(1).toLowerCase();
        return localDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH);
    }

    public static YearMonth parseMonthYear(String monthYear) {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy", Locale.ENGLISH);
        return YearMonth.parse(monthYear, formatter);
    }


    public static String generateNumericOTP() {
        SecureRandom random = new SecureRandom();
        StringBuilder otp = new StringBuilder();

        for (int i = 0; i < 4; i++) {
            int digit = random.nextInt(10); // 0 to 9
            otp.append(digit);
        }
        return otp.toString();
    }


    public static String getStringCellValue(Cell cell) {
        if (cell == null) return null;
        cell.setCellType(CellType.STRING);
        return cell.getStringCellValue().trim();
    }

    public static Double getNumericCellValue(Cell cell) {
        if (cell == null) return null;
        if (cell.getCellType() == CellType.NUMERIC) return cell.getNumericCellValue();
        if (cell.getCellType() == CellType.STRING && !cell.getStringCellValue().isEmpty())
            return Double.valueOf(cell.getStringCellValue().trim());
        return null;
    }




}
