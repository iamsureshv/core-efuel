package com.efuel.serviceimpl;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.*;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.util.EfuelUtil;
import jakarta.persistence.EntityNotFoundException;
import jakarta.transaction.Transactional;
import lombok.extern.slf4j.Slf4j;
import net.bytebuddy.implementation.bytecode.Throw;
import org.apache.commons.collections4.CollectionUtils;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import com.efuel.service.SaleCalculationService;

import lombok.RequiredArgsConstructor;
import org.springframework.web.multipart.MultipartFile;

@Slf4j
@Service
@RequiredArgsConstructor
public class SalesCalculationServiceImpl implements SaleCalculationService {

	private final UserRepository userRepository;
	private final DispensingUnitRepository dispensingUnitRepository;
	private final NozzleReadingRepository nozzleReadingRepository;
	private final NonFuelSaleRepository nonFuelSaleRepository;
	private final ExpenseRepository expenseRepository;
	private final AdvanceSalaryRepository advanceSalaryRepository;
	private final FuelSaleRepository fuelSaleRepository;
	private final SaleCalculationRepository saleCalculationRepository;
	private final FuelDetailsTableRepository fuelDetailsTableRepository;
	private final PaymentRepository paymentRepository;
	private final NozzleRepository nozzleRepository;
	private final UploadImageHelper uploadImageHelper;
	private final FuelStockRepository fuelStockRepository;
	private final CreditRepository creditRepository;
	private final SalesPaymentRepository salesPaymentRepository;
	private final FuelStockLogRepository fuelStockLogRepository;
	private final TankRepository tankRepository;
    private final NotificationDetailsRepository notificationDetailsRepository;
	private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final FuelDetailsTableRepository fuelDetailsRepository;


	@Value("${shift.upload.path}")
	private String uploadPath;

//	@Override
//	public Map<String, List<Map<String, Object>>> getLastSixMonthsSalesReport(Integer petrolpumpId) {
//		List<SaleCalculation> allSales = saleCalculationRepository.findLastSixMonthsDataByPetrolPump(petrolpumpId);
//
//		Map<Integer, String> userIdToNameMap = userRepository.findByPetrolPumpId(petrolpumpId).stream()
//				.collect(Collectors.toMap(User::getId, User::getFullName));
//
//		DateTimeFormatter dateOnlyFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//		DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//
//		LocalDate today = LocalDate.now();
//		LocalDate yesterday = today.minusDays(1);
//
//		// ✅ Fetch yesterday’s closing balance directly
//		String yesterdayStr = yesterday.format(dateOnlyFormatter);
//		Double yesterdayClosingBalance = saleCalculationRepository
//				.findClosingBalanceOfYesterday(petrolpumpId, yesterdayStr);
//
//		Map<String, List<Map<String, Object>>> report = new LinkedHashMap<>();
//		Double lastClosingBalance = null; // carry forward
//
//		for (int i = 0; i < 12; i++) {
//			YearMonth yearMonth = YearMonth.from(today.minusMonths(i));
//			String monthName = yearMonth.getMonth().toString() + " " + yearMonth.getYear();
//
//			List<Map<String, Object>> dailyStatus = new ArrayList<>();
//			int lastDay = (i == 0) ? today.getDayOfMonth() : yearMonth.lengthOfMonth();
//
//			for (int day = lastDay; day >= 1; day--) {
//				LocalDate date = yearMonth.atDay(day);
//				String responseDateStr = date.format(responseFormatter);
//
//				Optional<SaleCalculation> match = allSales.stream()
//						.filter(s -> {
//							if (s.getStoredDate() == null) return false;
//							try {
//								LocalDate stored = LocalDate.parse(s.getStoredDate().substring(0, 10), dateOnlyFormatter);
//								return stored.equals(date);
//							} catch (Exception e) {
//								return false;
//							}
//						})
//						.findFirst();
//
//				Map<String, Object> dailyMap = new HashMap<>();
//				dailyMap.put("date", responseDateStr);
//
//				if (match.isPresent()) {
//					SaleCalculation sc = match.get();
//					Double opening = sc.getOpeningBalance();
//					Double closing = sc.getClosingBalance();
//
//					dailyMap.put("salesCalculationId", sc.getId());
//					dailyMap.put("openingBalance", opening != null ? opening : (lastClosingBalance != null ? lastClosingBalance : 0.0));
//					dailyMap.put("closingBalance", closing != null ? closing : 0.0);
//					dailyMap.put("rejectedRemark", sc.getRemarks());
//					dailyMap.put("status", sc.getStatus());
//					dailyMap.put("user", userIdToNameMap.getOrDefault(sc.getManagerId(), "Unknown User"));
//
//					lastClosingBalance = closing;
//				} else {
//					// ✅ Special case for today
//					if (date.equals(today)) {
//						dailyMap.put("openingBalance", yesterdayClosingBalance != null ? yesterdayClosingBalance : 0.0);
//					} else {
//						dailyMap.put("openingBalance", lastClosingBalance != null ? lastClosingBalance : 0.0);
//					}
//					dailyMap.put("status", "Not Submitted");
//					dailyMap.put("user", "N/A");
//				}
//
//				dailyStatus.add(dailyMap);
//			}
//
//			report.put(monthName, dailyStatus);
//		}
//
//		return report;
//	}

//	@Override
//	public Map<String, List<Map<String, Object>>> getLastSixMonthsSalesReport(Integer petrolpumpId) {
//		List<SaleCalculation> allSales = saleCalculationRepository.findLastSixMonthsDataByPetrolPump(petrolpumpId);
//
//        System.err.println("All Sales: " + allSales);
//
//		Map<Integer, String> userIdToNameMap = userRepository.findByPetrolPumpId(petrolpumpId).stream()
//				.collect(Collectors.toMap(User::getId, User::getFullName));
//
//		DateTimeFormatter dateOnlyFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//		DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//
//		LocalDate today = LocalDate.now();
//		LocalDate yesterday = today.minusDays(1);
//
//		// ✅ get yesterday closing balance
//		String yesterdayStr = yesterday.format(dateOnlyFormatter);
//		Double yesterdayClosingBalance = saleCalculationRepository
//				.findClosingBalanceByDate(petrolpumpId, yesterdayStr);
//
//		Map<String, List<Map<String, Object>>> report = new LinkedHashMap<>();
//		Double lastClosingBalance = null;
//
//		for (int i = 0; i < 12; i++) {
//			YearMonth yearMonth = YearMonth.from(today.minusMonths(i));
//			String monthName = yearMonth.getMonth().toString() + " " + yearMonth.getYear();
//
//			List<Map<String, Object>> dailyStatus = new ArrayList<>();
//			int lastDay = (i == 0) ? today.getDayOfMonth() : yearMonth.lengthOfMonth();
//
//			for (int day = lastDay; day >= 1; day--) {
//				LocalDate date = yearMonth.atDay(day);
//				String responseDateStr = date.format(responseFormatter);
//
//				Optional<SaleCalculation> match = allSales.stream()
//						.filter(s -> {
//							if (s.getStoredDate() == null) return false;
//							try {
//								LocalDate stored = LocalDate.parse(s.getStoredDate().substring(0, 10), dateOnlyFormatter);
//								return stored.equals(date);
//							} catch (Exception e) {
//								return false;
//							}
//						})
//						.findFirst();
//
//				Map<String, Object> dailyMap = new HashMap<>();
//				dailyMap.put("date", responseDateStr);
//
//				if (match.isPresent()) {
//					SaleCalculation sc = match.get();
//					Double opening = sc.getOpeningBalance();
//					Double closing = sc.getClosingBalance();
//
//					dailyMap.put("salesCalculationId", sc.getId());
//					dailyMap.put("openingBalance", opening != null ? opening : (lastClosingBalance != null ? lastClosingBalance : 0.0));
//					dailyMap.put("closingBalance", closing != null ? closing : 0.0);
//					dailyMap.put("rejectedRemark", sc.getRemarks());
//					dailyMap.put("status", sc.getStatus());
//					dailyMap.put("user", userIdToNameMap.getOrDefault(sc.getManagerId(), "Unknown User"));
//
//					lastClosingBalance = closing;
//				} else {
//					// ✅ special case for today
//					if (date.equals(today)) {
//						dailyMap.put("openingBalance", yesterdayClosingBalance != null ? yesterdayClosingBalance : 0.0);
//					} else {
//						dailyMap.put("openingBalance", lastClosingBalance != null ? lastClosingBalance : 0.0);
//					}
//					dailyMap.put("status", "Not Submitted");
//					dailyMap.put("user", "N/A");
//				}
//
//				dailyStatus.add(dailyMap);
//			}
//
//			report.put(monthName, dailyStatus);
//		}
//
//		return report;
//	}


    /**
     * ===================================
     * **/

    @Override
    public Map<String, List<Map<String, Object>>> getLastSixMonthsSalesReport(Integer petrolpumpId) {

        List<SaleCalculation> allSales =
                saleCalculationRepository.findLastSixMonthsDataByPetrolPump(petrolpumpId);

        Map<Integer, String> userIdToNameMap = userRepository.findByPetrolPumpId(petrolpumpId)
                .stream()
                .collect(Collectors.toMap(User::getId, User::getFullName));

        DateTimeFormatter dateOnlyFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        DateTimeFormatter responseFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        LocalDate today = LocalDate.now();

        // -----------------------------------------------------------
        // PREPROCESS : Map<LocalDate, SaleCalculation> saleByDate
        // -----------------------------------------------------------
        Map<LocalDate, SaleCalculation> saleByDate = new HashMap<>();
        for (SaleCalculation s : allSales) {
            try {
                LocalDate d = LocalDate.parse(s.getStoredDate().substring(0, 10), dateOnlyFormatter);
                saleByDate.put(d, s);
            } catch (Exception ignored) {}
        }

        // -----------------------------------------------------------
        // FIND LAST CLOSING BALANCE BEFORE 12 MONTHS AGO
        // -----------------------------------------------------------
        LocalDate twelveMonthsAgo = today.minusMonths(12).withDayOfMonth(1);

        Double lastKnownClosing =
                saleCalculationRepository.findLatestClosingBalance(petrolpumpId);

        if (lastKnownClosing == null) lastKnownClosing = 0.0;

        // -----------------------------------------------------------
        // GENERATE REPORT FOR LAST **12 MONTHS**
        // -----------------------------------------------------------
        Map<String, List<Map<String, Object>>> report = new LinkedHashMap<>();

        for (int i = 0; i < 12; i++) {          //  <-- Changed from 6 to 12

            YearMonth ym = YearMonth.from(today.minusMonths(i));
            String monthName = ym.getMonth().toString() + " " + ym.getYear();

            int lastDay = (i == 0) ? today.getDayOfMonth() : ym.lengthOfMonth();
            List<Map<String, Object>> dayList = new ArrayList<>();

            for (int d = lastDay; d >= 1; d--) {

                LocalDate date = ym.atDay(d);
                String responseDateStr = date.format(responseFormatter);

                Map<String, Object> daily = new HashMap<>();
                daily.put("date", responseDateStr);

                SaleCalculation sc = saleByDate.get(date);

                if (sc != null) {
                    // Submitted Day
                    Double opening = sc.getOpeningBalance();
                    Double closing = sc.getClosingBalance();

                    if (opening == null) opening = lastKnownClosing;
                    if (closing == null) closing = 0.0;

                    daily.put("salesCalculationId", sc.getId());
                    daily.put("openingBalance", opening);
                    daily.put("closingBalance", closing);
                    daily.put("rejectedRemark", sc.getRemarks());
                    daily.put("status", sc.getStatus());
                    daily.put("user", userIdToNameMap.getOrDefault(sc.getManagerId(), "Unknown"));

                    lastKnownClosing = closing;
                } else {
                    // NOT SUBMITTED
                    daily.put("status", "Not Submitted");
                    daily.put("user", "N/A");

                    Double opening = lastKnownClosing != null ? lastKnownClosing : 0.0;

                    daily.put("openingBalance", opening);
                    daily.put("closingBalance", 0.0);
                    // DO NOT update lastKnownClosing here
                }

                dayList.add(daily);
            }

            report.put(monthName, dayList);
        }

        return report;
    }




