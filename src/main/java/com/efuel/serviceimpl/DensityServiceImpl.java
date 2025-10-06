package com.efuel.serviceimpl;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;
import com.efuel.input.*;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.util.CollectionUtils;
import org.springframework.web.multipart.MultipartFile;
import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.model.DensityDetails;
import com.efuel.model.PostDecantationCheck;
import com.efuel.model.PreDecantationDensityCheck;
import com.efuel.model.ReceiptDetails;
import com.efuel.model.TankerDetails;
import com.efuel.model.User;
import com.efuel.repository.DensityDetailsRepository;
import com.efuel.repository.PostDecantationDensityCheckRepository;
import com.efuel.repository.PreDecantationDensityCheckRepository;
import com.efuel.repository.ReceiptDetailsRepository;
import com.efuel.repository.TankerDetailsRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.DensityDetailsResponse;
import com.efuel.response.MultipleImageResponse;
import com.efuel.response.PostDecantationCheckResponse;
import com.efuel.response.PreDecantationDensityCheckResponse;
import com.efuel.response.ReceiptDetailsResponse;
import com.efuel.response.TankerDetailsResponse;
import com.efuel.service.DensityService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;

@Slf4j
@Service
@RequiredArgsConstructor
public class DensityServiceImpl implements DensityService {

	@Value("${shift.upload.path}")
	private String imagePath;

	private final DensityDetailsRepository densityDetailsRepository;
	private final TankerDetailsRepository tankerDetailsRepository;
	private final ReceiptDetailsRepository receiptDetailsRepository;
	private final PreDecantationDensityCheckRepository preDecantationDensityCheckRepository;
	private final PostDecantationDensityCheckRepository postDecantationDensityCheckRepository;
	private final UserRepository userRepository;
	private final UploadImageHelper uploadImageHelper;

