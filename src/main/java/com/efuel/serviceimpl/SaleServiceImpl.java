package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.exceptions.EfuelException;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.NonFuelSaleDto;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.SaleDateWithUserResponse;
import com.efuel.response.SalesData;
import com.efuel.service.SaleService;
import com.efuel.util.EfuelUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@RequiredArgsConstructor
@Service
public class SaleServiceImpl implements SaleService {

	private final NozzleReadingRepository nozzleReadingRepository;
	private final SaleRepository saleRepository;
	private final SaleCalculationRepository saleCalculationRepository;
	private final NonFuelSaleRepository nonFuelSaleRepository;

	@Override
	public Map<String, Object> getYesterDaySale(Integer petrolPumpId, String saleDate, String fuelType) {
		try {
			if (petrolPumpId == null || saleDate == null) {
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}
			List<Object[]> rawResults = saleRepository.findByPetrolPumpIdAndCreatedDate(petrolPumpId, saleDate,
					fuelType);

			List<SalesData> salesData = rawResults.stream().map(row -> {
				SalesData data = new SalesData();
				data.setTankNumber((Integer) row[0]);
				data.setTestingQuantity((Integer) row[1]);
				data.setTodaysSales(row[2] != null ? ((Number) row[2]).doubleValue() : null);
				data.setCumulativeSales(row[3] != null ? ((Number) row[3]).doubleValue() : null);
				data.setYesterdaysSales(row[4] != null ? ((Number) row[4]).doubleValue() : null);
				return data;
			}).toList();

			if (!salesData.isEmpty()) {
				return Map.of(EfuelConstants.MESSAGE, "Yesterday sales details", "sale", salesData,
						EfuelConstants.STATUS, EfuelConstants.SUCCESS);
			}

			throw new RuntimeException("Sales not found");
		} catch (Exception e) {
			log.error("Error in getting yesterday sales: {}", e.getMessage());
			throw e;
		}
	}

	@Override
	public Map<String, Object> getAllSaleMonthYearWithDates(Integer petrolPumpId) {
		try {
			Set<SaleDateWithUserResponse> dates = saleRepository.getAllFuelSoldDatesWithUserName(petrolPumpId);

			DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

			List<SaleDateWithUserResponse> sortedDates = dates.stream()
					.filter(dto -> dto.getFullName() != null && !dto.getFullName().isBlank())
					.sorted(Comparator.comparing(dto -> LocalDate.parse(dto.getSaleDate(), inputFormatter))).toList();

			String monthYear = "";
			if (!sortedDates.isEmpty()) {
				LocalDate referenceDate = LocalDate.parse(sortedDates.get(0).getSaleDate(), inputFormatter);
				monthYear = referenceDate.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + " - "
						+ referenceDate.getYear();
			}

			// Create a list of date entries
			List<Map<String, String>> dateList = new ArrayList<>();
			for (SaleDateWithUserResponse dto : sortedDates) {
				Map<String, String> dateEntry = new LinkedHashMap<>();
				LocalDate parsedDate = LocalDate.parse(dto.getSaleDate(), inputFormatter);
				dateEntry.put("date", parsedDate.format(inputFormatter)); // only date part
				dateEntry.put("fullName", dto.getFullName());
				dateList.add(dateEntry);
			}

			// Prepare response with the total sales included
			Map<String, Object> monthBlock = new LinkedHashMap<>();
			monthBlock.put("month", monthYear);
			monthBlock.put("date_list", dateList);

			Map<String, Object> response = new LinkedHashMap<>();
			response.put("all_date_with_month", monthBlock);

			return response;
		} catch (Exception e) {
			log.error("Error on getting sale month and date list: {}", e.getMessage(), e);
			throw e;
		}
	}

	@Override
	public Map<String, Object> getFuelRevenueAndVolumeStatus(Integer petrolPumpId) {
		try {
			if (petrolPumpId == null) {
				throw new EfuelException(EfuelConstants.NEED_ALL_DETAILS);
			}

			LocalDateTime now = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
			LocalDateTime startOfToday = now.toLocalDate().atStartOfDay();
			LocalDateTime startOfWeek = now.with(DayOfWeek.MONDAY).toLocalDate().atStartOfDay();
			LocalDateTime startOfMonth = now.withDayOfMonth(1).toLocalDate().atStartOfDay();

			// Get fuel revenue and volume sold
			Map<String, Object> todayStats = formatStats(
					nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfToday, now));
			Map<String, Object> weekStats = formatStats(
					nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfWeek, now));
			Map<String, Object> monthStats = formatStats(
					nozzleReadingRepository.getRevenueAndVolumeByDateRange(petrolPumpId, startOfMonth, now));