    @Override
	public List<String> getAllThedespenseryUnit(Integer petrolpumpId) {
		List<String> dispenseUnitName = dispensingUnitRepository.findUnitSerialNosByPetrolPumpId(petrolpumpId);

		return dispenseUnitName;
	}



	@Override
	public List<SalesCalculationNozzleResponse> getAllNozzleDetailsOfADispensingUnit(String dispensingUnitId,
																					 Integer petrolPumpId, String date) {
		List<SalesCalculationNozzleResponse> nozzleDetails = dispensingUnitRepository
				.getSalesCalculationNozzleDataByDispensingUnitId(dispensingUnitId, petrolPumpId);
		nozzleDetails.stream().forEach(System.err::println);
		System.err.println("SalesCalculationNozzleResponse get successfully");

		List<Integer> nozzleIds = nozzleDetails.stream().map(SalesCalculationNozzleResponse::getNozzleId)
				.distinct()
				.collect(Collectors.toList());
		System.err.println("NOZZEL IDS"+nozzleIds);

		Map<Integer, Double> readingMap = getNearestClosingReadingsMap(nozzleIds, date);
		nozzleDetails.forEach(nozzle -> {
			Double closingReading = readingMap.getOrDefault(nozzle.getNozzleId(), 0.0);
			nozzle.setClosingReading(closingReading);
		});

		return nozzleDetails;
	}

	public Map<Integer, Double> getNearestClosingReadingsMap(List<Integer> nozzleIds, String date) {
		List<Object[]> result = nozzleReadingRepository.findNearestClosingReadings(nozzleIds, date);

		Map<Integer, Double> readingMap = result.stream()
				.collect(Collectors.toMap(
						row -> ((Number) row[0]).intValue(),
						row -> row[1] != null ? ((Number) row[1]).doubleValue() : 0.0,
						(existing, replacement) -> existing // or choose another strategy
				));

		return nozzleIds.stream()
				.collect(Collectors.toMap(
						id -> id,
						id -> readingMap.getOrDefault(id, 0.0)
				));
	}


	@Override
	public List<ProductCategoryDTO> getGroupedNonFuelSalesByDate(String date) {
		List<NonFuelSale> allSales = nonFuelSaleRepository.getBySoldDate(date);

		Map<String, List<ProductInfoDTO>> groupedMap = allSales.stream()
				.collect(
						Collectors.groupingBy(NonFuelSale::getProductCategory,
								Collectors.mapping(sale -> new ProductInfoDTO(sale.getProductType(),
										sale.getProductName(), sale.getUomQty(), sale.getTotal()),
										Collectors.toList())));

		return groupedMap.entrySet().stream().map(entry -> new ProductCategoryDTO(entry.getKey(), entry.getValue()))
				.collect(Collectors.toList());
	}

	@Override
	public SalesExpensesResponse getExpenseSummary(Integer petrolPumpId, String date) {
		SalesExpensesResponse response = new SalesExpensesResponse();

		String formatedDate = date.replace('/', '-');
//		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//		LocalDate parsedDate = LocalDate.parse(formatedDate, formatter);
        System.err.println("Formatted Date: " + formatedDate);
		List<ExpenseDetails> expenses = expenseRepository.findByPetrolPumpIdAndExpenseDate(petrolPumpId, formatedDate);
		List<DGFuelingResponse> dgFuelingList = expenses.stream()
				.filter(e -> EfuelConstants.DG_FUEL.equalsIgnoreCase(e.getExpenseType()))
				.map(e -> {
					DGFuelingResponse dg = new DGFuelingResponse();
					dg.setExpenseId(e.getId());
					dg.setUserId(e.getUserId());
					dg.setAmount(e.getTotalAmount());
					dg.setVolume(e.getVolume());
					dg.setStatus(e.getStatus());
					return dg;
				}).collect(Collectors.toList());
		response.setDgFuelingResponses(dgFuelingList);
		List<OtherExpenseResponse> otherExpenses = expenses.stream()
				.filter(e -> EfuelConstants.OTHER_EXPENSE.equalsIgnoreCase(e.getExpenseType()))
				.map(e -> {
					OtherExpenseResponse dto = new OtherExpenseResponse();
					dto.setTitle(e.getTitle());
					dto.setAmount(e.getTotalAmount());
					dto.setStatus(e.getStatus());
					dto.setExpenseId(e.getId());
					dto.setExpenseDate(e.getExpenseDate());
					return dto;
				}).collect(Collectors.toList());
		response.setOtherExpenses(otherExpenses);

		return response;
	}


//	@Transactional(rollbackOn = Exception.class)
//	public String saveSalesCalculation(Integer petrolPumpId, Integer userId, SalesCalculationInput salesCalculationInput) {
//
//		User user = userRepository.findById(userId)
//				.orElseThrow(() -> new RuntimeException("User not found with ID: " + userId));
//		Integer userRoleId = user.getRole().getId();
//		String today = LocalDate.now(ZoneId.of("Asia/Kolkata")).toString();
//		SaleCalculation saleCalculation = new SaleCalculation();
//		saleCalculation.setOpeningBalance(salesCalculationInput.getOpeningBalance());
//		saleCalculation.setIsActive(EfuelConstants.STATUS_ACTIVE);
//		saleCalculation.setClosingBalance(salesCalculationInput.getTotalAmount());
//		saleCalculation.setPetrolPumpId(petrolPumpId);
//
//		saleCalculation.setManagerId(userId);
//		String inputDate = salesCalculationInput.getFuelSaleRequests().get(0).getDate(); // 26/08/2025
//		String inputTime = salesCalculationInput.getFuelSaleRequests().get(0).getTime(); // 16:51:06
//
// Parse input date & time
//		DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
//		LocalDateTime dateTime = LocalDateTime.parse(inputDate + " " + inputTime, inputFormatter);
//
// Convert input date to LocalDate
//		LocalDate inputLocalDate = dateTime.toLocalDate();
//		LocalDate todayLocalDate = LocalDate.now(ZoneId.of("Asia/Kolkata"));
//
// ✅ Validate: only today's date allowed
//		if (!inputLocalDate.equals(todayLocalDate)) {
//			throw new RuntimeException("You can only add sales calculation for today's date.");
//		}
//
// ✅ Format for storedDate
//		DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
//		String storedDate = dateTime.format(outputFormatter);
//		saleCalculation.setStoredDate(storedDate);
//
// ✅ Check duplicate by date only (ignore time)
//		String todayFormatted = todayLocalDate.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));
//		Optional<SaleCalculation> existingCalculation = saleCalculationRepository.findCalculation(petrolPumpId, todayFormatted);
//		if (existingCalculation.isPresent()) {
//			throw new RuntimeException("Sales calculation for " + todayFormatted + " already exists. You can only add one calculation per day.");
//		}
//		if (userRoleId == 3) {
//			saleCalculation.setStatus(EfuelConstants.APPROVED);
//		} else if (userRoleId == 1) {
//			saleCalculation.setStatus(EfuelConstants.PENDING);
//		} else {
//			throw new RuntimeException("Unauthorized user role for sales calculation.");
//		}
//
//		saleCalculationRepository.save(saleCalculation);
//		Integer saleCalculationId = saleCalculation.getId();
//
//		for (FuelSaleRequest fuelSaleRequest : salesCalculationInput.getFuelSaleRequests()) {
//			String dispensingUnitNo = fuelSaleRequest.getDispensingUnit();
//			List<Nozzle> nozzles = Optional.ofNullable(nozzleRepository.findByDispensingUnitNo(dispensingUnitNo))
//					.orElse(Collections.emptyList());
//
//			if (nozzles.isEmpty()) {
//				throw new IllegalArgumentException("No nozzles found for Dispensing Unit ID: " + dispensingUnitNo);
//			}
//
//			Set<Integer> validNozzleIds = nozzles.stream().map(Nozzle::getId).collect(Collectors.toSet());
//
//			for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
//				if (!validNozzleIds.contains(reading.getNozzleId())) {
//					throw new IllegalArgumentException("Nozzle ID " + reading.getNozzleId()
//							+ " does not belong to Dispensing Unit " + dispensingUnitNo);
//				}
//			}
//
//			Integer fuelSaleId = saveFuelSale(fuelSaleRequest, petrolPumpId, saleCalculationId);
//			for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
//				NozzleReading nozzleReading = NozzleReading.builder()
//						.nozzleId(reading.getNozzleId())
//						.openingReading(reading.getOpeningReading())
//						.closingReading(reading.getClosingReading())
//						.saleVolume(reading.getSaleVolume())
//						.saleAmount(reading.getSaleAmount())
//						.cumulativeVolume(reading.getCumulativeVolume())
//						.date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
//						.fuelSaleId(fuelSaleId)
//						.salesCalculationId(saleCalculationId)
//						.build();
//				nozzleReadingRepository.save(nozzleReading);
//			}
//		}
//		salesCalculationInput.getSalePaymentInputs().forEach(payment -> {
//			if (payment.getPaymentImage() != null && !payment.getPaymentImage().isEmpty()) {
//				String storedImage = uploadImageHelper.saveBase64Image(payment.getPaymentImage());
//				payment.setPaymentImage(storedImage);
//			}
//			SalesPayment salesPayment = SalesPayment.builder()
//					.paymentImage(payment.getPaymentImage())
//					.paymentType(payment.getPaymentType())
//					.amount(payment.getAmount())
//					.carryForward(payment.getCarryForward())
//					.utrNo(payment.getUtrNo())
//					.salesCalculationId(saleCalculationId)
//					.petrolPumpId(petrolPumpId)
//					.build();
//			salesPaymentRepository.save(salesPayment);
//		});
//
//		Optional.ofNullable(salesCalculationInput.getUpiPaymentInputs())
//				.orElse(Collections.emptyList())
//				.forEach(upiPayment -> {
//					if (upiPayment.getPaymentImage() != null && !upiPayment.getPaymentImage().isEmpty()) {
//						String storedImage = uploadImageHelper.saveBase64Image(upiPayment.getPaymentImage());
//						upiPayment.setPaymentImage(storedImage);
//					}
//
//					SalesPayment salesPayment = SalesPayment.builder()
//							.paymentImage(upiPayment.getPaymentImage())
//							.paymentType(upiPayment.getPaymentType())
//							.amount(upiPayment.getAmount())
//							.carryForward(upiPayment.getCarryForward())
//							.salesCalculationId(saleCalculationId)
//							.petrolPumpId(petrolPumpId)
//							.build();
//					salesPaymentRepository.save(salesPayment);
//				});
//		notificationForSalesCalculation(petrolPumpId,userId,salesCalculationInput);
//		return "Sales calculation saved successfully.";
//	}