    @Override
    @Transactional
    public Map<String, Object> saveDensityDetails(List<DensityDetailsFullRequest> requests, List<MultipartFile> files) {
        if (requests == null) {
            throw new IllegalArgumentException("Requests must not be null.");
        }

        // 🔹 Group files by fuelType (based on filename prefix before "_")
        Map<String, List<MultipartFile>> filesGroupedByFuelType = (files == null ? Collections.<MultipartFile>emptyList() : files)
                .stream()
                .filter(f -> f != null && !f.isEmpty())
                .collect(Collectors.groupingBy(file -> {
                    String original = file.getOriginalFilename();
                    if (original == null || !original.contains("_")) {
                        throw new IllegalArgumentException("File name must contain fuelType as prefix, e.g., HSD_1.jpg");
                    }
                    return original.split("_")[0]; // fuelType before "_"
                }));

        for (DensityDetailsFullRequest request : requests) {
            String fuelType = request.getDensityDetailsRequest().getFuelType();
            String date = request.getDensityDetailsRequest().getDate();

            // ✅ Check if already exists
            Optional<DensityDetails> existing = densityDetailsRepository
                    .findByFuelTypeAndStoreDateAndPetrolPumpId(
                            fuelType,
                            date,
                            request.getDensityDetailsRequest().getPetrolpumpId()
                    );

            if (existing.isPresent()) {
                throw new IllegalArgumentException(
                        "Record with fuelType '" + fuelType + "' and date '" + date + "' already exists."
                );
            }

            // ✅ Create new density details
            DensityDetails densityDetails = new DensityDetails();

            // ✅ Upload images for this fuelType
            List<MultipartFile> requestFiles = filesGroupedByFuelType.getOrDefault(fuelType, Collections.emptyList());
            if (!requestFiles.isEmpty()) {
                try {
                    MultipleImageResponse res = uploadImageHelper.uploadImages(requestFiles);
                    String joinedFileNames = String.join(",", res.getFileNames());
                    densityDetails.setImage(joinedFileNames);
                } catch (Exception e) {
                    e.printStackTrace();
                    return Map.of(EfuelConstants.MESSAGE, "Image upload failed for fuelType " + fuelType);
                }
            }

            densityDetails.setFuelType(fuelType);
            densityDetails.setStoreDate(date);
            densityDetails.setUserId(request.getDensityDetailsRequest().getUserId());
            densityDetails.setRemark(request.getDensityDetailsRequest().getRemark());
            densityDetails.setPetrolPumpId(request.getDensityDetailsRequest().getPetrolpumpId());

            DensityDetails savedDensity = densityDetailsRepository.save(densityDetails);
            Integer densityId = savedDensity.getId();

            // 🔹 Save Tanker Details
            List<TankerDetails> tankerList = request.getTankerDetailsRequests().stream().map(tankerReq -> {
                TankerDetails tanker = new TankerDetails();
                tanker.setTankName(tankerReq.getTankName());
                tanker.setObservedDensity(tankerReq.getObservedDensity());
                tanker.setObservedTemp(tankerReq.getObservedTemp());
                tanker.setDensityAt15degCel(tankerReq.getDensityAt15degCel());
                tanker.setDensitydetailsId(String.valueOf(densityId));
                return tanker;
            }).collect(Collectors.toList());
            tankerDetailsRepository.saveAll(tankerList);

            // 🔹 Save Receipt Details
            ReciptDetailsreq receiptReq = request.getReciptDetailsReq();
            ReceiptDetails receipt = new ReceiptDetails();
            receipt.setReceiptQuantity(receiptReq.getReceiptQuantity());
            receipt.setChamber1(receiptReq.getChamber1());
            receipt.setChamber2(receiptReq.getChamber2());
            receipt.setChamber3(receiptReq.getChamber3());
            receipt.setChamber4(receiptReq.getChamber4());
            receipt.setDensity15DegCelPerChalan(receiptReq.getDensity15DegCelPerChalan());
            receipt.setDensityDetailsId(densityId);
            receiptDetailsRepository.save(receipt);

            // 🔹 Pre-Decantation Check
            PredecantationdensityReq preReq = request.getPredecantationdensityReq();
            PreDecantationDensityCheck preCheck = new PreDecantationDensityCheck();
            preCheck.setObservedDensity(preReq.getObservedDensity());
            preCheck.setObservedTempreture(preReq.getObservedTempreture());
            preCheck.setDensityAt15DegCel(preReq.getDensityAt15DegCel());
            preCheck.setDensityDetailsId(densityId);
            preDecantationDensityCheckRepository.save(preCheck);

            // 🔹 Post-Decantation Check
            PostDecantationDensityReq postReq = request.getPostDecantationDensityReq();
            PostDecantationCheck postCheck = new PostDecantationCheck();
            postCheck.setObservedDensity(postReq.getObservedDensity());
            postCheck.setObservedTempreture(postReq.getObservedTempreture());
            postCheck.setDensityAt15DegCel(postReq.getDensityAt15DegCel());
            postCheck.setDensityDetailsId(densityId);
            postDecantationDensityCheckRepository.save(postCheck);
        }

        return Map.of(EfuelConstants.MESSAGE, "Density details saved successfully.");
    }

