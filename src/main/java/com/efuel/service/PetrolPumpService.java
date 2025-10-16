package com.efuel.service;

import com.efuel.input.FuelPriceInput;
import com.efuel.input.InitialSetUpInput;
import com.efuel.input.PetrolPumpRequest;
import com.efuel.input.SellerMarginInput;
import com.efuel.model.User;
import com.efuel.response.AttendantListResponse;
import com.efuel.response.FuelPriceResponse;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.Map;

@Service
public interface PetrolPumpService {

	Map<String, Object> registerPetrolPump(PetrolPumpRequest request);

	public String uploadPetrolPumpData(MultipartFile file);

    String performInitialSetup(InitialSetUpInput req);

	String checkAndUpdateSubscriptionStatus(Integer petrolPumpId);

	Map<String, Object> updateFuelPrice(List<FuelPriceInput> fuelPriceInput, String action);

	Map<String, Object> approveOrRejectFuelPriceRequest(Integer id , String status, String remark);

	Map<String, Object> getAllFuelTypeOfPetrolPump(Integer petrolPumpId);

	Map<String, Object> updatedSellerMargin(List<SellerMarginInput> sellerMarginInputs);

    boolean updateDropdownValue(String key, String oldValue, String newValue, Integer pumpId);

	boolean deleteDropdownValue(String key, String value, Integer pumpId);


	List<FuelPriceResponse> getFuelTypesAndPricesByPump(Integer petrolPumpId);

	List<AttendantListResponse> getCustomerAttendantsByPumpId(Integer petrolPumpId);

	List<AttendantListResponse> getManagerByPumpId(Integer petrolPumpId);

	String processExcelUpload(MultipartFile file, Integer petrolPumpId) throws Exception;
}
