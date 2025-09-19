package com.efuel.controller;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.core.io.Resource;
import org.springframework.core.io.InputStreamResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import com.efuel.constants.EfuelConstants;
import com.efuel.helper.DensityExcelExporter;
import com.efuel.input.DensityDetailsFullRequest;
import com.efuel.response.DensityDetailsResponse;
import com.efuel.service.DensityService;
import com.efuel.service.TankService;
import com.fasterxml.jackson.databind.ObjectMapper;

import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;

@RequiredArgsConstructor
@RestController
@RequestMapping("efuel/densityDetails")
public class DensityDetailsController {
	private final DensityService densityService;
	private final DensityExcelExporter densityExcelExporter;
	private final TankService tankService;

	@PostMapping("/registerDensityDetails")
	public ResponseEntity<?> registerDensityDetails(@RequestPart("data") String data,
			@RequestPart("multipartFile") List<List<MultipartFile>> multipartFiles) {
		try {
			ObjectMapper objectMapper = new ObjectMapper();
			// Expecting a JSON array string
			List<DensityDetailsFullRequest> requests = Arrays.asList(
					objectMapper.readValue(data, DensityDetailsFullRequest[].class));

			Map<String, Object> message = densityService.saveDensityDetails(requests, multipartFiles);
			return ResponseEntity.ok(message);
		} catch (Exception e) {
			e.printStackTrace();
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Map.of(EfuelConstants.MESSAGE, "Error: " + e.getMessage()));
		}
	}

	@PutMapping("/updateDensityDetails")
	public ResponseEntity<Map<String, Object>> updateDensityDetails(@RequestPart("data") String data,
																	@RequestPart("multipartFile")  List<List<MultipartFile>> files) {

		try {
			// Convert JSON string to Java object
			ObjectMapper objectMapper = new ObjectMapper();
			List<DensityDetailsFullRequest> requests = Arrays.asList(
					objectMapper.readValue(data, DensityDetailsFullRequest[].class));
			// Call service with deserialized object
			Map<String, Object> response = densityService.updateDensityDetails(requests, files);
			return ResponseEntity.ok(response);

		} catch (Exception e) {
			return ResponseEntity.badRequest().body(Map.of("message", "Invalid request: " + e.getMessage()));
		}
	}

	@GetMapping("/getAllDatesForSubmittedOrnot")
	public ResponseEntity<?> getAllDatesForSubmittedOrnot(@RequestParam Integer petrolPumpId) {
		return ResponseEntity.ok(densityService.getLastSixMonthsReport(petrolPumpId));
	}

	@GetMapping("/density-details")
	public ResponseEntity<?> getByDateAndFuelType(@RequestParam String date, @RequestParam Integer petrolPumpId) throws Exception {
		Map<String, Object> result = densityService.getDensityDetailsByDateAndPetrolPumpId(date, petrolPumpId);

		Map<String, Object> response = new HashMap<>();

		if (result == null) {
			response.put("status", HttpStatus.NOT_FOUND.value());
			response.put("message", "No density details found for the given date and fuel type");
			response.put("data", null);
			return new ResponseEntity<>(response, HttpStatus.NOT_FOUND);
		}

//		response.put("status", HttpStatus.OK.value());
//		response.put("message", "Density details fetched successfully");
//		response.put("data", result);
		return new ResponseEntity<>(result, HttpStatus.OK);
	}

	@GetMapping("/export-density-details")
	public ResponseEntity<?> exportDensityDetails(HttpServletResponse response, @RequestParam String startDate,
			@RequestParam String endDate, @RequestParam Integer petrolPumpId) throws java.io.IOException {
		List<DensityDetailsResponse> data = densityService.getDensityDetailsBetweenDates(startDate, endDate,
				petrolPumpId); // Your service method
		System.err.println(data);
		return exportDensityData(data, response);
	}

	public ResponseEntity<?> exportDensityData(List<DensityDetailsResponse> dataList, HttpServletResponse response)
			throws java.io.IOException {

		if (dataList == null || dataList.isEmpty()) {
			return ResponseEntity.status(HttpStatus.BAD_REQUEST)
					.body(Map.of("status", HttpStatus.BAD_REQUEST.value(), "message", "No data available to export"));
		}

		// This will write to response directly and return true/false if needed
		boolean exported = densityExcelExporter.exportToExcel(dataList, response);

		if (exported) {
			return ResponseEntity.ok().build(); // File already written to response
		} else {
			return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
					.body(Map.of("status", 500, "message", "Failed to export Excel"));
		}
	}

	@GetMapping("/by-fuel-type")
	public ResponseEntity<Map<String, Object>> getAllTankByFuelType(@RequestParam Integer petrolPumpId,
			@RequestParam String fuelType) {
		Map<String, Object> response = tankService.getAllTankByFuelType(petrolPumpId, fuelType);
		return ResponseEntity.ok(response);
	}