	@Transactional(rollbackOn = Exception.class)
	public String saveSalesCalculation(Integer petrolPumpId, Integer userId, SalesCalculationInput salesCalculationInput) throws Exception {

		if (petrolPumpId == null || petrolPumpId <= 0) {
			throw new IllegalArgumentException("Petrol pump ID must not be null or zero.");
		}
		if (userId == null || userId <= 0) {
			throw new IllegalArgumentException("User ID must not be null or zero.");
		}

		if (salesCalculationInput == null) {
			throw new IllegalArgumentException("Sales calculation input cannot be null.");
		}
		if (salesCalculationInput.getFuelSaleRequests() == null || salesCalculationInput.getFuelSaleRequests().isEmpty()) {
			throw new IllegalArgumentException("Fuel sale requests cannot be null or empty.");
		}

		FuelSaleRequest firstFuelSale = salesCalculationInput.getFuelSaleRequests().get(0);
		if (firstFuelSale.getDate() == null || firstFuelSale.getDate().isBlank()) {
			throw new IllegalArgumentException("Fuel sale request date cannot be null or empty.");
		}
		if (firstFuelSale.getTime() == null || firstFuelSale.getTime().isBlank()) {
			throw new IllegalArgumentException("Fuel sale request time cannot be null or empty.");
		}

		User user = userRepository.findById(userId)
				.orElseThrow(() -> new RuntimeException("User not found with ID: " + userId));
		Integer userRoleId = user.getRole().getId();

		// Parse input date and time
		String inputDate = salesCalculationInput.getFuelSaleRequests().get(0).getDate();
		String inputTime = salesCalculationInput.getFuelSaleRequests().get(0).getTime();
		DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
		LocalDateTime dateTime = LocalDateTime.parse(inputDate + " " + inputTime, inputFormatter);
		LocalDate inputLocalDate = dateTime.toLocalDate();
		LocalDate todayLocalDate = LocalDate.now(ZoneId.of("Asia/Kolkata"));

		// ✅ Validate date (must be today or past date, no future)
		if (inputLocalDate.isAfter(todayLocalDate)) {
			throw new RuntimeException("You cannot add sales calculation for a future date.");
		}

		// ✅ Check if calculation alrea.dy exists for this date
		String inputFormattedDate = inputLocalDate.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));
		Optional<SaleCalculation> existingCalculation = saleCalculationRepository.findCalculation(petrolPumpId, inputFormattedDate);
		if (existingCalculation.isPresent()) {
			throw new RuntimeException("Sales calculation for " + inputFormattedDate + " already exists. You can only add one calculation per day.");
		}

        String storedDatee = dateTime.format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"));

		// ✅ Determine opening balance based on latest previous approved calculation
		Double previousClosingBalance = saleCalculationRepository.findLatestClosingBalanceBeforeDate(
				petrolPumpId, storedDatee, EfuelConstants.APPROVED);
		double openingBalance = previousClosingBalance != null ? previousClosingBalance : 0.0;

		// ✅ Prepare SaleCalculation entity
		SaleCalculation saleCalculation = new SaleCalculation();
		saleCalculation.setOpeningBalance(openingBalance);
		saleCalculation.setClosingBalance(salesCalculationInput.getTotalAmount());
		saleCalculation.setIsActive(EfuelConstants.STATUS_ACTIVE);
		saleCalculation.setPetrolPumpId(petrolPumpId);
		saleCalculation.setManagerId(userId);

		// ✅ Format storedDate with time
		DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
		String storedDate = dateTime.format(outputFormatter);
		saleCalculation.setStoredDate(storedDate);

		// ✅ Set status based on role
		if (userRoleId == 3) {
			saleCalculation.setStatus(EfuelConstants.APPROVED);
		} else if (userRoleId == 1) {
			saleCalculation.setStatus(EfuelConstants.PENDING);
		} else {
			throw new RuntimeException("Unauthorized user role for sales calculation.");
		}

		// ✅ Save SaleCalculation
		saleCalculationRepository.save(saleCalculation);
		Integer saleCalculationId = saleCalculation.getId();

        // ✅ Process Fuel Sale Requests and Nozzle Readings
		for (FuelSaleRequest fuelSaleRequest : salesCalculationInput.getFuelSaleRequests()) {
            String dispensingUnitNo = fuelSaleRequest.getDispensingUnit();
			List<Nozzle> nozzles = Optional.ofNullable(nozzleRepository.findByDispensingUnitNo(dispensingUnitNo))
					.orElse(Collections.emptyList());

			if (nozzles.isEmpty()) {
				throw new IllegalArgumentException("No nozzles found for Dispensing Unit ID: " + dispensingUnitNo);
			}

			Set<Integer> validNozzleIds = nozzles.stream().map(Nozzle::getId).collect(Collectors.toSet());

			for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
				if (!validNozzleIds.contains(reading.getNozzleId())) {
					throw new IllegalArgumentException("Nozzle ID " + reading.getNozzleId()
							+ " does not belong to Dispensing Unit " + dispensingUnitNo);
				}
			}

			Integer fuelSaleId = saveFuelSale(fuelSaleRequest, petrolPumpId, saleCalculationId);
			List<NozzleReading> nozzleReadings = new ArrayList<>();

			for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
				NozzleReading nozzleReading = NozzleReading.builder()
						.nozzleId(reading.getNozzleId())
						.openingReading(reading.getOpeningReading())
						.closingReading(reading.getClosingReading())
						.saleVolume(reading.getSaleVolume())
						.saleAmount(reading.getSaleAmount())
						.date(storedDate)
						.fuelSaleId(fuelSaleId)
						.salesCalculationId(saleCalculationId)
						.build();
				nozzleReadings.add(nozzleReading);
			}

              // ✅ Save all in one go
			nozzleReadingRepository.saveAll(nozzleReadings);
		}

		List<SalesPayment> salesPayments = new ArrayList<>();

            // ✅ Process normal payments
		Optional.ofNullable(salesCalculationInput.getSalePaymentInputs())
				.orElse(Collections.emptyList())
				.forEach(payment -> {
					String imageName = null;
					if (payment.getPaymentImage() != null && !payment.getPaymentImage().isEmpty()) {
						try {
							imageName = uploadImageHelper.saveBase64Image(payment.getPaymentImage());
						} catch (Exception e) {
							throw new RuntimeException(e);
						}
					}
					System.err.println("Payment type: " + payment.getPaymentType());
					salesPayments.add(SalesPayment.builder()
							.paymentImage(imageName)
							.paymentType(payment.getPaymentType())
							.amount(payment.getAmount())
							.date(storedDate)
							.carryForward(payment.getCarryForward())
							.utrNo(payment.getUtrNo())
							.salesCalculationId(saleCalculationId)
							.petrolPumpId(petrolPumpId)
							.build());
				});

		Optional.ofNullable(salesCalculationInput.getUpiPaymentInputs())
				.orElse(Collections.emptyList())
				.forEach(upiPayment -> {
					String imageName = null;
					if (upiPayment.getPaymentImage() != null && !upiPayment.getPaymentImage().isEmpty()) {
						try {
							imageName = uploadImageHelper.saveBase64Image(upiPayment.getPaymentImage());
						} catch (Exception e) {
							throw new RuntimeException(e);
						}
					}
					System.err.println("UPI Payment type: " + upiPayment.getPaymentType());

					salesPayments.add(SalesPayment.builder()
							.paymentImage(imageName)
							.paymentType(upiPayment.getPaymentType())
							.amount(upiPayment.getAmount())
							.date(storedDate)
							.carryForward(upiPayment.getCarryForward())
							.salesCalculationId(saleCalculationId)
							.petrolPumpId(petrolPumpId)
							.build());
				});


		salesPaymentRepository.saveAll(salesPayments);


		notificationForSalesCalculation(petrolPumpId, userId, salesCalculationInput);
		return "Sales calculation saved successfully.";
	}

	private void notificationForSalesCalculation(Integer petrolPumpId, Integer userId, SalesCalculationInput salesCalculationInput) {
		User user = userRepository.findById(userId)
				.orElseThrow(() -> new RuntimeException("User not found with ID: " + userId));

		Integer roleId = user.getRole().getId();
		if (roleId == 1) {
			List<User> adminUsers = userRepository.findAdminsByPetrolPumpId(petrolPumpId);

			if (adminUsers.isEmpty()) {
				log.warn("No admin found for petrol pump ID: {}", petrolPumpId);
				return;
			}

			String title = "Sales Calculation Submitted";
			String body = "Manager " + user.getFullName() + " submitted sales calculation for today.";

			NotificationDetails notificationDetails = new NotificationDetails();
			notificationDetails.setTitle(title);
			notificationDetails.setSubject(body);
			notificationDetails.setNotificationType("SALES_SUBMITTED");
			notificationDetails.setStatus("PENDING");
			notificationDetails.setPetrolPumpId(petrolPumpId);
			notificationDetails = notificationDetailsRepository.save(notificationDetails);
			List<String> adminDeviceTokens = adminUsers.stream()
					.map(User::getDeviceId)
					.filter(Objects::nonNull)
					.toList();

			if (!adminDeviceTokens.isEmpty()) {
				NotificationRequestNew notification = new NotificationRequestNew();
				notification.setTitle(title);
				notification.setBody(body);
				notification.setDeviceTokens(adminDeviceTokens);
				notification.setData(Map.of(
						"type", "SALES_SUBMITTED",
						"status", "PENDING",
						"notificationId", String.valueOf(notificationDetails.getId()),
						"action","salesCalculationSubmitted"
				));

				String result = PushNotificationService.sendNotificationToMultipleDevices(notification);
				log.info("Sales calculation notification sent to admins: {}", result);
			} else {
				log.warn("No device tokens available for admins at petrol pump ID: {}", petrolPumpId);
			}

			for (User admin : adminUsers) {
				UserNoticeMapping mapping = new UserNoticeMapping();
				mapping.setReceiverId(admin.getId());
				mapping.setSenderId(user.getId());
				mapping.setNotificationId(notificationDetails.getId());
				mapping.setIsRead(false);
				userNoticeMappingRepository.save(mapping);
			}
		}
	}

	private Integer saveFuelSale(FuelSaleRequest fuelSaleRequest, Integer petrolPumpId,Integer saleCalculationId) throws Exception {
//		FuelSale fuelSale = new FuelSale();
//		SaleCalculation saleCalculation = new SaleCalculation();
//		String dateStr = fuelSaleRequest.getDate();
//		String timeStr = fuelSaleRequest.getTime();
//		String dateTimeStr = dateStr + " " + timeStr;
//		DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
//		LocalDateTime parsedDateTime = LocalDateTime.parse(dateTimeStr, inputFormatter);
//		ZoneId istZone = ZoneId.of("Asia/Kolkata");
//		ZonedDateTime istZonedDateTime = parsedDateTime.atZone(ZoneOffset.UTC).withZoneSameInstant(istZone);
//		DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss");
//		String formattedIST = istZonedDateTime.format(outputFormatter);
//		fuelSale.setDate(formattedIST);
//		fuelSale.setPetrolPumpId(petrolPumpId);
//		fuelSale.setSalesCalculationId(saleCalculationId);
//
//		fuelSale.setReceiptCopy(
//				(fuelSaleRequest.getReceiptCopy() != null && !fuelSaleRequest.getReceiptCopy().isEmpty())
//						? uploadImageHelper.saveBase64Image(fuelSaleRequest.getReceiptCopy())
//						: null
//		);
//		fuelSale.setDispensingUnit(fuelSaleRequest.getDispensingUnit());
//
//		fuelSaleRepository.save(fuelSale);
//		return fuelSale.getId();

            String formattedDate = formatToIST(fuelSaleRequest.getDate(), fuelSaleRequest.getTime());

            FuelSale fuelSale = new FuelSale();
            fuelSale.setDate(formattedDate);
            fuelSale.setPetrolPumpId(petrolPumpId);
            fuelSale.setSalesCalculationId(saleCalculationId);
            fuelSale.setDispensingUnit(fuelSaleRequest.getDispensingUnit());

            fuelSale.setReceiptCopy(
                    (fuelSaleRequest.getReceiptCopy() != null && !fuelSaleRequest.getReceiptCopy().isEmpty())
                            ? uploadImageHelper.saveBase64Image(fuelSaleRequest.getReceiptCopy())
                            : null
            );

            fuelSaleRepository.save(fuelSale);
            return fuelSale.getId();

	}


    @Override
	public String storeStockData(Integer petrolPumpId, List<ClosingVolumeInput> closingVolumeInputs, String date) {
		for (ClosingVolumeInput input : closingVolumeInputs) {

			List<Integer> fuelStockIds = input.getFuelStockIds();
			List<Integer> tankNumbers = input.getTankNumbers();
			List<Double> closingVolumes = input.getClosingVolume();

			if (fuelStockIds == null || closingVolumes == null || fuelStockIds.size() != closingVolumes.size()) {
				throw new IllegalArgumentException("Mismatch between fuelStockIds and closingVolumes count.");
			}

			for (int i = 0; i < fuelStockIds.size(); i++) {
				Integer fuelStockId = fuelStockIds.get(i);
				Double closingVolume = closingVolumes.get(i);

				FuelStock fuelStock = fuelStockRepository.findById(fuelStockId)
						.orElseThrow(() -> new IllegalArgumentException("FuelStockId " + fuelStockId + " not found."));

				if (!fuelStock.getFuelType().equalsIgnoreCase(input.getFuelType())) {
					throw new IllegalArgumentException("FuelType mismatch for FuelStockId " + fuelStockId +
							". Expected: " + fuelStock.getFuelType() + ", Provided: " + input.getFuelType());
				}

				if (closingVolume == null || closingVolume < 0) {
					throw new IllegalArgumentException("Invalid closing volume for FuelStockId " + fuelStockId);
				}

				Integer tankNumber;
				List<Integer> validTankNumbers = fuelStockRepository.findTankNumberById(fuelStockId);

				if (validTankNumbers.size() == 1) {
					tankNumber = validTankNumbers.get(0);
				} else if (tankNumbers != null && i < tankNumbers.size()) {
					tankNumber = tankNumbers.get(i);
					if (!validTankNumbers.contains(tankNumber)) {
						throw new IllegalArgumentException("Invalid tank number " + tankNumber +
								" for FuelStockId " + fuelStockId);
					}
				} else {
					throw new IllegalArgumentException("Tank number required for FuelStockId " + fuelStockId);
				}

				Optional<FuelStockLog> existingLogOpt =
						fuelStockLogRepository.findTopByFuelStockIdAndTankNumberOrderByCreatedTimeDesc(fuelStockId, tankNumber, date);
				String formattedDate = date.replace('/','-');
				if (existingLogOpt.isPresent()) {
					FuelStockLog existingLog = existingLogOpt.get();
					existingLog.setCurrentStock(closingVolume);
					fuelStockLogRepository.save(existingLog);
				} else {
					FuelStockLog newLog = FuelStockLog.builder()
							.fuelStockId(fuelStockId)
							.currentStock(closingVolume)
                            .openingStock(fuelStock.getCurrentStock())
							.date(formattedDate)
							.tankNumber(tankNumber)
							.build();
					fuelStockLogRepository.save(newLog);
				}
				fuelStock.setCurrentStock(closingVolume);
				fuelStockRepository.save(fuelStock);
			}
		}
		return "Closing volume stored successfully.";
	}


	@Transactional
	public SalesDispensingUnitResponse getFuelSaleDetails(Integer petrolPumpId, String date) {
		SalesDispensingUnitResponse response = new SalesDispensingUnitResponse();
		List<Object[]> closingResults = fuelStockLogRepository.getClosingVolumeByFuelTypeAndDate(petrolPumpId, date);
		if (!closingResults.isEmpty()) {
			Map<String, ClosingVolumeResponse> grouped = new HashMap<>();
			for (Object[] obj : closingResults) {
				String fuelType = (String) obj[0];
				Double closingVolume = (Double) obj[1];
				Integer fuelStockId = (Integer) obj[2];
				Integer tankNumber = (Integer) obj[3];

				ClosingVolumeResponse closingVolumeResponse = grouped.getOrDefault(fuelType, new ClosingVolumeResponse());
				closingVolumeResponse.setFuelType(fuelType);

				if (closingVolumeResponse.getClosingVolume() == null)
					closingVolumeResponse.setClosingVolume(new ArrayList<>());
				if (closingVolumeResponse.getFuelStockIds() == null)
					closingVolumeResponse.setFuelStockIds(new ArrayList<>());
				if (closingVolumeResponse.getTankNumbers() == null)
					closingVolumeResponse.setTankNumbers(new ArrayList<>());

				closingVolumeResponse.getClosingVolume().add(closingVolume);
				closingVolumeResponse.getFuelStockIds().add(fuelStockId);
				closingVolumeResponse.getTankNumbers().add(tankNumber);

				grouped.put(fuelType, closingVolumeResponse);
			}
			response.setClosingVolumeResponses(new ArrayList<>(grouped.values()));
		}
		List<FuelSale> fuelSales = fuelSaleRepository.findAllByPetrolPumpIdAndDate(petrolPumpId, date);
		if (fuelSales.isEmpty()) {
			throw new RuntimeException("No fuel sales found for Petrol Pump ID: " + petrolPumpId + " on date: " + date);
		}

		Map<String, Set<Integer>> processedNozzles = new HashMap<>();
		List<DispensingUnitSalesDetailResponse> unitSalesResponses = new ArrayList<>();

		for (FuelSale fuelSale : fuelSales) {
			String unitNo = fuelSale.getDispensingUnit();
			processedNozzles.putIfAbsent(unitNo, new HashSet<>());

			List<Object[]> nozzleResults = nozzleReadingRepository.findSalesData(unitNo, date);
			List<DispensingUnitSaleResponse> saleResponses = new ArrayList<>();

			for (Object[] obj : nozzleResults) {
                Double fuelPrice = fuelDetailsRepository.findPricePerLitre((String) obj[7], petrolPumpId);
				Integer nozzleId = (Integer) obj[0];
				if (processedNozzles.get(unitNo).contains(nozzleId)) continue;
				processedNozzles.get(unitNo).add(nozzleId);

				DispensingUnitSaleResponse sale = new DispensingUnitSaleResponse();
				sale.setNozzleId(nozzleId);
				sale.setNozzleNumber((Integer) obj[6]);
				sale.setOpeningNozzleReading((Double) obj[1]);
				sale.setClosingNozzleReading((Double) obj[2]);
				sale.setSalesVolume(formatDouble((Double) obj[3]));
				sale.setSalesAmount(formatDouble((Double) obj[4]));
				sale.setFuelType((String) obj[7]); // now from nozzle table
                sale.setFuelPrice(fuelPrice);
				saleResponses.add(sale);
			}

			if (saleResponses.isEmpty()) continue;

            saleResponses.sort(Comparator.comparing(DispensingUnitSaleResponse::getNozzleNumber));
			DispensingUnitSalesDetailResponse unitResponse = new DispensingUnitSalesDetailResponse();
			unitResponse.setDispensingUnit(unitNo);
			unitResponse.setDispensingUnitSales(saleResponses);
			unitResponse.setReceiptCopy(null);
			unitResponse.setReceiptCopyFilePath(fuelSale.getReceiptCopy());
			if (fuelSale.getDate() != null && fuelSale.getDate().contains(" ")) {
				String[] parts = fuelSale.getDate().split(" ");
				if (parts.length == 2) {
					try {
						DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
						DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
						String formattedDate = LocalDate.parse(parts[0], inputFormatter).format(outputFormatter);
						unitResponse.setDate(formattedDate);
						unitResponse.setTime(parts[1]);
					} catch (Exception e) {
						unitResponse.setDate(parts[0]);
						unitResponse.setTime(parts[1]);
					}
				}
			}

			unitSalesResponses.add(unitResponse);
		}

		response.setDispensingUnitSalesDetailResponses(unitSalesResponses);
		return response;
	}
	private Double formatDouble(Double value) {
		if (value == null) return null;
		return Math.round(value * 100.0) / 100.0;
	}


