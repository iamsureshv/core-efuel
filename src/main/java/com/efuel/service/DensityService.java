package com.efuel.service;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import com.efuel.input.DensityDetailsFullRequest;
import com.efuel.response.DensityDetailsResponse;

@Service
public interface DensityService {
	public Map<String, Object> saveDensityDetails(List<DensityDetailsFullRequest> requests, List<MultipartFile> files);

    public String uploadDensityExcel(MultipartFile file) throws Exception;

	public Map<String, Object> updateDensityDetails(List<DensityDetailsFullRequest> requests,  List<MultipartFile> files);

	public Map<String, List<Map<String, String>>> getLastSixMonthsReport(Integer petrolpumpId);

	Map<String, Object> getDensityDetailsByDateAndPetrolPumpId(String storeDate, Integer petrolPumpId) throws Exception;

	public List<DensityDetailsResponse> getDensityDetailsBetweenDates(String startDate, String endDate,
			Integer petrolPumpId);

	public Map<String, Object> getAllTankDetails(Integer petrolPumpId);

	ByteArrayInputStream generateExcelReport(Integer petrolPumpId, LocalDateTime startDate, LocalDateTime endDate) throws IOException;

    Map<String, List<Map<String, Object>>> getAllDatesWithDensityRegisteredStatus(Integer petrolPumpId);
}