//	@GetMapping("/excel-report")
//	public ResponseEntity<Resource> downloadReport(
//			@RequestParam Integer petrolPumpId,
//			@RequestParam String startDate,
//			@RequestParam String endDate) {
//		try {
////			DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
//			DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
//			LocalDateTime start = LocalDate.parse(startDate, formatter).atStartOfDay();
//			LocalDateTime end = LocalDate.parse(endDate, formatter).atTime(23, 59, 59);
//
//			ByteArrayInputStream stream = densityService.generateExcelReport(petrolPumpId, start, end);
//			InputStreamResource resource = new InputStreamResource(stream);
//
//			return ResponseEntity.ok()
//					.header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=density_report.xlsx")
//					.contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
//					.body(resource);
//		} catch (Exception e) {
//			if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
//				return ResponseEntity.status(HttpStatus.BAD_REQUEST)
//						.header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=error.txt")
//						.contentType(MediaType.TEXT_PLAIN)
//						.body(new InputStreamResource(new ByteArrayInputStream(e.getMessage().getBytes())));
//			} else if (e.getMessage().equalsIgnoreCase("Failed to fetch density details for report generation.")) {
//				return ResponseEntity.status(HttpStatus.NOT_FOUND)
//						.header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=error.txt")
//						.contentType(MediaType.TEXT_PLAIN)
//						.body(new InputStreamResource(new ByteArrayInputStream(e.getMessage().getBytes())));
//			} else {
//				return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
//						.header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=error.txt")
//						.contentType(MediaType.TEXT_PLAIN)
//						.body(null);
//			}
//
//		}
//	}

@GetMapping("/excel-report")
public ResponseEntity<?> downloadReport(
        @RequestParam Integer petrolPumpId,
        @RequestParam String startDate,
        @RequestParam String endDate) {
    try {
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
        LocalDateTime start = LocalDate.parse(startDate, formatter).atStartOfDay();
        LocalDateTime end = LocalDate.parse(endDate, formatter).atTime(23, 59, 59);

        ByteArrayInputStream stream = densityService.generateExcelReport(petrolPumpId, start, end);

        InputStreamResource resource = new InputStreamResource(stream);

        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=density_report.xlsx")
                .contentType(MediaType.parseMediaType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .body(resource);

    } catch (Exception e) {
        // return JSON instead of file
        Map<String, Object> errorResponse = new HashMap<>();

        if (EfuelConstants.NEED_ALL_DETAILS.equalsIgnoreCase(e.getMessage())) {
            errorResponse.put("status", HttpStatus.BAD_REQUEST.value());
            errorResponse.put("message", EfuelConstants.NEED_ALL_DETAILS);
            return ResponseEntity.badRequest().body(errorResponse);
        } else if ("No data found for the given criteria".equalsIgnoreCase(e.getMessage())) {
            errorResponse.put("status", HttpStatus.NOT_FOUND.value());
            errorResponse.put("message", "No data found for the given criteria");
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(errorResponse);
        } else {
            errorResponse.put("status", HttpStatus.INTERNAL_SERVER_ERROR.value());
            errorResponse.put("message", "Something went wrong while generating report");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(errorResponse);
        }
    }
}


    @GetMapping("/last-six-months-density-data")
    public ResponseEntity<?> lastSixMonthsData(@RequestParam Integer petrolPumpId) {
        try {
            Map<String, List<Map<String, Object>>> data = densityService.getAllDatesWithDensityRegisteredStatus(petrolPumpId);
            return ResponseEntity.ok(data);
        } catch (RuntimeException e) {
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }




}
