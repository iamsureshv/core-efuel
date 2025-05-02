package com.efuel.serviceimpl;

import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;

import org.apache.xmlbeans.impl.xb.xsdschema.Public;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;

import com.efuel.input.FuelSaleRequest;
import com.efuel.input.NozzleReadingRequest;
import com.efuel.input.SalesSubmissionRequest;
import com.efuel.model.FuelSale;
import com.efuel.model.NonFuelSale;
import com.efuel.model.NozzleReading;
import com.efuel.model.SaleCalculation;
import com.efuel.model.User;
import com.efuel.repository.DispensingUnitRepository;
import com.efuel.repository.FuelDetailsRepository;
import com.efuel.repository.FuelSaleRepository;
import com.efuel.repository.NonFuelSaleRepository;
import com.efuel.repository.NozzleReadingRepository;
import com.efuel.repository.SalesCalculationRepository;
import com.efuel.repository.UserRepository;
import com.efuel.response.ProductCategoryDTO;
import com.efuel.response.ProductInfoDTO;
import com.efuel.response.SalesCalculationNozzleResponse;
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
	private final FuelDetailsRepository fuelDetailsRepository;
	private final FuelSaleRepository fuelSaleRepository;

	@Override
	public Map<String, List<Map<String, String>>> getLastSixMonthsSalesReport(Integer petrolpumpId) {
		List<SaleCalculation> allSales = salesCalculationRepository.findLastSixMonthsDataByPetrolPump(petrolpumpId);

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

		// Then pass maxDateString instead of LocalDate to the query

		List<Object[]> result = nozzleReadingRepository.findNearestClosingReadings(nozzleIds, date);

		// Convert result to a map of nozzleId -> closingReading
		Map<Integer, Double> readingMap = result.stream()
				.collect(Collectors.toMap(row -> ((Number) row[0]).intValue(), row -> ((Number) row[1]).doubleValue()));

		// Ensure all nozzleIds are present, default to 0.0 if missing
		return nozzleIds.stream().collect(Collectors.toMap(id -> id, id -> readingMap.getOrDefault(id, 0.0)));
	}

	@Override
	public List<SalesCalculationNozzleResponse> getAllNozzleDetailsOfADispensingUnit(String dispensingUnitId,
			Integer petrolPumpId, String date) {

		// Step 1: Fetch nozzle details
		List<SalesCalculationNozzleResponse> nozzleDetails = dispensingUnitRepository
				.getSalesCalculationNozzleDataByDispensingUnitId(dispensingUnitId, petrolPumpId);

		// Step 2: Extract nozzleIds from the list of nozzle details
		List<Integer> nozzleIds = nozzleDetails.stream().map(SalesCalculationNozzleResponse::getNozzleId)
				.collect(Collectors.toList());

		// Step 3: Fetch the closing readings for these nozzleIds
		Map<Integer, Double> readingMap = getNearestClosingReadingsMap(nozzleIds, date);

		// Step 4: Populate the closingReading field in the
		// SalesCalculationNozzleResponse objects
		nozzleDetails.forEach(nozzle -> {
			// Get the closing reading from the map, default to 0.0 if not found
			Double closingReading = readingMap.getOrDefault(nozzle.getNozzleId(), 0.0);
			nozzle.setClosingReading(closingReading);
		});

		// Return the modified list of nozzle details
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

	

}