//	@Override
//	public List<SalesPaymentResponse> getPaymentDetails(Integer petrolPumpId, String date) {
//		List<SalesPayment> payments = salesPaymentRepository.findByPetrolPumpIdAndDate(petrolPumpId, date);
//
//		return payments.stream().map(payment -> {
//			SalesPaymentResponse response = new SalesPaymentResponse();
//			response.setPaymentType(payment.getPaymentType());
//			response.setUtrNo(payment.getUtrNo());
//			response.setCarryForward(payment.getCarryForward());
//			response.setAmount(payment.getAmount());
//			response.setPaymentImageFile(payment.getPaymentImage());
//
//			try {
//				String filePath = uploadPath + File.separator + payment.getPaymentImage();
//				Path path = Paths.get(filePath);
//
//				if (!Files.exists(path)) {
//					System.err.println(EfuelConstants.FILE_NOT_FOUND+ path.toAbsolutePath());
//					response.setPaymentImage(null);
//				} else {
//					byte[] imageBytes = Files.readAllBytes(path);
//					String base64Image = Base64.getEncoder().encodeToString(imageBytes);
//					response.setPaymentImage(base64Image);
//				}
//
//
//			} catch (IOException e) {
//				System.err.println(EfuelConstants.ERROR_READING_PAYMENT_IMAGE_FILE + e.getMessage());
//				e.printStackTrace();
//				response.setPaymentImage(null);
//			}
//
//			return response;
//		}).collect(Collectors.toList());
//	}


	private static final Set<String> UPI_TYPES = Set.of(
			"Phone Pay",
			"Paytm",
			"Google Pay",
			"UPI Payments"
	);

	@Override
	public List<SalesPaymentResponse> getPaymentDetails(Integer petrolPumpId, String date) {

		List<SalesPayment> payments =
				salesPaymentRepository.findByPetrolPumpIdAndDate(petrolPumpId, date);

		List<SalesPaymentResponse> finalList = new ArrayList<>();

		SalesPaymentResponse upiResponse = new SalesPaymentResponse();
		upiResponse.setPaymentType("UPI Payments");
		upiResponse.setAmount(0.0);
		upiResponse.setCarryForward(0.0);
		upiResponse.setUpiBreakup(new LinkedHashMap<>());

		for (SalesPayment payment : payments) {

			String type = payment.getPaymentType();
			Double amt = payment.getAmount() == null ? 0 : payment.getAmount();
			Double cf  = payment.getCarryForward() == null ? 0 : payment.getCarryForward();

			// -------- UPI --------
			if (UPI_TYPES.contains(type)) {

				List<UpiPaymentDetailsResponse> list =
						upiResponse.getUpiBreakup()
								.computeIfAbsent(type, k -> new ArrayList<>());

				UpiPaymentDetailsResponse d = new UpiPaymentDetailsResponse();
				d.setPaymentId(payment.getId());
				d.setPaymentType(type);
				d.setAmount(amt);
				d.setCarryForward(cf);
				d.setImages(payment.getPaymentImage());

				list.add(d);

				// overall totals
				upiResponse.setAmount(upiResponse.getAmount() + amt);
				upiResponse.setCarryForward(upiResponse.getCarryForward() + cf);
			}
			// -------- NON-UPI --------
			else {
				SalesPaymentResponse r = new SalesPaymentResponse();
				r.setPaymentId(payment.getId());
				r.setPaymentType(type);
				r.setAmount(amt);
				r.setUtrNo(payment.getUtrNo());
				r.setCarryForward(cf);
				r.setPaymentImage(payment.getPaymentImage());

				finalList.add(r);
			}
		}

		if (!upiResponse.getUpiBreakup().isEmpty()) {
			finalList.add(upiResponse);
		}

		return finalList;
	}