			// Get today's date prefix
			DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
			String todayDatePrefix = now.format(formatter);

			// Fetch latest sale calculation
			SaleCalculation saleCalcOpt = saleCalculationRepository
					.findLatestSaleCalculationByPetrolPumpId(petrolPumpId);
			double closingBalance = 0;
			double openingBalance = 0;

			if (saleCalcOpt != null) {
				closingBalance = truncateTo2DecimalPlaces(
						saleCalcOpt.getClosingBalance() != null ? saleCalcOpt.getClosingBalance() : 0.0);

				if (saleCalcOpt.getStoredDate() != null && saleCalcOpt.getStoredDate().contains(todayDatePrefix)) {
					openingBalance = truncateTo2DecimalPlaces(
							saleCalcOpt.getOpeningBalance() != null ? saleCalcOpt.getOpeningBalance() : 0.0);
				} else {
					openingBalance = closingBalance;
				}
			} else {
				log.warn("No SaleCalculation found for petrolPumpId: {}", petrolPumpId);
				// openingBalance and closingBalance will remain 0.0
			}

			// Prepare response
			Map<String, Object> revenueData = new LinkedHashMap<>();
			revenueData.put("todayOpeningBalance", openingBalance);
			revenueData.put("today", todayStats);
			revenueData.put("week", weekStats);
			revenueData.put("month", monthStats);
			
//			// Non fuel sale data
//			Map<String, Object> revenueData = calculateNonFuelRevenue(petrolPumpId, now, startOfToday, startOfWeek,
//					startOfMonth, todayStats, weekStats, monthStats, openingBalance);