    @Override
    @Transactional
    public String uploadDensityExcel(MultipartFile file) throws Exception {
        List<DensityDetailsFullRequest> densityRequests = new ArrayList<>();
        DataFormatter formatter = new DataFormatter();
        DateTimeFormatter dtf = DateTimeFormatter.ofPattern("dd/MM/yyyy"); // for parsing string dates

        try (XSSFWorkbook workbook = new XSSFWorkbook(file.getInputStream())) {
            XSSFSheet sheet = workbook.getSheet("DensityData");
            if (sheet == null) throw new RuntimeException("Sheet 'DensityData' not found");

            for (int i = 1; i <= sheet.getLastRowNum(); i++) { // skip header
                Row row = sheet.getRow(i);
                if (row == null) continue;

                String dateStr = formatter.formatCellValue(row.getCell(0)); // dd/MM/yyyy
//                LocalDate rowDate = LocalDate.parse(dateStr, dtf); // just parse, no filter
                String fuelType = formatter.formatCellValue(row.getCell(1));
                String email = formatter.formatCellValue(row.getCell(2));
                Integer petrolPumpId = (int) row.getCell(3).getNumericCellValue();
                String remark = formatter.formatCellValue(row.getCell(4));
                User user = userRepository.findByEmailId(email)
                        .orElseThrow(() -> new IllegalArgumentException("No user found with email: " + email));
                Integer userId = user.getId();

                // Tanker Details
                TankerDetailsRequest tanker = new TankerDetailsRequest();
                tanker.setTankName(formatter.formatCellValue(row.getCell(5)));
                tanker.setObservedDensity(formatter.formatCellValue(row.getCell(6)));
                tanker.setObservedTemp(formatter.formatCellValue(row.getCell(7)));
                tanker.setDensityAt15degCel(formatter.formatCellValue(row.getCell(8)));

                // Receipt Details
                ReciptDetailsreq receipt = new ReciptDetailsreq();
                receipt.setReceiptQuantity(row.getCell(9).getNumericCellValue());
                receipt.setChamber1(formatter.formatCellValue(row.getCell(10)));
                receipt.setChamber2(formatter.formatCellValue(row.getCell(11)));
                receipt.setChamber3(formatter.formatCellValue(row.getCell(12)));
                receipt.setChamber4(formatter.formatCellValue(row.getCell(13)));
                receipt.setDensity15DegCelPerChalan(formatter.formatCellValue(row.getCell(14)));

                // Pre-Decantation
                PredecantationdensityReq pre = new PredecantationdensityReq();
                pre.setObservedDensity(formatter.formatCellValue(row.getCell(15)));
                pre.setObservedTempreture(formatter.formatCellValue(row.getCell(16)));
                pre.setDensityAt15DegCel(formatter.formatCellValue(row.getCell(17)));

                // Post-Decantation
                PostDecantationDensityReq post = new PostDecantationDensityReq();
                post.setObservedDensity(formatter.formatCellValue(row.getCell(18)));
                post.setObservedTempreture(formatter.formatCellValue(row.getCell(19)));
                post.setDensityAt15DegCel(formatter.formatCellValue(row.getCell(20)));

                // DensityDetailsRequest
                DensityDetailsRequest densityReq = new DensityDetailsRequest();
                densityReq.setDate(dateStr);
                densityReq.setFuelType(fuelType);
                densityReq.setUserId(userId);
                densityReq.setPetrolpumpId(petrolPumpId);
                densityReq.setRemark(remark);

                // Build full request
                DensityDetailsFullRequest fullRequest = new DensityDetailsFullRequest();
                fullRequest.setDensityDetailsRequest(densityReq);
                fullRequest.setTankerDetailsRequests(List.of(tanker));
                fullRequest.setReciptDetailsReq(receipt);
                fullRequest.setPredecantationdensityReq(pre);
                fullRequest.setPostDecantationDensityReq(post);

                densityRequests.add(fullRequest);
            }
        }

        // Save all density details using your existing method (no images)
        saveDensityDetails(densityRequests, null);
        return "Density data uploaded successfully.";
    }