//	@Override
//	public SummaryReportResponse getSummaryReport(Integer petrolPumpId, String date) {
//		SummaryReportResponse summaryReportResponse = new SummaryReportResponse();
//
//		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//		LocalDate localDate = LocalDate.parse(date, formatter);
//
//		Double openingBalance = fuelStockLogRepository.findOpeningBalanceByPetrolPumpIdAndDate(petrolPumpId, date);
//		summaryReportResponse.setOpeningBalance(openingBalance != null ? openingBalance : 0.0);
//
//		List<NozzleReading> fuelSales = nozzleReadingRepository.findByPetrolPumpIdAndDate(petrolPumpId, date);
//		List<FuelDetailsTable> fuelPrices = fuelDetailsTableRepository.findFuelPricesByDate(localDate);
//
//		List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();
//
//		if (!fuelSales.isEmpty() && !fuelPrices.isEmpty()) {
//			fuelSaleResponses = fuelSales.stream().map(sale -> {
//				FuelSaleResponse response = new FuelSaleResponse();
//
//				Nozzle nozzle = nozzleRepository.findById(sale.getNozzleId()).orElse(null);
//				if (nozzle == null) return null;
//				response.setFuelType(nozzle.getFuelType());
//
//				Integer tankNumber = fuelStockRepository.findTankNumberByFuelType(nozzle.getFuelType(), petrolPumpId);
//
//				String priceStr = fuelDetailsTableRepository.findPricePerLitre(nozzle.getFuelType(), petrolPumpId);
//				Double pricePerLitre = priceStr != null ? Double.parseDouble(priceStr) : 0.0;
//
//				Double saleAmount = sale.getSaleAmount() != null ? sale.getSaleAmount() : 0.0;
//
//				if (pricePerLitre <= 0 || saleAmount <= 0) return null;
//
//				response.setQuantity(saleAmount / pricePerLitre);
//				response.setSalesAmount(saleAmount);
//
//				return response;
//			}).filter(Objects::nonNull).collect(Collectors.toList());
//		}
//		summaryReportResponse.setFuelSaleResponses(fuelSaleResponses);
//
//		List<NonFuelSale> nonFuelSales = nonFuelSaleRepository.findByPetrolPumpIdAndSoldDate(petrolPumpId, date);
//		List<NonFuelSaleResponse> categoryResponses = new ArrayList<>();
//
//		if (nonFuelSales != null && !nonFuelSales.isEmpty()) {
//			Map<String, Map<String, List<NonFuelSale>>> groupedSales = nonFuelSales.stream()
//					.collect(Collectors.groupingBy(
//							NonFuelSale::getProductCategory,
//							Collectors.groupingBy(NonFuelSale::getProductType)
//					));
//			List<ProductTypeGroup> productTypeGroups = new ArrayList<>();
//
//			for (Map.Entry<String, Map<String, List<NonFuelSale>>> categoryEntry : groupedSales.entrySet()) {
//				String category = categoryEntry.getKey();
//				Map<String, List<NonFuelSale>> typeMap = categoryEntry.getValue();
//
//
//
//				for (Map.Entry<String, List<NonFuelSale>> typeEntry : typeMap.entrySet()) {
//					String productType = typeEntry.getKey();
//					System.err.println(productType);
//					List<NonFuelSaleProductDetailResponse> productList = typeEntry.getValue().stream()
//							.map(sale -> new NonFuelSaleProductDetailResponse(
//									sale.getProductName(),
//									sale.getUomQty(),
//									sale.getPaymentType(),
//									sale.getTotal()
//							))
//							.collect(Collectors.toList());
//					System.err.println(productList);
//					productTypeGroups.add(new ProductTypeGroup(productType, productList));
//
//				}
//				categoryResponses.add(new NonFuelSaleResponse(category, productTypeGroups));
//			}
//
//			summaryReportResponse.setNonFuelSaleResponses(categoryResponses);
//		}
//
//		Double onlinePayment = paymentRepository.findTotalByPetrolPumpIdAndDate(petrolPumpId, date);
//		summaryReportResponse.setOnlinePayment(onlinePayment != null ? onlinePayment : 0.0);
//
//		Double creditGivenExpenses = creditRepository.findTotalCreditGivenAmountByPetrolPumpIdAndDate(petrolPumpId, localDate);
//		summaryReportResponse.setCreditGivenAndExpenses(creditGivenExpenses != null ? creditGivenExpenses : 0.0);
//
//		Double expenses = expenseRepository.findTotalByPetrolPumpIdAndExpenseDate(petrolPumpId, date);
//		summaryReportResponse.setExpenses(expenses != null ? expenses : 0.0);
//
//		Double totalFuelSales = fuelSaleResponses.stream()
//				.mapToDouble(res -> res.getSalesAmount() != null ? res.getSalesAmount() : 0.0)
//				.sum();
//		summaryReportResponse.setTotal(totalFuelSales);
//
//		double onlinePaymentWithoutTotal = (onlinePayment != null ? onlinePayment : 0.0) - totalFuelSales;
//		summaryReportResponse.setOnlinePaymentWithoutTotal(onlinePaymentWithoutTotal);
//
//		return summaryReportResponse;
//	}
//



//	@Override
//	public SummaryReportResponse getSummaryReport(Integer petrolPumpId, String date) {
//		SummaryReportResponse summaryReportResponse = new SummaryReportResponse();
//
//		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//		LocalDate localDate = LocalDate.parse(date, formatter);
//		LocalDateTime startOfDay = localDate.atStartOfDay();
//		LocalDateTime endOfDay = localDate.atTime(LocalTime.MAX);
//
//		Double openingBalance = fuelStockLogRepository.findOpeningBalanceByPetrolPumpIdAndDate(petrolPumpId, startOfDay, endOfDay);
//		summaryReportResponse.setOpeningBalance(openingBalance != null ? openingBalance : 0.0);
//
//		List<Object[]> fuelSales = nozzleReadingRepository.findByPetrolPumpIdAndDate(petrolPumpId, date);
//		Map<String, Double> fuelTypeToAmount = new HashMap<>();
//
//
//		if (fuelSales != null) {
//			for (Object[] row : fuelSales) {
//				Double saleAmount = (Double) row[0];
//				Integer nozzleId = (Integer) row[1];
//
//				Optional<Nozzle> nozzleOpt = nozzleRepository.findById(nozzleId);
//				if (nozzleOpt.isEmpty()) {
//					System.out.println(EfuelConstants.NOZZLE_NOT_FOUND_FOR_ID + nozzleId);
//					continue;
//				}
//
//				String fuelType = nozzleOpt.get().getFuelType();
//				fuelTypeToAmount.merge(fuelType, saleAmount, Double::sum);
//			}
//		}
//
//		List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();
//
//		for (Map.Entry<String, Double> entry : fuelTypeToAmount.entrySet()) {
//			String fuelType = entry.getKey();
//			Double totalSaleAmount = entry.getValue();
//
//			List<String> priceList = fuelDetailsTableRepository.findLatestPriceByFuelType(fuelType, petrolPumpId);
//			if (priceList == null || priceList.isEmpty()) {
//				System.out.println(EfuelConstants.INVALID_OR_MISSING_PRICE_FOR_FUEL_TYPE + fuelType);
//				continue;
//			}
//
//			Double fuelPrice = Double.parseDouble(priceList.get(0));
//			if (fuelPrice <= 0) {
//				System.out.println(EfuelConstants.INVALID_OR_MISSING_PRICE_FOR_FUEL_TYPE + fuelType);
//				continue;
//			}
//
//			FuelSaleResponse response = new FuelSaleResponse();
//			response.setFuelType(fuelType);
//			response.setSalesAmount(roundToTwoDecimals(totalSaleAmount));
//			response.setQuantity(roundToTwoDecimals(totalSaleAmount / fuelPrice));
//			fuelSaleResponses.add(response);
//		}
//		summaryReportResponse.setFuelSaleResponses(fuelSaleResponses);
//
//		List<NonFuelSale> nonFuelSales = nonFuelSaleRepository.findByPetrolPumpIdAndSoldDate(petrolPumpId, date);
//		List<NonFuelSaleResponse> nonFuelSaleResponses = new ArrayList<>();
//
//		if (nonFuelSales != null && !nonFuelSales.isEmpty()) {
//			Map<String, NonFuelSaleResponse> groupedMap = new LinkedHashMap<>();
//			for (NonFuelSale sale : nonFuelSales) {
//				String key = sale.getProductCategory() + "-" + sale.getPaymentType();
//				groupedMap.computeIfAbsent(key, k -> new NonFuelSaleResponse(
//						sale.getId(), sale.getProductCategory(), sale.getUomQty(),
//						sale.getPaymentType(), sale.getTotal()
//				));
//
//				NonFuelSaleResponse existing = groupedMap.get(key);
//				existing.setUomQty(roundToTwoDecimals(existing.getUomQty() + sale.getUomQty()));
//				existing.setTotal(existing.getTotal() + sale.getTotal());
//			}
//			nonFuelSaleResponses = new ArrayList<>(groupedMap.values());
//		}
//		summaryReportResponse.setNonFuelSaleResponses(nonFuelSaleResponses);
//
//		String paymentDate = date.replace("-", "/");
//		Double onlinePayment = salesPaymentRepository.findTotalByPetrolPumpIdAndDate(petrolPumpId, paymentDate);
//		summaryReportResponse.setOnlinePayment(onlinePayment != null ? onlinePayment : 0.0);
//
//		List<CreditGivenResponse> creditGivenResponses = creditRepository.findSaleCreditGivenByPumpAndDate(petrolPumpId, date);
//		Double totalCreditGiven = creditGivenResponses.stream()
//				.mapToDouble(res -> res.getAmount() != null ? -Math.abs(res.getAmount()) : 0.0)
//				.sum();
//		summaryReportResponse.setCreditGiven(totalCreditGiven);
//
//		Double expenses = expenseRepository.findTotalByPetrolPumpIdAndExpenseDate(petrolPumpId, date);
//		summaryReportResponse.setExpenses(expenses != null ? -Math.abs(expenses) : 0.0);
//
//		Double creditPayment = paymentRepository.getSaleApprovedPaymentsByDate(date, petrolPumpId);
//		summaryReportResponse.setCreditPaymentReceived(creditPayment != null ? Math.max(creditPayment, 0.0) : 0.0);
//
//		Double closingVolume = saleCalculationRepository.findClosingBalanceByPumpIdAndDate(petrolPumpId, date,EfuelConstants.APPROVED);
//		summaryReportResponse.setClosingBalance(closingVolume != null ? closingVolume : 0.0);
//
//		double totalFuelSales = fuelSaleResponses.stream()
//				.mapToDouble(res -> res.getSalesAmount() != null ? res.getSalesAmount() : 0.0)
//				.sum();
//
//		double totalNonFuelSales = nonFuelSaleResponses.stream()
//				.mapToDouble(res -> res.getTotal() != null ? res.getTotal() : 0.0)
//				.sum();
//
//		double finalTotal = totalFuelSales + totalNonFuelSales
//				+ summaryReportResponse.getOnlinePayment()
//				+ summaryReportResponse.getCreditGiven()
//				+ summaryReportResponse.getExpenses();
//
//		summaryReportResponse.setTotal(Math.max(finalTotal, 0.0));
//		summaryReportResponse.setOnlinePaymentWithoutTotal(finalTotal - summaryReportResponse.getOnlinePayment());
//
//		return summaryReportResponse;
//	}

	private double roundToTwoDecimals(double value) {
		return Math.round(value * 100.0) / 100.0;
	}