			return Map.of(EfuelConstants.MESSAGE, "Fuel revenue details", "revenue", revenueData, EfuelConstants.STATUS,
					EfuelConstants.STATUS_SUCCESS);
		} catch (Exception e) {
			log.error("Error on getting fuel revenue details: {}", e.getMessage(), e);
			throw e;
		}
	}

	/**
	 *  Non fuel sale data
	 * @param petrolPumpId
	 * @param now
	 * @param startOfToday
	 * @param startOfWeek
	 * @param startOfMonth
	 * @param todayStats
	 * @param weekStats
	 * @param monthStats
	 * @param openingBalance
	 * @return
	 */
	private Map<String, Object> calculateNonFuelRevenue(Integer petrolPumpId, LocalDateTime now,
			LocalDateTime startOfToday, LocalDateTime startOfWeek, LocalDateTime startOfMonth,
			Map<String, Object> todayStats, Map<String, Object> weekStats, Map<String, Object> monthStats,
			double openingBalance) {
		LocalDate today = startOfToday.toLocalDate();
		LocalDate week = startOfWeek.toLocalDate();
		LocalDate month = startOfMonth.toLocalDate();
		
		String startDateToday = today.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));
		String startDateWeek = week.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));
		String startDateMonth = month.format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));
		String endDate = now.toLocalDate().plusDays(1).format(DateTimeFormatter.ofPattern("dd-MM-yyyy"));

		List<NonFuelSaleDto> nonFuelSaleToday = nonFuelSaleRepository.findSummaryByPumpAndSoldDateRange(
				petrolPumpId, startDateToday, endDate);
		List<NonFuelSaleDto> nonFuelSaleThisWeek = nonFuelSaleRepository.findSummaryByPumpAndSoldDateRange(
				petrolPumpId, startDateWeek, endDate);
		List<NonFuelSaleDto> nonFuelSaleThisMonth = nonFuelSaleRepository.findSummaryByPumpAndSoldDateRange(
				petrolPumpId, startDateMonth, endDate);

		double totalQuantityOfNonFuelSaleToday = nonFuelSaleToday.stream()
				.mapToDouble(dto -> dto.getQuantity() != null ? dto.getQuantity() : 0.0).sum();

		double totalAmountOfNonFuelSaleToday = nonFuelSaleToday.stream()
				.mapToDouble(dto -> dto.getTotal() != null ? dto.getTotal() : 0.0).sum();

		Map<String, Object> nonFuelSaleTodayMap = new HashMap<>();
		nonFuelSaleTodayMap.put("total_volume", totalQuantityOfNonFuelSaleToday);
		nonFuelSaleTodayMap.put("total_revenue", totalAmountOfNonFuelSaleToday);

		double totalQuantityOfNonFuelSaleThisWeek = nonFuelSaleThisWeek.stream()
				.mapToDouble(dto -> dto.getQuantity() != null ? dto.getQuantity() : 0.0).sum();

		double totalAmountOfNonFuelSaleThisWeek = nonFuelSaleThisWeek.stream()
				.mapToDouble(dto -> dto.getTotal() != null ? dto.getTotal() : 0.0).sum();

		Map<String, Object> nonFuelSaleThisWeekMap = new HashMap<>();
		nonFuelSaleThisWeekMap.put("total_volume", totalQuantityOfNonFuelSaleThisWeek);
		nonFuelSaleThisWeekMap.put("total_revenue", totalAmountOfNonFuelSaleThisWeek);

		double totalQuantityOfNonFuelSaleThisMonth = nonFuelSaleThisMonth.stream()
				.mapToDouble(dto -> dto.getQuantity() != null ? dto.getQuantity() : 0.0).sum();

		double totalAmountOfNonFuelSaleThisMonth = nonFuelSaleThisMonth.stream()
				.mapToDouble(dto -> dto.getTotal() != null ? dto.getTotal() : 0.0).sum();

		Map<String, Object> nonFuelSaleThisMonthMap = new HashMap<>();
		nonFuelSaleThisMonthMap.put("total_volume", totalQuantityOfNonFuelSaleThisMonth);
		nonFuelSaleThisMonthMap.put("total_revenue", totalAmountOfNonFuelSaleThisMonth);
		//Sum the today revenue
		double combinedTodayVolume =
		        ((Double) todayStats.get("total_volume")) +
		        ((Double) nonFuelSaleTodayMap.get("total_volume"));

		double combinedTodayRevenue =
		        ((Double) todayStats.get("total_revenue")) +
		        ((Double) nonFuelSaleTodayMap.get("total_revenue"));
		
		Map<String, Object> combinedTodayMap = new HashMap<>();
		combinedTodayMap.put("total_volume", combinedTodayVolume);
		combinedTodayMap.put("total_revenue", combinedTodayRevenue);
		
		//Sum the week revenue
		double combinedWeekVolume =
		        ((Double) weekStats.get("total_volume")) +
		        ((Double) nonFuelSaleThisWeekMap.get("total_volume"));

		double combinedWeekRevenue =
		        ((Double) weekStats.get("total_revenue")) +
		        ((Double) nonFuelSaleThisWeekMap.get("total_revenue"));
		
		Map<String, Object> combinedWeekMap = new HashMap<>();
		combinedWeekMap.put("total_volume", combinedWeekVolume);
		combinedWeekMap.put("total_revenue", combinedWeekRevenue);
		
		//Sum the month revenue
		double combinedMonthVolume =
		        ((Double) monthStats.get("total_volume")) +
		        ((Double) nonFuelSaleThisMonthMap.get("total_volume"));

		double combinedMonthRevenue =
		        ((Double) monthStats.get("total_revenue")) +
		        ((Double) nonFuelSaleThisMonthMap.get("total_revenue"));
		
		Map<String, Object> combinedMonthMap = new HashMap<>();
		combinedMonthMap.put("total_volume", combinedMonthVolume);
		combinedMonthMap.put("total_revenue", combinedMonthRevenue);
		
		// Prepare response
		Map<String, Object> revenueData = new LinkedHashMap<>();
		revenueData.put("todayOpeningBalance", openingBalance);
		revenueData.put("today", combinedTodayMap);
		revenueData.put("week", combinedWeekMap);
		revenueData.put("month", combinedMonthMap);
		return revenueData;
	}

