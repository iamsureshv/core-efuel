package com.efuel.serviceimpl;

import java.io.File;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.util.EfuelUtil;
import jakarta.transaction.Transactional;
import org.apache.xmlbeans.impl.xb.xsdschema.Public;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;

import com.efuel.service.SaleCalculationService;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class SalesCalculationServiceImpl implements SaleCalculationService {

	private final SalesCalculationRepository salesCalculationRepository;
	private final UserRepository userRepository;
	private final DispensingUnitRepository dispensingUnitRepository;
	private final NozzleReadingRepository nozzleReadingRepository;
	private final NonFuelSaleRepository nonFuelSaleRepository;
	private final ExpenseRepository expenseRepository;
	private final AdvanceSalaryRepository advanceSalaryRepository;
	private final FuelDetailsRepository fuelDetailsRepository;
	private final FuelSaleRepository fuelSaleRepository;
	private final SaleCalculationRepository saleCalculationRepository;
	private final FuelDetailsTableRepository fuelDetailsTableRepository;
	private final PaymentRepository paymentRepository;
	private final NozzleRepository nozzleRepository;
	private final UploadImageHelper uploadImageHelper;
	private final FuelStockRepository fuelStockRepository;
	private final CreditRepository creditRepository;
	private final FuelStockLogRepository fuelStockLogRepository;

	@Value("${shift.upload.path}")
	private String uploadPath;

	@Override
	public Map<String, List<Map<String, String>>> getLastSixMonthsSalesReport(Integer petrolpumpId) {
		List<SaleCalculation> allSales = saleCalculationRepository.findLastSixMonthsDataByPetrolPump(petrolpumpId);

		Map<Integer, String> userIdToNameMap = userRepository.findAll().stream()
				.collect(Collectors.toMap(User::getId, User::getFullName));

		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
		LocalDate today = LocalDate.now();
		Map<String, List<Map<String, String>>> report = new LinkedHashMap<>();

		for (int i = 0; i < 6; i++) {
			YearMonth yearMonth = YearMonth.from(today.minusMonths(i));
			String monthName = yearMonth.getMonth().toString() + " " + yearMonth.getYear();

			List<Map<String, String>> dailyStatus = new ArrayList<>();
			int lastDay = (i == 0) ? today.getDayOfMonth() : yearMonth.lengthOfMonth();

			for (int day = lastDay; day >= 1; day--) {
				LocalDate date = yearMonth.atDay(day);
				String dateStr = date.format(formatter);

				Optional<SaleCalculation> match = allSales.stream().filter(s -> dateStr.equals(s.getStoredDate()))
						.findFirst();

				Map<String, String> dailyMap = new HashMap<>();
				dailyMap.put("date", dateStr);
				if (match.isPresent()) {
					SaleCalculation sc = match.get();
					dailyMap.put("status", sc.getStatus());
					dailyMap.put("user", userIdToNameMap.getOrDefault(sc.getManagerId(), "Unknown User"));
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
	public List<String> getAllThedespenseryUnit(Integer petrolpumpId) {
		List<String> dispenseUnitName = dispensingUnitRepository.findUnitSerialNosByPetrolPumpId(petrolpumpId);

		return dispenseUnitName;
	}

	public Map<Integer, Double> getNearestClosingReadingsMap(List<Integer> nozzleIds, String date) {

		List<Object[]> result = nozzleReadingRepository.findNearestClosingReadings(nozzleIds, date);
		Map<Integer, Double> readingMap = result.stream()
				.collect(Collectors.toMap(row -> ((Number) row[0]).intValue(), row -> ((Number) row[1]).doubleValue()));
		return nozzleIds.stream().collect(Collectors.toMap(id -> id, id -> readingMap.getOrDefault(id, 0.0)));
	}

	@Override
	public List<SalesCalculationNozzleResponse> getAllNozzleDetailsOfADispensingUnit(String dispensingUnitId,
			Integer petrolPumpId, String date) {
		List<SalesCalculationNozzleResponse> nozzleDetails = dispensingUnitRepository
				.getSalesCalculationNozzleDataByDispensingUnitId(dispensingUnitId, petrolPumpId);
		nozzleDetails.stream().forEach(sc->System.err.println(sc));
		System.err.println("SalesCalculationNozzleResponse get successfully");

		List<Integer> nozzleIds = nozzleDetails.stream().map(SalesCalculationNozzleResponse::getNozzleId)
				.collect(Collectors.toList());
		System.err.println("NOZEL IDS"+nozzleIds);

		Map<Integer, Double> readingMap = getNearestClosingReadingsMap(nozzleIds, date);
		nozzleDetails.forEach(nozzle -> {
			Double closingReading = readingMap.getOrDefault(nozzle.getNozzleId(), 0.0);
			nozzle.setClosingReading(closingReading);
		});

		return nozzleDetails;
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
	public SalesExpensesResponse getExpenseSummary(Integer petrolPumpId) {
		SalesExpensesResponse response = new SalesExpensesResponse();

		List<ExpenseDetails> expenses =
				expenseRepository.findByPetrolPumpIdAndStatus(petrolPumpId, "Approved");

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
				.filter(e -> EfuelConstants.OTHERS.equalsIgnoreCase(e.getExpenseType()))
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
		List<AdvanceSalary> advanceSalaries =
				advanceSalaryRepository.findByPetrolPumpIdAndStatus(petrolPumpId, "Approved");

		List<AdvanceSalaryResponse> advanceSalaryDtos = advanceSalaries.stream()
				.map(a -> {
					AdvanceSalaryResponse dto = new AdvanceSalaryResponse();
					dto.setId(a.getId());
					dto.setUserName(a.getUser().getUserName());
					dto.setUserId(a.getUser().getId());
					dto.setPetrolPumpId(a.getPetrolPumpId());
					dto.setRequestedAmount(a.getRequestedAmount());
					dto.setRequestedDate(a.getDate());
					dto.setPurpose(a.getPurpose());

					return dto;
				})
				.collect(Collectors.toList());
		response.setAdvanceSalary(advanceSalaryDtos);

		return response;
	}

	public String saveSalesCalculation(Integer petrolPumpId, Integer userId, SalesCalculationInput salesCalculationInput) {

		// 🔹 Check if a sales calculation already exists for today
		Optional<SaleCalculation> existingCalculation = saleCalculationRepository.findByPetrolPumpIdAndStoredDate(petrolPumpId, EfuelUtil.getTodaysDate());
		if (existingCalculation.isPresent()) {
			throw new RuntimeException("Sales calculation for " + EfuelUtil.getTodaysDate() + " already exists. You can only add one calculation per day.");
		}

		// 🔹 Proceed with saving if no existing entry is found
		SaleCalculation saleCalculation = new SaleCalculation();
		saleCalculation.setPetrolPumpId(petrolPumpId);
		saleCalculation.setManagerId(userId);
		saleCalculation.setStoredDate(EfuelUtil.getTodaysDate());
		saleCalculation.setStatus("Pending");

		saleCalculationRepository.save(saleCalculation);
		Integer saleCalculationId = saleCalculation.getId();

		// 🔹 Continue processing fuel sales & nozzle readings
		for (FuelSaleRequest fuelSaleRequest : salesCalculationInput.getFuelSaleRequests()) {
			String dispensingUnitNo = fuelSaleRequest.getDispensingUnit();
			List<Nozzle> nozzles = Optional.ofNullable(nozzleRepository.findByDispensingUnitNo(dispensingUnitNo))
					.orElse(Collections.emptyList());

			if (nozzles.isEmpty()) {
				throw new IllegalArgumentException("No nozzles found for Dispensing Unit ID: " + dispensingUnitNo);
			}

			Set<Integer> validNozzleIds = nozzles.stream().map(Nozzle::getId).collect(Collectors.toSet());
			Integer fuelSaleId = saveFuelSale(fuelSaleRequest, petrolPumpId);

			for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
				if (!validNozzleIds.contains(reading.getNozzleId())) {
					throw new IllegalArgumentException("Invalid nozzleId " + reading.getNozzleId() +
							" for dispensing unit " + dispensingUnitNo);
				}

				NozzleReading nozzleReading = NozzleReading.builder()
						.nozzleId(reading.getNozzleId())
						.openingReading(reading.getOpeningReading())
						.closingReading(reading.getClosingReading())
						.saleVolume(reading.getSaleVolume())
						.saleAmount(reading.getSaleAmount())
						.date(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
						.fuelSaleId(fuelSaleId)
						.salesCalculationId(saleCalculationId)
						.build();

				nozzleReadingRepository.save(nozzleReading);
			}
		}

		// 🔹 Continue processing sale payments & UPI payments
		salesCalculationInput.getSalePaymentInputs().forEach(payment -> {
			if (payment.getPaymentImage() != null && !payment.getPaymentImage().isEmpty()) {
				String storedImage = uploadImageHelper.saveBase64Image(payment.getPaymentImage());
				payment.setPaymentImage(storedImage);
			}

			Payment entity = Payment.builder()
					.paymentType(payment.getPaymentType())
					.amount(payment.getAmount())
					.paymentImage(payment.getPaymentImage())
					.utrNo(payment.getUtrNo())
					.salesCalculationId(saleCalculationId)
					.petrolPumpId(petrolPumpId)
					.build();
			paymentRepository.save(entity);
		});

		salesCalculationInput.getUpiPaymentInputs().forEach(upiPayment -> {
			if (upiPayment.getPaymentImage() != null && !upiPayment.getPaymentImage().isEmpty()) {
				String storedImage = uploadImageHelper.saveBase64Image(upiPayment.getPaymentImage());
				upiPayment.setPaymentImage(storedImage);
			}

			Payment entity = Payment.builder()
					.paymentType(upiPayment.getPaymentType())
					.upi(upiPayment.getUpi())
					.amount(upiPayment.getAmount())
					.carryForward(upiPayment.getCarryForward())
					.salesCalculationId(saleCalculationId)
					.paymentImage(upiPayment.getPaymentImage())
					.petrolPumpId(petrolPumpId)
					.build();
			paymentRepository.save(entity);
		});

		return "Sales calculation saved successfully.";
	}


	public String storeStockData(Integer petrolPumpId, List<ClosingVolumeInput> closingVolumeInputs) {
		for (ClosingVolumeInput input : closingVolumeInputs) {

			List<Integer> fuelStockIds = input.getFuelStockIds();
			List<Integer> tankNumbers = input.getTankNumbers();

			for (int i = 0; i < fuelStockIds.size(); i++) {
				Integer fuelStockId = fuelStockIds.get(i);
				FuelStock fuelStock = fuelStockRepository.findById(fuelStockId)
						.orElseThrow(() -> new IllegalArgumentException("FuelStockId " + fuelStockId + " not found."));

				if (!fuelStock.getFuelType().equalsIgnoreCase(input.getFuelType())) {
					throw new IllegalArgumentException("FuelType mismatch for FuelStockId " + fuelStockId +
							". Expected: " + fuelStock.getFuelType() + ", Provided: " + input.getFuelType());
				}

				if (input.getClosingVolume() == null || input.getClosingVolume() < 0) {
					throw new IllegalArgumentException("Invalid closing volume for FuelStockId " + fuelStockId);
				}

				Integer tankNumber;
				List<Integer> validTankNumbers = fuelStockLogRepository.findTankNumbersByFuelStockId(fuelStockId);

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

				FuelStockLog log = FuelStockLog.builder()
						.fuelStockId(fuelStockId)
						.closingStock(input.getClosingVolume())
						.tankNumber(tankNumber)  // ✅ Properly assigns the tank number
						.createdTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
						.updatedTime(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString())
						.build();
				fuelStockLogRepository.save(log);
			}
		}
		return "Closing volume stored successfully.";
	}




	@Transactional
	public SalesDispensingUnitResponse getFuelSaleDetails(Integer petrolPumpId, String dispensingUnit,String filter, String date) {
		SalesDispensingUnitResponse response = new SalesDispensingUnitResponse();

		if ("closing".equalsIgnoreCase(filter)) {
			List<Object[]> results = fuelStockLogRepository.getClosingVolumeByFuelTypeAndDate(petrolPumpId, date);

			if (results.isEmpty()) {
				throw new RuntimeException("No closing volume records found for Petrol Pump ID: " + petrolPumpId + " on date: " + date);
			}

			List<ClosingVolumeResponse> closingVolumes = results.stream().map(obj -> {
				ClosingVolumeResponse closingResponse = new ClosingVolumeResponse();
				closingResponse.setFuelType((String) obj[0]);
				closingResponse.setClosingVolume((Double) obj[1]);
				return closingResponse;
			}).collect(Collectors.toList());

			response.setDispensingUnitNo("closing");
			response.setClosingVolumeResponses(closingVolumes);

			return response;
		}


		FuelSale fuelSale = fuelSaleRepository.findByDispensingUnitAndDate(dispensingUnit, date);
		if (fuelSale == null) {
			throw new RuntimeException("Fuel sale not found for this dispensing unit and date");
		}

		List<NozzleReading> readings = nozzleReadingRepository.findByFuelSaleId(fuelSale.getId());

		List<SaleDetailsResponse> salesList = readings.stream().map(reading -> {
			SaleDetailsResponse sale = new SaleDetailsResponse();
			sale.setNozzleNo(reading.getNozzle().getNozzleNumber());
			sale.setClosingNozzleReading(reading.getClosingReading());
			sale.setOpeningNozzleReading(reading.getOpeningReading());
			sale.setSalesVolume(reading.getSaleVolume());
			sale.setSalesAmount(reading.getSaleAmount());
			return sale;
		}).collect(Collectors.toList());

		try {
			String filePath = uploadPath + File.separator + fuelSale.getReceiptCopy();
			Path path = Paths.get(filePath);

			if (!Files.exists(path)) {
				System.err.println("File not found: " + path.toAbsolutePath());
				response.setReceiptCopy(null);
			} else {
				byte[] imageBytes = Files.readAllBytes(path);
				String base64Image = Base64.getEncoder().encodeToString(imageBytes);
				response.setReceiptCopy(base64Image);
			}

		} catch (IOException e) {
			System.err.println("Error reading receipt file: " + e.getMessage());
			e.printStackTrace();
			response.setReceiptCopy(null);
		}

		response.setDispensingUnitNo(fuelSale.getDispensingUnit());
		response.setSales(salesList);

		return response;
	}

	private Integer saveFuelSale(FuelSaleRequest fuelSaleRequest, Integer petrolPumpId) {
		FuelSale fuelSale = new FuelSale();
		fuelSale.setDate(fuelSaleRequest.getDate());
		SaleCalculation saleCalculation = new SaleCalculation();
		Integer saleCalculationId = saleCalculation.getId();
		fuelSale.setSalesCalculationId(saleCalculationId);
		if (fuelSaleRequest.getReceiptCopy() != null && !fuelSaleRequest.getReceiptCopy().isEmpty()) {
			String storedReceipt = uploadImageHelper.saveBase64Image(fuelSaleRequest.getReceiptCopy());
			fuelSale.setReceiptCopy(storedReceipt);
		}

		fuelSale.setDispensingUnit(fuelSaleRequest.getDispensingUnit());
		fuelSaleRepository.save(fuelSale);
		return fuelSale.getId();
	}

	@Override
	public List<SalesPaymentResponse> getPaymentDetails(Integer petrolPumpId, String date) {
		List<Payment> payments = paymentRepository.findByPetrolPumpIdAndCreatedTime(petrolPumpId, date);

		return payments.stream().map(payment -> {
			SalesPaymentResponse response = new SalesPaymentResponse();
			response.setPaymentType(payment.getPaymentType());
			response.setAmount(payment.getAmount());

			try {
				String filePath = uploadPath + File.separator + payment.getPaymentImage();
				Path path = Paths.get(filePath);

				if (!Files.exists(path)) {
					System.err.println("File not found: " + path.toAbsolutePath());
					response.setPaymentImage(null);
				} else {
					byte[] imageBytes = Files.readAllBytes(path);
					String base64Image = Base64.getEncoder().encodeToString(imageBytes);
					response.setPaymentImage(base64Image);
				}

			} catch (IOException e) {
				System.err.println("Error reading payment image file: " + e.getMessage());
				e.printStackTrace();
				response.setPaymentImage(null);
			}

			return response;
		}).collect(Collectors.toList());
	}

	@Override
	public SummaryReportResponse getSummaryReport(Integer petrolPumpId, String date) {
		SummaryReportResponse summaryReportResponse = new SummaryReportResponse();

		// Parse date to LocalDate
		DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
		LocalDate localDate = LocalDate.parse(date, formatter);

		// Opening Balance
		Double openingBalance = fuelStockLogRepository.findOpeningBalanceByPetrolPumpIdAndDate(petrolPumpId, date);
		summaryReportResponse.setOpeningBalance(openingBalance != null ? openingBalance : 0.0);

		// Fuel Sales
		List<NozzleReading> fuelSales = nozzleReadingRepository.findByPetrolPumpIdAndDate(petrolPumpId, date);
		List<FuelDetailsTable> fuelPrices = fuelDetailsTableRepository.findFuelPricesByDate(localDate);

		List<FuelSaleResponse> fuelSaleResponses = new ArrayList<>();

		if (!fuelSales.isEmpty() && !fuelPrices.isEmpty()) {
			fuelSaleResponses = fuelSales.stream().map(sale -> {
				FuelSaleResponse response = new FuelSaleResponse();

				Nozzle nozzle = nozzleRepository.findById(sale.getNozzleId()).orElse(null);
				if (nozzle == null) return null;

				response.setFuelType(nozzle.getFuelType());

				Double fuelPricePerLitre = fuelPrices.stream()
						.filter(price -> price.getFuleType().equalsIgnoreCase(nozzle.getFuelType()))
						.map(price -> {
							try {
								return Double.parseDouble(price.getPrice());
							} catch (NumberFormatException e) {
								return 0.0;
							}
						})
						.findFirst()
						.orElse(0.0);

				if (fuelPricePerLitre <= 0 || sale.getSaleAmount() == null || sale.getSaleAmount() <= 0) return null;

				response.setQuantity(sale.getSaleAmount() / fuelPricePerLitre);
				response.setSalesAmount(sale.getSaleAmount());

				return response;
			}).filter(Objects::nonNull).collect(Collectors.toList());
		}
		summaryReportResponse.setFuelSaleResponses(fuelSaleResponses);

		// Non-Fuel Sales
		List<NonFuelSale> nonFuelSales = nonFuelSaleRepository.findByPetrolPumpIdAndSoldDate(petrolPumpId, date);

		Map<String, Map<String, List<NonFuelSale>>> grouped = nonFuelSales.stream()
				.collect(Collectors.groupingBy(
						NonFuelSale::getProductCategory,
						Collectors.groupingBy(NonFuelSale::getProductType)
				));

		List<NonFuelSaleResponse> categoryResponses = new ArrayList<>();

		for (Map.Entry<String, Map<String, List<NonFuelSale>>> categoryEntry : grouped.entrySet()) {
			String category = categoryEntry.getKey();
			Map<String, List<NonFuelSale>> typeMap = categoryEntry.getValue();

			List<ProductTypeGroup> productTypeGroups = new ArrayList<>();

			for (Map.Entry<String, List<NonFuelSale>> typeEntry : typeMap.entrySet()) {
				String productType = typeEntry.getKey();
				List<NonFuelSaleProductDetailResponse> productList = typeEntry.getValue().stream()
						.map(sale -> new NonFuelSaleProductDetailResponse(
								sale.getProductName(),
								sale.getUomQty(),
								sale.getPaymentType(),
								sale.getTotal()
						)).collect(Collectors.toList());

				productTypeGroups.add(new ProductTypeGroup(productType, productList));
			}
			categoryResponses.add(new NonFuelSaleResponse(category, productTypeGroups));
		}

		summaryReportResponse.setNonFuelSaleResponses(categoryResponses);

		// Credit Received (Online Payments)
		Double onlinePayment = paymentRepository.findTotalByPetrolPumpIdAndDate(petrolPumpId, date);
		summaryReportResponse.setOnlinePayment(onlinePayment != null ? onlinePayment : 0.0);

		// Credit Given
		Double creditGivenExpenses = creditRepository.findTotalCreditGivenAmountByPetrolPumpIdAndDate(petrolPumpId, localDate);
		summaryReportResponse.setCreditGivenAndExpenses(creditGivenExpenses != null ? creditGivenExpenses : 0.0);

		// Expenses
		Double expenses = expenseRepository.findTotalByPetrolPumpIdAndExpenseDate(petrolPumpId, date);
		summaryReportResponse.setExpenses(expenses != null ? expenses : 0.0);

		// Fuel Sale Total
		Double totalFuelSales = fuelSaleResponses.stream()
				.mapToDouble(res -> res.getSalesAmount() != null ? res.getSalesAmount() : 0.0)
				.sum();

		summaryReportResponse.setTotal(totalFuelSales);

		// Online Payment Without Fuel Sale Total
		double onlinePaymentWithoutTotal = (onlinePayment != null ? onlinePayment : 0.0) - totalFuelSales;
		summaryReportResponse.setOnlinePaymentWithoutTotal(onlinePaymentWithoutTotal);

		return summaryReportResponse;
	}



}