//	@Override
//	public SummaryReportResponse getSummaryReport(Integer petrolPumpId, String date) {
//		SummaryReportResponse summaryReportResponse = new SummaryReportResponse();
//		LocalDate yesterday = LocalDate.now().minusDays(1);
//		LocalDateTime startOfYesterday = yesterday.atStartOfDay();
//		LocalDateTime endOfYesterday = yesterday.atTime(LocalTime.MAX);
//
//		List<Double> balances = saleCalculationRepository.findPreviousClosingBalance(petrolPumpId, date);
//		Double openingBalance = balances.isEmpty() ? 0.0 : balances.get(0);
//		summaryReportResponse.setOpeningBalance(openingBalance != null ? openingBalance : 0.0);
//
//		List<Object[]> fuelSales = nozzleReadingRepository.findFuelSalesWithFuelType(petrolPumpId, date);
//		Map<String, Double> fuelTypeToAmount = new HashMap<>();
//		Map<String, Double> fuelTypeToVolume = new HashMap<>();
//
//		if (fuelSales != null) {
//			for (Object[] row : fuelSales) {
//				Double saleAmount = row[0] != null ? ((Number) row[0]).doubleValue() : 0.0;
//				Double saleVolume = row[1] != null ? ((Number) row[1]).doubleValue() : 0.0;
//				String fuelType = (String) row[2];
//
//				fuelTypeToAmount.merge(fuelType, saleAmount, Double::sum);
//				fuelTypeToVolume.merge(fuelType, saleVolume, Double::sum);
//			}
//		}
//
//		List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();
//		for (String fuelType : fuelTypeToAmount.keySet()) {
//			FuelSaleResponse response = new FuelSaleResponse();
//			response.setFuelType(fuelType);
//			response.setSalesAmount(roundToTwoDecimals(fuelTypeToAmount.get(fuelType)));
//			response.setQuantity(roundToTwoDecimals(fuelTypeToVolume.get(fuelType)));
//			fuelSaleResponses.add(response);
//		}
//
//		summaryReportResponse.setFuelSaleResponses(fuelSaleResponses);
//
//		List<NonFuelSale> nonFuelSales = nonFuelSaleRepository.findByPetrolPumpIdAndSoldDate(petrolPumpId, date);
//		List<NonFuelSaleResponse> nonFuelSaleResponses = new ArrayList<>();
//
//		if (nonFuelSales != null && !nonFuelSales.isEmpty()) {
//			Map<String, NonFuelSaleResponse> groupedMap = new LinkedHashMap<>();
//			for (NonFuelSale sale : nonFuelSales) {
//				String key = sale.getProductCategory() + "-" + sale.getPaymentType();
//				groupedMap.computeIfAbsent(key, k -> new NonFuelSaleResponse(
//						sale.getId(), sale.getProductCategory(), sale.getUomQty(),
//						sale.getPaymentType(), sale.getTotal()
//				));
//
//				NonFuelSaleResponse existing = groupedMap.get(key);
//				existing.setUomQty(roundToTwoDecimals(existing.getUomQty() + sale.getUomQty()));
//				existing.setTotal(existing.getTotal() + sale.getTotal());
//			}
//			nonFuelSaleResponses = new ArrayList<>(groupedMap.values());
//		}
//		summaryReportResponse.setNonFuelSaleResponses(nonFuelSaleResponses);
//		String paymentDate = date.replace("-", "/");
//		Double onlinePayment = salesPaymentRepository.findTotalByPetrolPumpIdAndDate(petrolPumpId, paymentDate);
//		List<CreditGivenResponse> creditGivenResponses = creditRepository.findSaleCreditGivenByPumpAndDate(petrolPumpId, date);
//		Double totalCreditGiven = creditGivenResponses.stream()
//				.mapToDouble(res -> res.getAmount() != null ? -Math.abs(res.getAmount()) : 0.0)
//				.sum();
//		summaryReportResponse.setCreditGiven(totalCreditGiven);
//
//		Double expenses = expenseRepository.findTotalByPetrolPumpIdAndExpenseDate(petrolPumpId, date);
//		summaryReportResponse.setExpenses(expenses != null ? -Math.abs(expenses) : 0.0);
//
//		List<Object[]> payments = paymentRepository.getSaleApprovedPaymentsByDate(date, petrolPumpId);
//
//		double totalPayments = 0.0;
//		double onlinePayments = 0.0;
//
//		if (payments != null) {
//			for (Object[] row : payments) {
//				String paymentType = (String) row[0];
//				Double amount = row[1] != null ? ((Number) row[1]).doubleValue() : 0.0;
//
//				totalPayments += amount;
//
//				if (EfuelConstants.ONLINE_PAYMENT.equalsIgnoreCase(paymentType)) {
//					onlinePayments += amount;
//				}
//			}
//		}
//
//		double netPayments = totalPayments - onlinePayments;
//		summaryReportResponse.setCreditPaymentReceived(roundToTwoDecimals(netPayments));
//
//		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//		LocalDate localDate = LocalDate.parse(date, formatter);
//
// Convert to java.sql.Date for repository
//		java.sql.Date sqlDate = java.sql.Date.valueOf(localDate);
//
//		Double advanceSalary = advanceSalaryRepository.findTotalByDateAndPetrolPumpId(sqlDate, petrolPumpId);
//		summaryReportResponse.setAdvanceSalary(advanceSalary);
//
//
//
//		Double closingVolume = saleCalculationRepository.findClosingBalanceByPumpIdAndDate(petrolPumpId, date, EfuelConstants.APPROVED);
//		summaryReportResponse.setClosingBalance(closingVolume != null ? closingVolume : 0.0);
//
//		double totalFuelSales = fuelSaleResponses.stream()
//				.mapToDouble(res -> res.getSalesAmount() != null ? res.getSalesAmount() : 0.0)
//				.sum();
//
//		double totalNonFuelSales = nonFuelSaleResponses.stream()
//				.mapToDouble(res -> res.getTotal() != null ? res.getTotal() : 0.0)
//				.sum();
//
//		double finalTotal = openingBalance
//				+ totalFuelSales
//				+ totalNonFuelSales
//				- Math.abs(summaryReportResponse.getCreditGiven())
//				+ summaryReportResponse.getCreditPaymentReceived()
//				- Math.abs(summaryReportResponse.getExpenses());
//
//		summaryReportResponse.setClosingBalance(roundToTwoDecimals(finalTotal));
//		return summaryReportResponse;
//	}
//
//


	@Override
	public SummaryReportResponse getSummaryReport(Integer petrolPumpId, String date) {
		SummaryReportResponse summaryReportResponse = new SummaryReportResponse();

		// ---- Opening balance ----
        Double openingBalance = saleCalculationRepository.findTodayOpeningBalance(petrolPumpId, date);
		openingBalance = openingBalance != null ? openingBalance : 0.0;
		summaryReportResponse.setOpeningBalance(openingBalance);

		// ---- Fuel Sales ----
		List<Object[]> fuelSales = nozzleReadingRepository.findFuelSalesWithFuelType(petrolPumpId, date);
		Map<String, Double> fuelTypeToAmount = new HashMap<>();
		Map<String, Double> fuelTypeToVolume = new HashMap<>();

		if (fuelSales != null) {
			for (Object[] row : fuelSales) {
				Double saleAmount = row[0] != null ? ((Number) row[0]).doubleValue() : 0.0;
				Double saleVolume = row[1] != null ? ((Number) row[1]).doubleValue() : 0.0;
				String fuelType = (String) row[2];

				fuelTypeToAmount.merge(fuelType, saleAmount, Double::sum);
				fuelTypeToVolume.merge(fuelType, saleVolume, Double::sum);
			}
		}

		List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();
		for (String fuelType : fuelTypeToAmount.keySet()) {
			FuelSaleResponse response = new FuelSaleResponse();
			response.setFuelType(fuelType);
			response.setSalesAmount(roundToTwoDecimals(fuelTypeToAmount.get(fuelType)));
			response.setQuantity(roundToTwoDecimals(fuelTypeToVolume.get(fuelType)));
			fuelSaleResponses.add(response);
		}
		summaryReportResponse.setFuelSaleResponses(fuelSaleResponses);

		// ---- Non-Fuel Sales ----
        List<NonFuelSale> nonFuelSales = nonFuelSaleRepository.findByPetrolPumpIdAndSoldDate(petrolPumpId, date);
        System.err.println("nonFuelSales: " + nonFuelSales);

        List<NonFuelSaleResponse> nonFuelSaleResponses = new ArrayList<>();

        if (nonFuelSales != null && !nonFuelSales.isEmpty()) {
            Map<String, NonFuelSaleResponse> groupedMap = new LinkedHashMap<>();

            for (NonFuelSale sale : nonFuelSales) {
                String key = sale.getProductCategory() + "-" + sale.getPaymentType();

                if (!groupedMap.containsKey(key)) {
                    // First time seeing this category+paymentType → create new entry
                    groupedMap.put(key, new NonFuelSaleResponse(
                            sale.getId(),
                            sale.getProductCategory(),
                            sale.getUomQty(),
                            sale.getPaymentType(),
                            sale.getTotal()
                    ));
                } else {
                    // Already exists → aggregate quantities and totals
                    NonFuelSaleResponse existing = groupedMap.get(key);
                    existing.setUomQty(roundToTwoDecimals(existing.getUomQty() + sale.getUomQty()));
                    existing.setTotal(roundToTwoDecimals(existing.getTotal() + sale.getTotal()));
                }
            }

            nonFuelSaleResponses = new ArrayList<>(groupedMap.values());
        }

        summaryReportResponse.setNonFuelSaleResponses(nonFuelSaleResponses);

		// ---- Credit Given ----
		List<CreditGivenResponse> creditGivenResponses = creditRepository.findSaleCreditGivenByPumpAndDate(petrolPumpId, date);
		Double totalCreditGiven = creditGivenResponses.stream()
				.mapToDouble(res -> res.getAmount() != null ? res.getAmount() : 0.0)
				.sum();
		summaryReportResponse.setCreditGiven(totalCreditGiven);

		// ---- Expenses ----
		Double expenses = expenseRepository.findTotalByPetrolPumpIdAndExpenseDate(petrolPumpId, date,EfuelConstants.APPROVED);
		summaryReportResponse.setExpenses(expenses != null ? expenses : 0.0);

		// ---- Advance Salary ----
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
		LocalDate localDate = LocalDate.parse(date, formatter);
		java.sql.Date sqlDate = java.sql.Date.valueOf(localDate);

		Double advanceSalary = advanceSalaryRepository.findTotalByDateAndPetrolPumpId(sqlDate, petrolPumpId);
		summaryReportResponse.setAdvanceSalary(advanceSalary != null ? advanceSalary : 0.0);

		// ---- Payments ---- (Only cash considered as credit payment received)
		List<Object[]> payments = paymentRepository.getSaleApprovedPaymentsByDate(date, petrolPumpId);
		double creditPaymentCash = 0.0;

		if (payments != null) {
			for (Object[] row : payments) {
				String paymentType = (String) row[0];
				Double amount = row[1] != null ? ((Number) row[1]).doubleValue() : 0.0;

				if (EfuelConstants.CASH.equalsIgnoreCase(paymentType)) {
					creditPaymentCash += amount;
				}
			}
		}
		summaryReportResponse.setCreditPaymentReceived(roundToTwoDecimals(creditPaymentCash));

		// ---- Calculate totals ----
		double totalFuelSales = fuelSaleResponses.stream()
				.mapToDouble(res -> res.getSalesAmount() != null ? res.getSalesAmount() : 0.0)
				.sum();
		double totalNonFuelSales = nonFuelSaleResponses.stream()
				.mapToDouble(res -> res.getTotal() != null ? res.getTotal() : 0.0)
				.sum();

		Double salesPayment = salesPaymentRepository.findTotalByPetrolPumpIdAndDate(petrolPumpId, date);
		salesPayment = salesPayment != null ? salesPayment : 0.0;


		Double carryForwardAmount = salesPaymentRepository.findCarryForwardByPetrolPumpIdAndDate(petrolPumpId, date);

		// ✅ Total Sale formula you asked
		double totalSale = openingBalance
				+ totalFuelSales
				+ totalNonFuelSales
				- (expenses != null ? expenses : 0.0)
				+ creditPaymentCash
				- totalCreditGiven
				- (advanceSalary != null ? advanceSalary : 0.0);

		summaryReportResponse.setTotalSale(roundToTwoDecimals(totalSale));

		// ---- Total Payments ----
		double totalPayment = creditPaymentCash; // only cash

		// ---- Closing Balance ----
		double closingBalance = totalSale-salesPayment - carryForwardAmount;
        System.err.println("closingBalance: " + closingBalance);
		summaryReportResponse.setTotalPayment(salesPayment+carryForwardAmount);
		summaryReportResponse.setClosingBalance(roundToTwoDecimals(closingBalance));

		return summaryReportResponse;
	}


	@Transactional(rollbackOn = Exception.class)
	@Override
	public String editSalesCalculation(Integer petrolPumpId, Integer userId, Integer salesCalculationId, SalesCalculationInput salesCalculationInput) throws Exception {


		Optional<SaleCalculation> existingCalculationOpt = saleCalculationRepository.findById(salesCalculationId);
		if (existingCalculationOpt.isEmpty()) {
			throw new RuntimeException(EfuelConstants.SALES_CALCULATION_NOT_FOUND_FOR_ID + salesCalculationId);
		}

		if (userId == null || userId <= 0) {
			throw new IllegalArgumentException(EfuelConstants.INVALID_USER_ID);
		}
		User user = userRepository.findById(userId)
				.orElseThrow(() -> new IllegalArgumentException(EfuelConstants.USER_NOT_FOUND + userId));

		if (user.getRole().getRoleName().toString().equalsIgnoreCase("Admin")){

			for (FuelSaleRequest fuelSaleRequest : salesCalculationInput.getFuelSaleRequests()) {

                String dispensingUnitNo = fuelSaleRequest.getDispensingUnit();

                if (fuelSaleRequest.getReceiptCopy() != null && !fuelSaleRequest.getReceiptCopy().isEmpty()) {
                    Optional<FuelSale> fuelSaleOpt = fuelSaleRepository.findByDispensingUnitAndSalesCalculationId(
                            dispensingUnitNo, existingCalculationOpt.get().getId());
                    if (fuelSaleOpt.isPresent()) {
                        if (fuelSaleOpt.get().getReceiptCopy().equalsIgnoreCase(fuelSaleRequest.getReceiptCopy())){
                            continue;
                        }
                        String receiptFileName = uploadImageHelper.saveBase64Image(fuelSaleRequest.getReceiptCopy());

                        FuelSale fuelSale = fuelSaleOpt.get();
                        fuelSale.setReceiptCopy(receiptFileName);
                        fuelSaleRepository.save(fuelSale);
                    } else {
                        throw new RuntimeException(EfuelConstants.NO_FUEL_SALE_FOUND_FOR_DISPENSING_UNIT + dispensingUnitNo);
                    }
                }
//                Integer fuelSaleId = saveFuelSale(fuelSaleRequest, petrolPumpId, existingCalculationOpt.get().getId());
				List<Nozzle> nozzles = Optional.ofNullable(nozzleRepository.findByDispensingUnitNo(dispensingUnitNo))
						.orElse(Collections.emptyList());

				if (nozzles.isEmpty()) {
					throw new IllegalArgumentException(EfuelConstants.NO_NOZZLE_FOUND_FOR_DISPENSING + dispensingUnitNo);
				}

				Set<Integer> validNozzleIds = nozzles.stream().map(Nozzle::getId).collect(Collectors.toSet());

				for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
					if (!validNozzleIds.contains(reading.getNozzleId())) {
						throw new IllegalArgumentException(EfuelConstants.INVALID_NOZZLE_ID + reading.getNozzleId() +
								EfuelConstants.FOR_DISPENSING_UNIT + dispensingUnitNo);
					}

					Optional<NozzleReading> existingReadingOpt = nozzleReadingRepository.findBySalesCalculationIdAndNozzleId(salesCalculationId, reading.getNozzleId());

					if (existingReadingOpt.isPresent()) {
						NozzleReading existingReading = existingReadingOpt.get();
						existingReading.setOpeningReading(reading.getOpeningReading());
						existingReading.setClosingReading(reading.getClosingReading());
						existingReading.setSaleVolume(reading.getSaleVolume());
						existingReading.setSaleAmount(reading.getSaleAmount());

						nozzleReadingRepository.save(existingReading);
					} else {
						throw new RuntimeException(EfuelConstants.NO_NOZZLE_READING_FOUND_FOR_ID + reading.getNozzleId());
					}
				}
			}

            // ✅ Handle Sale Payments safely
			if (salesCalculationInput.getSalePaymentInputs() != null) {
				salesCalculationInput.getSalePaymentInputs().forEach(payment -> {
					Optional<SalesPayment> existingPaymentOpt =
							salesPaymentRepository.findBySalesCalculationIdAndPaymentType(salesCalculationId, payment.getPaymentType());
					System.err.println("Payment Type: " + payment.getPaymentType() + ", Amount: " + payment.getAmount());

					if (existingPaymentOpt.isPresent()) {
						SalesPayment existingPayment = existingPaymentOpt.get();
						existingPayment.setAmount(payment.getAmount());

						// ✅ Fix: save image only if NOT empty
						if (payment.getPaymentImage() != null && !payment.getPaymentImage().isEmpty()) {
							if (isBase64Image(payment.getPaymentImage())) {
								try {
									existingPayment.setPaymentImage(uploadImageHelper.saveBase64Image(payment.getPaymentImage()));
								} catch (Exception e) {
									throw new RuntimeException(e);
								}
							}
						}

						salesPaymentRepository.save(existingPayment);
					} else {
						throw new RuntimeException(EfuelConstants.NO_PAYMENT_FOUND_FOR_TYPE + payment.getPaymentType());
					}
				});
			}

            // ✅ Handle UPI Payments safely
			if (salesCalculationInput.getUpiPaymentInputs() != null) {
				salesCalculationInput.getUpiPaymentInputs().forEach(upiPayment -> {
//					Optional<SalesPayment> existingUpiPaymentOpt =
//							salesPaymentRepository.findBySalesCalculationIdAndPaymentType(salesCalculationId, upiPayment.getPaymentType());

					System.err.println("UPI Payment ID: " + upiPayment.getPaymentId() + ", Type: " + upiPayment.getPaymentType() + ", Amount: " + upiPayment.getAmount());

					Optional<SalesPayment> existingUpiPaymentOpt = salesPaymentRepository.findById(upiPayment.getPaymentId());

					if (existingUpiPaymentOpt.isPresent()) {
						System.err.println("Inside Admin UPI payment update. Payment ID: " + upiPayment.getPaymentId() + ", Type: " + upiPayment.getPaymentType() + ", Amount: " + upiPayment.getAmount());

						SalesPayment existingUpiPayment = existingUpiPaymentOpt.get();
						existingUpiPayment.setAmount(upiPayment.getAmount());
						existingUpiPayment.setCarryForward(upiPayment.getCarryForward());

						if (upiPayment.getPaymentImage() != null && !upiPayment.getPaymentImage().isEmpty()) {
							if (isBase64Image(upiPayment.getPaymentImage())) {
								try {
									existingUpiPayment.setPaymentImage(uploadImageHelper.saveBase64Image(upiPayment.getPaymentImage()));
								} catch (Exception e) {
									throw new RuntimeException(e);
								}
							}
						}

						salesPaymentRepository.save(existingUpiPayment);
					} else {
						throw new RuntimeException(EfuelConstants.NO_UPI_PAYMENT_FOUND_FOR_ID + upiPayment.getPaymentType());
					}
				});
			}

			SaleCalculation saleCalculation = existingCalculationOpt.get();
			saleCalculation.setStatus(EfuelConstants.APPROVED);
			saleCalculation.setClosingBalance(salesCalculationInput.getTotalAmount());
			saleCalculationRepository.save(saleCalculation);
			return EfuelConstants.SALES_CALCULATION_UPDATED_SUCCESSFULLY;
		}
		else if (user.getRole().getRoleName().toString().equalsIgnoreCase("Manager")){

			for (FuelSaleRequest fuelSaleRequest : salesCalculationInput.getFuelSaleRequests()) {
				String dispensingUnitNo = fuelSaleRequest.getDispensingUnit();
                if (fuelSaleRequest.getReceiptCopy() != null && !fuelSaleRequest.getReceiptCopy().isEmpty()) {
                    String receiptFileName = uploadImageHelper.saveBase64Image(fuelSaleRequest.getReceiptCopy());
                    Optional<FuelSale> fuelSaleOpt = fuelSaleRepository.findByDispensingUnitAndSalesCalculationId(
                            dispensingUnitNo, existingCalculationOpt.get().getId());
                    if (fuelSaleOpt.isPresent()) {
                        FuelSale fuelSale = fuelSaleOpt.get();
                        fuelSale.setReceiptCopy(receiptFileName);
                        fuelSaleRepository.save(fuelSale);
                    } else {
                        throw new RuntimeException(EfuelConstants.NO_FUEL_SALE_FOUND_FOR_DISPENSING_UNIT + dispensingUnitNo);
                    }
                }
				List<Nozzle> nozzles = Optional.ofNullable(nozzleRepository.findByDispensingUnitNo(dispensingUnitNo))
						.orElse(Collections.emptyList());

				if (nozzles.isEmpty()) {
					throw new IllegalArgumentException(EfuelConstants.NO_NOZZLE_FOUND_FOR_DISPENSING + dispensingUnitNo);
				}

				Set<Integer> validNozzleIds = nozzles.stream().map(Nozzle::getId).collect(Collectors.toSet());

				for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
					if (!validNozzleIds.contains(reading.getNozzleId())) {
						throw new IllegalArgumentException(EfuelConstants.INVALID_NOZZLE_ID + reading.getNozzleId() +
								EfuelConstants.FOR_DISPENSING_UNIT + dispensingUnitNo);
					}

					Optional<NozzleReading> existingReadingOpt = nozzleReadingRepository.findBySalesCalculationIdAndNozzleId(salesCalculationId, reading.getNozzleId());

					if (existingReadingOpt.isPresent()) {
						NozzleReading existingReading = existingReadingOpt.get();
						existingReading.setOpeningReading(reading.getOpeningReading());
						existingReading.setClosingReading(reading.getClosingReading());
						existingReading.setSaleVolume(reading.getSaleVolume());
						existingReading.setSaleAmount(reading.getSaleAmount());

						nozzleReadingRepository.save(existingReading);
					} else {
						throw new RuntimeException(EfuelConstants.NO_NOZZLE_READING_FOUND_FOR_ID + reading.getNozzleId());
					}
				}
			}

			salesCalculationInput.getSalePaymentInputs().forEach(payment -> {
				Optional<SalesPayment> existingPaymentOpt = salesPaymentRepository.findBySalesCalculationIdAndPaymentType(salesCalculationId, payment.getPaymentType());

				if (existingPaymentOpt.isPresent()) {
					SalesPayment existingPayment = existingPaymentOpt.get();
					existingPayment.setAmount(payment.getAmount());

					if (payment.getPaymentImage() != null && !payment.getPaymentImage().isEmpty()) {

						if (isBase64Image(payment.getPaymentImage())) {
							try {
								existingPayment.setPaymentImage(uploadImageHelper.saveBase64Image(payment.getPaymentImage()));
							} catch (Exception e) {
								throw new RuntimeException(e);
							}
						}
                    }

					salesPaymentRepository.save(existingPayment);
				} else {
					throw new RuntimeException(EfuelConstants.NO_PAYMENT_FOUND_FOR_TYPE + payment.getPaymentType());
				}
			});

			Optional.ofNullable(salesCalculationInput.getUpiPaymentInputs())
					.orElse(Collections.emptyList())
					.forEach(upiPayment -> {
//						Optional<SalesPayment> existingUpiPaymentOpt =
//								salesPaymentRepository.findBySalesCalculationIdAndPaymentType(salesCalculationId, upiPayment.getPaymentType());
						Optional<SalesPayment> existingUpiPaymentOpt = salesPaymentRepository.findById(upiPayment.getPaymentId());


						if (existingUpiPaymentOpt.isPresent()) {
							System.err.println("Inside manager UPI payment update. Payment ID: " + upiPayment.getPaymentId() + ", Type: " + upiPayment.getPaymentType() + ", Amount: " + upiPayment.getAmount());
							SalesPayment existingUpiPayment = existingUpiPaymentOpt.get();
							existingUpiPayment.setAmount(upiPayment.getAmount());
							existingUpiPayment.setCarryForward(upiPayment.getCarryForward());

							if (upiPayment.getPaymentImage() != null && !upiPayment.getPaymentImage().isEmpty()) {

								if (isBase64Image(upiPayment.getPaymentImage())) {
									try {
										existingUpiPayment.setPaymentImage(uploadImageHelper.saveBase64Image(upiPayment.getPaymentImage()));
									} catch (Exception e) {
										throw new RuntimeException(e);
									}
								}
                            }

							salesPaymentRepository.save(existingUpiPayment);
						} else {
							throw new RuntimeException(EfuelConstants.NO_UPI_PAYMENT_FOUND_FOR_ID + upiPayment.getPaymentType());
						}
					});
			SaleCalculation saleCalculation = existingCalculationOpt.get();
			saleCalculation.setStatus(EfuelConstants.PENDING);
			saleCalculation.setClosingBalance(salesCalculationInput.getTotalAmount());
			saleCalculationRepository.save(saleCalculation);
			return EfuelConstants.SALES_CALCULATION_UPDATED_SUCCESSFULLY;
		}
		throw new RuntimeException("User have no access to edit sales calculation");
	}



	private boolean isBase64Image(String value) {
		return value != null && value.startsWith("data:image");
	}