    @Override
    @Transactional
    public Map<String, Object> updateDensityDetails(List<DensityDetailsFullRequest> requests, List<MultipartFile> files) {
        if (requests == null) {
            throw new IllegalArgumentException("Requests must not be null.");
        }
        Map<String, List<MultipartFile>> filesGroupedByFuelType = new HashMap<>();
        if (files != null && !files.isEmpty()){
            // 🔹 Group files by fuelType (based on filename prefix before "_")
             filesGroupedByFuelType = files.stream()
                    .filter(f -> f != null && !f.isEmpty())
                    .collect(Collectors.groupingBy(file -> {
                        String original = file.getOriginalFilename();
                        if (original == null || !original.contains("_")) {
                            throw new IllegalArgumentException("File name must contain fuelType as prefix, e.g., HSD_1.jpg");
                        }
                        return original.split("_")[0]; // fuelType before "_"
                    }));
        }


        for (DensityDetailsFullRequest request : requests) {
            Integer densityId = request.getDensityDetailsRequest().getId();
            if (densityId == null) {
                throw new IllegalArgumentException("DensityDetails ID must be provided.");
            }

            DensityDetails densityDetails = densityDetailsRepository.findById(densityId)
                    .orElseThrow(() -> new IllegalArgumentException("No DensityDetails record found with ID: " + densityId));

            String fuelType = request.getDensityDetailsRequest().getFuelType();

            // ✅ Get files for this fuelType
            List<MultipartFile> requestFiles = filesGroupedByFuelType.getOrDefault(fuelType, Collections.emptyList());

            // ✅ Upload images if available
            if (!requestFiles.isEmpty()) {
                try {
                    MultipleImageResponse res = uploadImageHelper.uploadImages(requestFiles);

                    String existingImages = densityDetails.getImage();
                    List<String> newFileNames = res.getFileNames();

                    if (existingImages != null && !existingImages.isBlank()) {
                        existingImages = existingImages + "," + String.join(",", newFileNames);
                    } else {
                        existingImages = String.join(",", newFileNames);
                    }

                    densityDetails.setImage(existingImages);
                } catch (Exception e) {
                    e.printStackTrace();
                    return Map.of(EfuelConstants.MESSAGE, "Image upload failed for fuelType " + fuelType);
                }
            }

            // ✅ Update main density details
            densityDetails.setFuelType(fuelType);
            densityDetails.setStoreDate(request.getDensityDetailsRequest().getDate());
            densityDetails.setRemark(request.getDensityDetailsRequest().getRemark());
            densityDetails.setPetrolPumpId(request.getDensityDetailsRequest().getPetrolpumpId());
            densityDetails.setUserId(request.getDensityDetailsRequest().getUserId());
            densityDetailsRepository.save(densityDetails);

            // ✅ Replace tanker details
            tankerDetailsRepository.deleteByDensitydetailsId(String.valueOf(densityId));
            List<TankerDetails> updatedTankers = request.getTankerDetailsRequests().stream().map(t -> {
                TankerDetails tanker = new TankerDetails();
                tanker.setTankName(t.getTankName());
                tanker.setObservedDensity(t.getObservedDensity());
                tanker.setObservedTemp(t.getObservedTemp());
                tanker.setDensityAt15degCel(t.getDensityAt15degCel());
                tanker.setDensitydetailsId(String.valueOf(densityId));
                return tanker;
            }).collect(Collectors.toList());
            tankerDetailsRepository.saveAll(updatedTankers);

            // ✅ Update receipt details
            ReciptDetailsreq receiptReq = request.getReciptDetailsReq();
            ReceiptDetails receipt = receiptDetailsRepository.findByDensityDetailsId(densityId)
                    .orElse(new ReceiptDetails());
            receipt.setReceiptQuantity(receiptReq.getReceiptQuantity());
            receipt.setChamber1(receiptReq.getChamber1());
            receipt.setChamber2(receiptReq.getChamber2());
            receipt.setChamber3(receiptReq.getChamber3());
            receipt.setChamber4(receiptReq.getChamber4());
            receipt.setDensity15DegCelPerChalan(receiptReq.getDensity15DegCelPerChalan());
            receipt.setDensityDetailsId(densityId);
            receiptDetailsRepository.save(receipt);

            // ✅ Update pre-decantation check
            PredecantationdensityReq preReq = request.getPredecantationdensityReq();
            PreDecantationDensityCheck pre = preDecantationDensityCheckRepository.findByDensityDetailsId(densityId)
                    .orElse(new PreDecantationDensityCheck());
            pre.setObservedDensity(preReq.getObservedDensity());
            pre.setObservedTempreture(preReq.getObservedTempreture());
            pre.setDensityAt15DegCel(preReq.getDensityAt15DegCel());
            pre.setDensityDetailsId(densityId);
            preDecantationDensityCheckRepository.save(pre);

            // ✅ Update post-decantation check
            PostDecantationDensityReq postReq = request.getPostDecantationDensityReq();
            PostDecantationCheck post = postDecantationDensityCheckRepository.findByDensityDetailsId(densityId)
                    .orElse(new PostDecantationCheck());
            post.setObservedDensity(postReq.getObservedDensity());
            post.setObservedTempreture(postReq.getObservedTempreture());
            post.setDensityAt15DegCel(postReq.getDensityAt15DegCel());
            post.setDensityDetailsId(densityId);
            postDecantationDensityCheckRepository.save(post);
        }

        return Map.of(EfuelConstants.MESSAGE, "Density details updated successfully.");
    }

@Override
public Map<String, List<Map<String, String>>> getLastSixMonthsReport(Integer petrolpumpId) {
	List<DensityDetails> allDensity = densityDetailsRepository.findLastFiveMonthsDataByPetrolPump(petrolpumpId);

	Map<Integer, String> userIdToNameMap = userRepository.findByPetrolPumpId(petrolpumpId).stream()
			.collect(Collectors.toMap(User::getId, User::getFullName));

	DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
	LocalDate today = LocalDate.now();
	Map<String, List<Map<String, String>>> report = new LinkedHashMap<>();

	for (int i = 0; i < 6; i++) {
		YearMonth yearMonth = YearMonth.from(today.minusMonths(i));
		String monthName = yearMonth.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + "-" + yearMonth.getYear();

		List<Map<String, String>> dailyStatus = new ArrayList<>();
		int lastDay = (i == 0) ? today.getDayOfMonth() : yearMonth.lengthOfMonth();

		for (int day = lastDay; day >= 1; day--) {
			LocalDate date = yearMonth.atDay(day);
			String dateStr = date.format(formatter);

			Optional<DensityDetails> match = allDensity.stream()
					.filter(d -> dateStr.equals(d.getStoreDate()))
					.findFirst();

			Map<String, String> dailyMap = new HashMap<>();
			dailyMap.put("date", dateStr);
			if (match.isPresent()) {
				DensityDetails d = match.get();
				dailyMap.put("status", "Submitted");
				dailyMap.put("user", userIdToNameMap.getOrDefault(d.getUserId(), "Unknown User"));
			} else {
				dailyMap.put("status", "Not Submitted");
				dailyMap.put("user", "N/A");
			}
			dailyStatus.add(dailyMap);
		}
		report.put(monthName, dailyStatus);
	}

	return report;
}

