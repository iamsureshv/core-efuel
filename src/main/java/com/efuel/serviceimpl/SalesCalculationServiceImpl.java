package com.efuel.serviceimpl;

import java.io.File;
import java.io.IOException;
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
	private final PaymentRepository paymentRepository;
	private final NozzleRepository nozzleRepository;
	private final UploadImageHelper uploadImageHelper;
	private final DipRepository dipRepository;
	private final TankRepository tankRepository;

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
		List<Integer> nozzleIds = nozzleDetails.stream().map(SalesCalculationNozzleResponse::getNozzleId)
				.collect(Collectors.toList());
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

	public String saveSalesCalculation(Integer petrolPumpId, Integer userId,SalesCalculationInput salesCalculationInput) {

			SaleCalculation saleCalculation = new SaleCalculation();
			saleCalculation.setPetrolPumpId(petrolPumpId);
			saleCalculation.setManagerId(userId);
			saleCalculation.setStoredDate(EfuelUtil.getTodaysDate());
			saleCalculation.setStatus("Pending");

			saleCalculationRepository.save(saleCalculation);
			Integer saleCalculationId = saleCalculation.getId();

			for (FuelSaleRequest fuelSaleRequest : salesCalculationInput.getFuelSaleRequests()) {
			String dispensingUnitId = fuelSaleRequest.getDispensingUnit();

			List<Nozzle> nozzles = Optional.ofNullable(nozzleRepository.findByDispensingUnitId(Integer.valueOf(dispensingUnitId)))
					.orElse(Collections.emptyList());

			if (nozzles.isEmpty()) {
				throw new IllegalArgumentException("No nozzles found for Dispensing Unit ID: " + dispensingUnitId);
			}

			Set<Integer> validNozzleIds = nozzles.stream()
					.map(Nozzle::getId)
					.collect(Collectors.toSet());

			Integer fuelSaleId = saveFuelSale(fuelSaleRequest, petrolPumpId);

			for (NozzleReadingRequest reading : fuelSaleRequest.getNozzleReadings()) {
				if (!validNozzleIds.contains(reading.getNozzleId())) {
					throw new IllegalArgumentException("Invalid nozzleId " + reading.getNozzleId() +
							" for dispensing unit " + dispensingUnitId);
				}

				NozzleReading nozzleReading = NozzleReading.builder()
						.nozzleId(reading.getNozzleId())
						.openingReading(reading.getOpeningReading())
						.closingReading(reading.getClosingReading())
						.saleVolume(reading.getSaleVolume())
						.saleAmount(reading.getSaleAmount())
						.date(fuelSaleRequest.getDate())
						.fuelSaleId(fuelSaleId)
						.salesCalculationId(saleCalculationId)
						.build();

				nozzleReadingRepository.save(nozzleReading);
			}
		}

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

		return "Sales calculation saved successfully. ";
	}

	@Override
	public String storeDipData(Integer petrolPumpId,List<DipInput> dipRequests) {
		for (DipInput dipRequest : dipRequests) {
			Dip dip = Dip.builder()
					.dip(dipRequest.getDip())
					.waterDip(dipRequest.getWaterDip())
					.build();

			dipRepository.save(dip);

			for (DipInput tankNumber : dipRequests) {
				Tank tank = Tank.builder()
						.fuelType(dipRequest.getFuelType())
						.tankNumber(tankNumber.getTankNumber())
						.petrolPumpId(petrolPumpId)
						.build();

				tankRepository.save(tank);
			}
		}

		return "Dip and Tank data stored successfully.";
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





}