//	@Override
//	public String editStockData(Integer petrolPumpId, List<ClosingVolumeInput> closingVolumeInputs, String date) {
//        System.err.println("editStockData called with date: " + date);
//		for (ClosingVolumeInput input : closingVolumeInputs) {
//
//			List<Integer> fuelStockIds = input.getFuelStockIds();
//			List<Integer> tankNumbers = input.getTankNumbers();
//			List<Double> closingVolumes = input.getClosingVolume();
//
//
//			if (fuelStockIds == null || closingVolumes == null || fuelStockIds.size() != closingVolumes.size()) {
//				throw new IllegalArgumentException(EfuelConstants.MISSMATCH_BETWEEN_FUEL_STOCK_IDS_CLOSING_VOLUME_COUNT);
//			}
//
//			for (int i = 0; i < fuelStockIds.size(); i++) {
//				Integer fuelStockId = fuelStockIds.get(i);
//                System.err.println("Processing fuelStockId: " + fuelStockId);
//				Double closingVolume = closingVolumes.get(i);
//                System.err.println("Closing volume: " + closingVolume);
//
//				FuelStock fuelStock = fuelStockRepository.findById(fuelStockId)
//						.orElseThrow(() -> new IllegalArgumentException(EfuelConstants.FUEL_STOCK_ID + fuelStockId + EfuelConstants.NOT_FOUND));
//
//				if (!fuelStock.getFuelType().equalsIgnoreCase(input.getFuelType())) {
//					throw new IllegalArgumentException(EfuelConstants.FUEL_TYPE_MISMATCH_FOR_FUEL_STOCK_ID + fuelStockId +
//							EfuelConstants.EXPECTED + fuelStock.getFuelType() + EfuelConstants.PROVIDED + input.getFuelType());
//				}
//
//				if (closingVolume == null || closingVolume < 0) {
//					throw new IllegalArgumentException(EfuelConstants.INVALID_FUEL_TYPE_FOR_CLOSING_VOLUME + fuelStockId);
//				}
//
//				Integer tankNumber;
//				List<Integer> validTankNumbers = fuelStockRepository.findTankNumberById(fuelStockId);
//
//				if (validTankNumbers.size() == 1) {
//					tankNumber = validTankNumbers.get(0);
//				} else if (tankNumbers != null && i < tankNumbers.size()) {
//					tankNumber = tankNumbers.get(i);
//
//					if (!validTankNumbers.contains(tankNumber)) {
//						throw new IllegalArgumentException(EfuelConstants.INVALID_TANK_NUMBER + tankNumber +
//								EfuelConstants.FOR_FUEL_STOCK_ID + fuelStockId);
//					}
//				} else {
//					throw new IllegalArgumentException(EfuelConstants.TANK_NUMBER_REQUIRED_FOR_FUEL_STOCK + fuelStockId);
//				}
//
//				FuelStockLog log = FuelStockLog.builder()
//						.fuelStockId(fuelStockId)
//						.closingStock(closingVolume)
//						.tankNumber(tankNumber)
//                        .date(date)
//						.createdTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
//						.updatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
//						.build();
//				fuelStockLogRepository.save(log);
//			}
//		}
//		return EfuelConstants.CLOSING_VOLUME_UPDATED_SUCCESSFULLY;
//	}


    @Override
    public String editStockData(Integer petrolPumpId, List<ClosingVolumeInput> closingVolumeInputs, String date) {

        for (ClosingVolumeInput input : closingVolumeInputs) {

            List<Integer> fuelStockIds = input.getFuelStockIds();
            List<Integer> tankNumbers = input.getTankNumbers();
            List<Double> closingVolumes = input.getClosingVolume();

            if (fuelStockIds == null || closingVolumes == null || fuelStockIds.size() != closingVolumes.size()) {
                throw new IllegalArgumentException(EfuelConstants.MISSMATCH_BETWEEN_FUEL_STOCK_IDS_CLOSING_VOLUME_COUNT);
            }

            for (int i = 0; i < fuelStockIds.size(); i++) {

                Integer fuelStockId = fuelStockIds.get(i);
                Double closingVolume = closingVolumes.get(i);

                FuelStock fuelStock = fuelStockRepository.findById(fuelStockId)
                        .orElseThrow(() -> new IllegalArgumentException(
                                EfuelConstants.FUEL_STOCK_ID + fuelStockId + EfuelConstants.NOT_FOUND));

                if (!fuelStock.getFuelType().equalsIgnoreCase(input.getFuelType())) {
                    throw new IllegalArgumentException(EfuelConstants.FUEL_TYPE_MISMATCH_FOR_FUEL_STOCK_ID + fuelStockId +
                            EfuelConstants.EXPECTED + fuelStock.getFuelType() + EfuelConstants.PROVIDED + input.getFuelType());
                }

                if (closingVolume == null || closingVolume < 0) {
                    throw new IllegalArgumentException(EfuelConstants.INVALID_FUEL_TYPE_FOR_CLOSING_VOLUME + fuelStockId);
                }

                // Determine tank number
                List<Integer> validTankNumbers = fuelStockRepository.findTankNumberById(fuelStockId);
                Integer tankNumber;

                if (validTankNumbers.size() == 1) {
                    tankNumber = validTankNumbers.get(0);
                } else if (tankNumbers != null && i < tankNumbers.size()) {
                    tankNumber = tankNumbers.get(i);
                    if (!validTankNumbers.contains(tankNumber)) {
                        throw new IllegalArgumentException(EfuelConstants.INVALID_TANK_NUMBER + tankNumber +
                                EfuelConstants.FOR_FUEL_STOCK_ID + fuelStockId);
                    }
                } else {
                    throw new IllegalArgumentException(EfuelConstants.TANK_NUMBER_REQUIRED_FOR_FUEL_STOCK + fuelStockId);
                }

                // 🔍 Check if record exists (update), else create new
                FuelStockLog existingLog =
                        fuelStockLogRepository.findExistingLog(fuelStockId, date, tankNumber);

                if (existingLog != null) {
                    // UPDATE LOG
                    existingLog.setCurrentStock(closingVolume);
                    existingLog.setUpdatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString());

                    fuelStockLogRepository.save(existingLog);

                } else {
                    // INSERT NEW LOG
                    FuelStockLog newLog = FuelStockLog.builder()
                            .fuelStockId(fuelStockId)
                            .currentStock(closingVolume)
                            .tankNumber(tankNumber)
                            .date(date)
                            .createdTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
                            .updatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
                            .build();

                    fuelStockLogRepository.save(newLog);
                }
            }
        }

        return EfuelConstants.CLOSING_VOLUME_UPDATED_SUCCESSFULLY;
    }



    @Transactional
	@Override
	public void deleteSalesCalculation(Integer petrolPumpId, Integer salesCalculationId, String date) {
		Optional<SaleCalculation> existingCalculation = saleCalculationRepository.findByPetrolPumpIdAndStoredDateAndId(petrolPumpId, date, salesCalculationId);

		if (existingCalculation.isEmpty()) {
			throw new RuntimeException(EfuelConstants.SALES_CALCULATION_NOT_FOUND_FOR_PETROL_PUMP_ID + petrolPumpId + ", Date: " + date);
		}

		saleCalculationRepository.deleteByPetrolPumpIdAndSalesCalculationIdAndDate(petrolPumpId, salesCalculationId, date);
	}

	@Override
	public void approveSalesCalcualtion(Integer salesCalculationId, Integer petrolPumpId, Boolean isApproved, String remarks, Integer approvedById) {
		Optional<SaleCalculation> optionalSalesCalculation = saleCalculationRepository.findById(salesCalculationId);
		if (optionalSalesCalculation.isEmpty()) {
			throw new EntityNotFoundException(EfuelConstants.SALES_CALCULATION_WITH_ID + salesCalculationId + EfuelConstants.NOT_FOUND);
		}

		SaleCalculation salesCalculation = optionalSalesCalculation.get();

		if (!salesCalculation.getPetrolPumpId().equals(petrolPumpId)) {
			throw new IllegalArgumentException(EfuelConstants.PETROL_PUMP_ID_MISS_MATCH);
		}
		if(isApproved){
			salesCalculation.setStatus(EfuelConstants.APPROVED);
			salesCalculation.setApprovedById(approvedById);
		}else {
			salesCalculation.setStatus(EfuelConstants.REJECTED);
			salesCalculation.setRemarks(remarks);
		}
		saleCalculationRepository.save(salesCalculation);
	}

	@Override
	public List<SalesCalculationResponse> getSalesCalculationsByPetrolPumpId(Integer petrolPumpId) {
		DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");

		List<SaleCalculation> salesCalculations = saleCalculationRepository.findByPetrolPumpId(petrolPumpId);

		return salesCalculations.stream()
				.filter(sc -> EfuelConstants.PENDING.equalsIgnoreCase(sc.getStatus()))
				.map(sc -> {
					String formattedDate = "";
					if (sc.getCreatedTime() != null) {
						formattedDate = sc.getCreatedTime().toLocalDate().format(outputFormatter);
					}

					String createdByName = "Unknown";
					if (sc.getManagerId() != null) {
						createdByName = userRepository.findById(sc.getManagerId())
								.map(User::getFullName)
								.orElse("Unknown");
					}

					return new SalesCalculationResponse(
							sc.getId(),
							sc.getOpeningBalance(),
							sc.getStatus(),
							formattedDate,
							createdByName
					);
				})
				.collect(Collectors.toList());
	}