    @Override
    public Map<String, Object> getDensityDetailsByDateAndPetrolPumpId(String storeDate, Integer petrolPumpId) throws Exception {
        List<DensityDetails> densityList = densityDetailsRepository.findByStoreDateAndPetrolPumpId(storeDate, petrolPumpId);

        if (densityList == null || densityList.isEmpty()) {
            return Map.of(
                    EfuelConstants.MESSAGE, "No density data found.",
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS,
                    "data", Collections.emptyList()
            );
        }

        // Collect all IDs in one go
        List<Integer> ids = densityList.stream().map(DensityDetails::getId).toList();

        // Fetch related entities in bulk
        Map<Integer, PreDecantationDensityCheck> preMap =
                preDecantationDensityCheckRepository.findByDensityDetailsIdIn(ids).stream()
                        .collect(Collectors.toMap(PreDecantationDensityCheck::getDensityDetailsId, p -> p));

        Map<Integer, PostDecantationCheck> postMap =
                postDecantationDensityCheckRepository.findByDensityDetailsIdIn(ids).stream()
                        .collect(Collectors.toMap(PostDecantationCheck::getDensityDetailsId, p -> p));

        Map<Integer, ReceiptDetails> receiptMap =
                receiptDetailsRepository.findByDensityDetailsIdIn(ids).stream()
                        .collect(Collectors.toMap(ReceiptDetails::getDensityDetailsId, r -> r));

        List<String> idStrings = ids.stream().map(String::valueOf).toList();
        Map<String, List<TankerDetails>> tankerMap =
                tankerDetailsRepository.findByDensitydetailsIdIn(idStrings).stream()
                        .collect(Collectors.groupingBy(TankerDetails::getDensitydetailsId));
        System.out.println(tankerMap);
        List<Map<String, Object>> formattedData = new ArrayList<>();

        for (DensityDetails density : densityList) {
            DensityDetailsResponse res = new DensityDetailsResponse();
            BeanUtils.copyProperties(density, res);

            if (density.getImage() != null) {
                res.setBase64Image(density.getImage());
            }

            // attach pre/post/receipt
            Optional.ofNullable(preMap.get(density.getId())).ifPresent(pre -> {
                PreDecantationDensityCheckResponse preRes = new PreDecantationDensityCheckResponse();
                BeanUtils.copyProperties(pre, preRes);
                res.setPreDecantation(preRes);
            });

            Optional.ofNullable(postMap.get(density.getId())).ifPresent(post -> {
                PostDecantationCheckResponse postRes = new PostDecantationCheckResponse();
                BeanUtils.copyProperties(post, postRes);
                res.setPostDecantation(postRes);
            });

            Optional.ofNullable(receiptMap.get(density.getId())).ifPresent(receipt -> {
                ReceiptDetailsResponse receiptRes = new ReceiptDetailsResponse();
                BeanUtils.copyProperties(receipt, receiptRes);
                res.setReceiptDetails(receiptRes);
            });

            // attach tankers
            List<TankerDetailsResponse> tankerResponses = tankerMap.getOrDefault(density.getId().toString(), List.of()).stream()
                    .map(t -> {
                        TankerDetailsResponse tRes = new TankerDetailsResponse();
                        BeanUtils.copyProperties(t, tRes);
                        return tRes;
                    })
                    .toList();

            res.setTankerDetails(tankerResponses);

            Map<String, Object> fuelEntry = new LinkedHashMap<>();
            fuelEntry.put("fuelTypeTab", density.getFuelType());
            fuelEntry.put("fuelData", res);

            formattedData.add(fuelEntry);
        }

        return Map.of(
                EfuelConstants.MESSAGE, "Density details grouped by fuel type.",
                EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS,
                "data", formattedData
        );
    }