//    @Override
//    public Map<String, Object> getLastSixMonthsSaleDates(Integer petrolPumpId) {
//        try {
//            if (petrolPumpId == null) {
//                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
//            }
//
//            // ✅ Today’s date
//            LocalDate today = LocalDate.now();
//
//            // ✅ Start date (6 months back from today, inclusive)
//            LocalDate startDate = today.minusMonths(6).withDayOfMonth(1);
//
//            // ✅ Fetch all sales for last 6 months
//            List<Sale> sales = saleRepository.findByPetrolPumpIdAndSaleDateBetween(
//                    petrolPumpId,
//                    startDate.toString(),
//                    today.toString()
//            );
//
//            // 🔹 Map of saleDate -> Sale
//            Map<LocalDate, Sale> saleMap = sales.stream()
//                    .filter(s -> s.getSaleDate() != null)
//                    .collect(Collectors.toMap(
//                            s -> LocalDate.parse(s.getSaleDate(), DateTimeFormatter.ofPattern("yyyy-MM-dd")),
//                            s -> s,
//                            (s1, s2) -> s1
//                    ));
//
//            DateTimeFormatter displayFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//            DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("MMMM yyyy", Locale.ENGLISH);
//
//            // ✅ Final Response
//            Map<String, List<Map<String, Object>>> result = new LinkedHashMap<>();
//
//            LocalDate iterDate = today;
//            while (!iterDate.isBefore(startDate)) {
//                String monthKey = iterDate.format(monthFormatter).toUpperCase();
//
//                result.putIfAbsent(monthKey, new ArrayList<>());
//
//                Map<String, Object> dayEntry = new LinkedHashMap<>();
//                dayEntry.put("date", iterDate.format(displayFormatter));
//
//                if (saleMap.containsKey(iterDate)) {
//                    Sale sale = saleMap.get(iterDate);
//                    dayEntry.put("user", sale.getUserId() != null ? sale.getUserId().toString() : "N/A");
//                    dayEntry.put("remark", sale.getDailySalesReport() != null ? sale.getDailySalesReport() : "");
//                    dayEntry.put("status", "Submitted");
//                } else {
//                    dayEntry.put("user", "N/A");
//                    dayEntry.put("status", "Not Submitted");
//                }
//
//                result.get(monthKey).add(dayEntry);
//
//                iterDate = iterDate.minusDays(1);
//            }
//
//            return result;
//
//        } catch (Exception e) {
//            throw new RuntimeException(e);
//        }
//    }

	@Override
	public Map<String, List<Map<String, Object>>> getLastSixMonthsSaleDates(Integer petrolPumpId) {
		try {
			if (petrolPumpId == null) {
				throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
			}

			DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

// Today
			LocalDate today = LocalDate.now();
			String todayStr = today.format(formatter);

// 6 months back (start of month)
			LocalDate startDate = today.minusMonths(6).withDayOfMonth(1);
			String startDateStr = startDate.format(formatter);

// Fetch by string range
			List<Sale> sales = saleRepository.findByPetrolPumpIdAndSaleDateBetween(petrolPumpId, startDateStr,
					todayStr);

			// 🔹 Formatter for DB stored String saleDate
			DateTimeFormatter dbFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

			// 🔹 Map<LocalDate, Sale>
			Map<LocalDate, Sale> saleMap = new HashMap<>();
			for (Sale s : sales) {
				if (s.getSaleDate() != null) {
					LocalDate saleLocalDate = LocalDate.parse(s.getSaleDate(), dbFormatter);
					saleMap.put(saleLocalDate, s);
				}
			}

			// 🔹 Formatters for output
			DateTimeFormatter displayFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
			DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("MMMM yyyy", Locale.ENGLISH);

			// ✅ Final Response
			Map<String, List<Map<String, Object>>> result = new LinkedHashMap<>();

			LocalDate iterDate = today;
			while (!iterDate.isBefore(startDate)) {
				String monthKey = iterDate.format(monthFormatter).toUpperCase();
				result.putIfAbsent(monthKey, new ArrayList<>());

				Map<String, Object> dayEntry = new LinkedHashMap<>();
				dayEntry.put("date", iterDate.format(displayFormatter));

				if (saleMap.containsKey(iterDate)) {
					Sale sale = saleMap.get(iterDate);
					dayEntry.put("user", sale.getUser() != null ? sale.getUser().getFullName() : "N/A");
					dayEntry.put("remark", sale.getDailySalesReport() != null ? sale.getDailySalesReport() : "");
					dayEntry.put("status", "Submitted");
				} else {
					dayEntry.put("user", "N/A");
					dayEntry.put("status", "Not Submitted");
				}

				result.get(monthKey).add(dayEntry);

				iterDate = iterDate.minusDays(1);
			}

			return result;

		} catch (Exception e) {
			throw new RuntimeException(e);
		}
	}

	private double truncateTo2DecimalPlaces(double value) {
		return BigDecimal.valueOf(value).setScale(2, RoundingMode.DOWN).doubleValue();
	}

	private Map<String, Object> formatStats(Map<String, Object> stats) {
		Map<String, Object> formatted = new HashMap<>();
		for (Map.Entry<String, Object> entry : stats.entrySet()) {
			Object value = entry.getValue();
			if (value instanceof Number) {
				double val = ((Number) value).doubleValue();
				formatted.put(entry.getKey(), truncateTo2DecimalPlaces(val));
			} else {
				formatted.put(entry.getKey(), value);
			}
		}
		return formatted;
	}

}