//	@Override
//	public Map<String, Object> getAllFuelTypeAndTank(Integer petrolPumpId, String fuelType) {
//        try {
//			if (petrolPumpId == null){
//				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//			}
//			List<TankFuelTypeResponse> responses = tankRepository.getAllTankAndFuelType(petrolPumpId);
//			if (CollectionUtils.isNotEmpty(responses)){
//				if (fuelType != null && !fuelType.isBlank()) {
//					responses = responses.stream()
//							.filter(t -> t.getFuelType() != null && t.getFuelType().equalsIgnoreCase(fuelType))
//							.toList();
//				}
//
//				if (responses.isEmpty()) {
//					return Map.of(
//							EfuelConstants.MESSAGE, "No tank found for fuel type: " + fuelType,
//							EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
//					);
//				}
//
//				return Map.of(EfuelConstants.MESSAGE,EfuelConstants.ALL_TANK_FUEL_TYPE_LIST, EfuelConstants.TANK_FUEL_LIST, responses, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//			}
//			return Map.of(EfuelConstants.MESSAGE,EfuelConstants.NO_TANK_FUEL_LIST_FOUND,EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
//        } catch (Exception e) {
//			log.error("Error onm getting fuelType and tank details: {}", e.getMessage());
//            throw e;
//        }
//    }

    @Override
    public Map<String, Object> getAllFuelTypeAndTank(Integer petrolPumpId, String fuelType) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<TankFuelTypeResponse> responses = tankRepository.getAllTankAndFuelType(petrolPumpId);

            if (CollectionUtils.isNotEmpty(responses)) {
                // filter by fuelType if provided
                if (fuelType != null && !fuelType.isBlank()) {
                    responses = responses.stream()
                            .filter(t -> t.getFuelType() != null && t.getFuelType().equalsIgnoreCase(fuelType))
                            .toList();
                }

                if (responses.isEmpty()) {
                    return Map.of(
                            EfuelConstants.MESSAGE, "No tank found for fuel type: " + fuelType,
                            EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                    );
                }

                // Group tanks by fuelType
                Map<String, List<TankFuelTypeResponse>> groupedByFuelType = responses.stream()
                        .filter(t -> t.getFuelType() != null)
                        .collect(Collectors.groupingBy(
                                t -> t.getFuelType().trim(),
                                LinkedHashMap::new,
                                Collectors.toList()
                        ));

                // Transform into desired format
                List<Map<String, Object>> tankFuelList = groupedByFuelType.entrySet().stream()
                        .map(entry -> {
                            Map<String, Object> fuelGroup = new LinkedHashMap<>();
                            fuelGroup.put("fuelType", entry.getKey());
                            fuelGroup.put("tanks", entry.getValue());
                            return fuelGroup;
                        })
                        .toList();

                return Map.of(
                        EfuelConstants.MESSAGE, EfuelConstants.ALL_TANK_FUEL_TYPE_LIST,
                        EfuelConstants.TANK_FUEL_LIST, tankFuelList,
                        EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
                );
            }

            return Map.of(
                    EfuelConstants.MESSAGE, EfuelConstants.NO_TANK_FUEL_LIST_FOUND,
                    EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS
            );

        } catch (Exception e) {
            log.error("Error on getting fuelType and tank details: {}", e.getMessage(), e);
            throw e;
        }
    }


    @Override
	public List<FuelTypeGroupedResponse> getFuelTyoeAndTankNumbersByPetrolPumpId(Integer petrolPumpId) {
		List<Object[]> results = fuelStockLogRepository.findTankNumberAndFuelTypeByPetrolPumpId(petrolPumpId);

		Map<String, List<Object[]>> grouped = results.stream()
				.collect(Collectors.groupingBy(obj -> (String) obj[2]));

		return grouped.entrySet().stream()
				.map(entry -> {
					String fuelType = entry.getKey();
					List<Object[]> groupData = entry.getValue();

					List<Integer> tankNumbers = groupData.stream()
							.map(obj -> (Integer) obj[1])
							.distinct()
							.collect(Collectors.toList());

					List<Integer> stockIds = groupData.stream()
							.map(obj -> (Integer) obj[0])
							.collect(Collectors.toList());

					return new FuelTypeGroupedResponse(fuelType, tankNumbers, stockIds);
				})
				.collect(Collectors.toList());
	}


    private String formatToIST(String date, String time) {
        DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss");
        DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm:ss");

        LocalDateTime dateTime = LocalDateTime.parse(date + " " + time, inputFormatter);
        return dateTime.format(outputFormatter); // Time is already IST from UI
    }

}