    @Override
	public List<DensityDetailsResponse> getDensityDetailsBetweenDates(String startDate, String endDate,
			Integer petrolPumpId) {
		List<DensityDetails> densities = findByStoreDateBetweenInJava(startDate, endDate, petrolPumpId);

		List<Integer> densityIds = densities.stream().map(DensityDetails::getId).collect(Collectors.toList());

		Map<Integer, PreDecantationDensityCheck> preMap = preDecantationDensityCheckRepository
				.findByDensityDetailsIdIn(densityIds).stream()
				.collect(Collectors.toMap(PreDecantationDensityCheck::getDensityDetailsId,
						Function.identity()
				));

		Map<Integer, PostDecantationCheck> postMap = postDecantationDensityCheckRepository
				.findByDensityDetailsIdIn(densityIds).stream()
				.collect(Collectors.toMap(PostDecantationCheck::getDensityDetailsId, Function.identity()));

		Map<Integer, ReceiptDetails> receiptMap = receiptDetailsRepository.findByDensityDetailsIdIn(densityIds).stream()
				.collect(Collectors.toMap(ReceiptDetails::getDensityDetailsId, Function.identity()));

        List<String> densityIdStrings = densityIds.stream().map(String::valueOf).collect(Collectors.toList());

		Map<String, List<TankerDetails>> tankerMap = tankerDetailsRepository.findByDensitydetailsIdIn(densityIdStrings).stream()
                .collect(Collectors.groupingBy(TankerDetails::getDensitydetailsId));

        System.out.println(tankerMap);

		return densities.stream().map(density -> {
			DensityDetailsResponse res = new DensityDetailsResponse();
			BeanUtils.copyProperties(density, res);

			if (preMap.containsKey(density.getId())) {
				PreDecantationDensityCheckResponse preRes = new PreDecantationDensityCheckResponse();
				BeanUtils.copyProperties(preMap.get(density.getId()), preRes);
				res.setPreDecantation(preRes);
			}

			if (postMap.containsKey(density.getId())) {
				PostDecantationCheckResponse postRes = new PostDecantationCheckResponse();
				BeanUtils.copyProperties(postMap.get(density.getId()), postRes);
				res.setPostDecantation(postRes);
			}

			if (receiptMap.containsKey(density.getId())) {
				ReceiptDetailsResponse receiptRes = new ReceiptDetailsResponse();
				BeanUtils.copyProperties(receiptMap.get(density.getId()), receiptRes);
				res.setReceiptDetails(receiptRes);
			}

			if (tankerMap.containsKey(density.getId())) {
				List<TankerDetailsResponse> tankerRes = tankerMap.get(density.getId().toString()).stream().map(tankerDetails -> {
					TankerDetailsResponse tankerDetailsResponse = new TankerDetailsResponse();
					BeanUtils.copyProperties(tankerDetails, tankerDetailsResponse);
					return tankerDetailsResponse;
				}).collect(Collectors.toList());
				res.setTankerDetails(tankerRes);
			}

			return res;
		}).collect(Collectors.toList());
	}

	public List<DensityDetails> findByStoreDateBetweenInJava(String startDateStr, String endDateStr,
			Integer petrolPumpId) {
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
		LocalDate startDate = LocalDate.parse(startDateStr, formatter);
		LocalDate endDate = LocalDate.parse(endDateStr, formatter);

		List<DensityDetails> all = densityDetailsRepository.findByPetrolPumpId(petrolPumpId);

		List<DensityDetails> filtered = all.stream().filter(d -> {
			try {
				LocalDate date = LocalDate.parse(d.getStoreDate(), formatter);
				return (date.isEqual(startDate) || date.isAfter(startDate))
						&& (date.isEqual(endDate) || date.isBefore(endDate));
			} catch (Exception e) {
				return false;
			}
		}).collect(Collectors.toList());
		return filtered;
	}

	@Override
	public Map<String, Object> getAllTankDetails(Integer petrolPumpId) {
		return null;
	}

	@Override
	public ByteArrayInputStream generateExcelReport(Integer petrolPumpId, LocalDateTime startDate, LocalDateTime endDate) throws IOException {
		List<DensityDetails> details;

			if (petrolPumpId == null || startDate == null || endDate == null) {
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}
			details = densityDetailsRepository.findWithChecksByPetrolPumpIdAndDateRange(petrolPumpId, startDate, endDate);
            if (CollectionUtils.isEmpty(details)){
                throw new RuntimeException("No data found for the given criteria");
            }


		try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
			Sheet sheet = workbook.createSheet("Density Report");

			String[] headers = {
					"ID", "Store Date", "Fuel Type", "Remark", "Image", "Petrol Pump ID", "User ID",
					"Pre Obs Density", "Pre Obs Temp", "Pre Density@15C",
					"Post Obs Density", "Post Obs Temp", "Post Density@15C",
					"Created Time", "Updated Time"
			};

			Row headerRow = sheet.createRow(0);
			for (int i = 0; i < headers.length; i++) {
				headerRow.createCell(i).setCellValue(headers[i]);
			}

			int rowIdx = 1;
			for (DensityDetails d : details) {
				try {
					Row row = sheet.createRow(rowIdx++);
					row.createCell(0).setCellValue(d.getId());
					row.createCell(1).setCellValue(d.getStoreDate());
					row.createCell(2).setCellValue(d.getFuelType());
					row.createCell(3).setCellValue(d.getRemark());
					row.createCell(4).setCellValue(d.getImage());
					row.createCell(5).setCellValue(d.getPetrolPumpId());
					row.createCell(6).setCellValue(d.getUserId());

					PreDecantationDensityCheck pre = d.getPreDecantationDensityCheck();
					PostDecantationCheck post = d.getPostDecantationCheck();

					row.createCell(7).setCellValue(pre != null ? pre.getObservedDensity() : "");
					row.createCell(8).setCellValue(pre != null ? pre.getObservedTempreture() : "");
					row.createCell(9).setCellValue(pre != null ? pre.getDensityAt15DegCel() : "");

					row.createCell(10).setCellValue(post != null ? post.getObservedDensity() : "");
					row.createCell(11).setCellValue(post != null ? post.getObservedTempreture() : "");
					row.createCell(12).setCellValue(post != null ? post.getDensityAt15DegCel() : "");

					row.createCell(13).setCellValue(d.getCreatedTime() != null ? d.getCreatedTime().toString() : "");
					row.createCell(14).setCellValue(d.getUpdatedTime() != null ? d.getUpdatedTime().toString() : "");
				} catch (Exception rowEx) {
									}
			}

			workbook.write(out);
			return new ByteArrayInputStream(out.toByteArray());
		} catch (Exception e) {
			log.error("Error generating Excel report: {}", e.getMessage(), e);
			throw e;
		}
	}

    @Override
    public Map<String, List<Map<String, Object>>> getAllDatesWithDensityRegisteredStatus(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            // Fetch density details for last 6 months
            List<DensityDetails> allDensityDetails =
                    densityDetailsRepository.findLastSixMonthsDataByPetrolPump(petrolPumpId);

            // Map userId to full name
            Map<Integer, String> userIdToNameMap = userRepository.findByPetrolPumpId(petrolPumpId).stream()
                    .collect(Collectors.toMap(User::getId, User::getFullName));

            DateTimeFormatter storeDateFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy"); // stored format
            DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");  // response format

            LocalDate today = LocalDate.now();
            Map<String, List<Map<String, Object>>> report = new LinkedHashMap<>();

            for (int i = 0; i < 6; i++) {
                YearMonth yearMonth = YearMonth.from(today.minusMonths(i));
                String monthName = yearMonth.getMonth().toString() + " " + yearMonth.getYear();

                List<Map<String, Object>> dailyStatus = new ArrayList<>();
                int lastDay = (i == 0) ? today.getDayOfMonth() : yearMonth.lengthOfMonth();

                for (int day = lastDay; day >= 1; day--) {
                    LocalDate date = yearMonth.atDay(day);
                    String responseDateStr = date.format(responseFormatter);

                    Optional<DensityDetails> match = allDensityDetails.stream()
                            .filter(d -> {
                                if (d.getStoreDate() == null) return false;
                                try {
                                    LocalDate stored = LocalDate.parse(d.getStoreDate(), storeDateFormatter);
                                    return stored.equals(date);
                                } catch (Exception e) {
                                    return false;
                                }
                            })
                            .findFirst();

                    Map<String, Object> dailyMap = new HashMap<>();
                    dailyMap.put("date", responseDateStr);

                    if (match.isPresent()) {
                        DensityDetails dd = match.get();
//                        dailyMap.put("densityId", dd.getId());
                        dailyMap.put("remark", dd.getRemark() != null ? dd.getRemark() : "");
                        dailyMap.put("status", "Submitted");
//                        dailyMap.put("user", userIdToNameMap.getOrDefault(dd.getUserId(), "Unknown User"));
                    } else {
                        dailyMap.put("status", "Not Submitted");
                        dailyMap.put("user", "N/A");
                    }

                    dailyStatus.add(dailyMap);
                }

                report.put(monthName, dailyStatus);
            }

            return report;

        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }


}
