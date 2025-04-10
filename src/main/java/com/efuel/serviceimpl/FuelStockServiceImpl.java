package com.efuel.serviceimpl;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.FuelStockInput;
import com.efuel.model.FuelStock;
import com.efuel.repository.FuelStockRepository;
import com.efuel.repository.NonFuelStockRepository;
import com.efuel.response.*;
import com.efuel.service.FuelStockService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class FuelStockServiceImpl implements FuelStockService {

    private final FuelStockRepository fuelStockRepository;
    private final NonFuelStockRepository nonFuelStockRepository;

    @Override
    public Map<String, Object> getFuelStock(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            List<FuelStockResponse> responses = fuelStockRepository.getAllFuelStock(petrolPumpId);
            if (CollectionUtils.isNotEmpty(responses)){
                return Map.of(EfuelConstants.MESSAGE, "All fuel stock list", "Fuel_stock_list", responses);
            }
            throw new RuntimeException("fuel stock data not available");
        }catch (Exception e){
            log.error("error on fetching data for fuel stock {} :",e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getAllNonFuelStock(Integer petrolPumpId) {
        try {
            if (petrolPumpId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<NonFuelStockResponse> responses = nonFuelStockRepository.getAllNonFuelStock(petrolPumpId);
            if (CollectionUtils.isEmpty(responses)) {
                throw new RuntimeException("Fuel stock data not available");
            }

            // Group by productCategory -> productType -> list of product details
            Map<String, Map<String, List<NonFuelProductResponse>>> groupedMap = responses.stream()
                    .collect(Collectors.groupingBy(
                            NonFuelStockResponse::getProductCategory,
                            Collectors.groupingBy(
                                    NonFuelStockResponse::getProductType,
                                    Collectors.mapping(r -> new NonFuelProductResponse(
                                            r.getId(),
                                            r.getProductName(),
                                            r.getQuantity(),
                                            r.getExpiryDay(),
                                            r.getPrice()
                                    ), Collectors.toList())
                            )
                    ));

            // Convert grouped data into required JSON structure
            List<NonFuelStockCategory> categoryGroupList = groupedMap.entrySet().stream()
                    .map(categoryEntry -> {
                        String category = categoryEntry.getKey();
                        List<NonFuelProductTypeGroup> productTypes = categoryEntry.getValue().entrySet().stream()
                                .map(typeEntry -> new NonFuelProductTypeGroup(typeEntry.getKey(), typeEntry.getValue()))
                                .collect(Collectors.toList());
                        return new NonFuelStockCategory(category, productTypes);
                    })
                    .toList();

            return Map.of(
                    EfuelConstants.MESSAGE, "All non fuel stock list",
                    "Non_Fuel_stock_list", categoryGroupList
            );

        } catch (Exception e) {
            log.error("Error on fetching data for non fuel stock {} :", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> createFuelStock(FuelStockInput fuelStockInput) {
        try {
            if (isValidInput(fuelStockInput)){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            FuelStock oldFuelStock = fuelStockRepository.findByFuelType(fuelStockInput.getFuelType());
            if (oldFuelStock == null){
                FuelStock newFuelStock = FuelStock.builder()
                        .fuelType(fuelStockInput.getFuelType())
                        .stockLevel(fuelStockInput.getStockLevel())
                        .tankCapacity(fuelStockInput.getTankCapacity())
                        .petrolPumpId(fuelStockInput.getPetrolPumpId())
                        .build();
                fuelStockRepository.save(newFuelStock);
                return Map.of(EfuelConstants.MESSAGE,"fuel stock added successfully");
            }else {
                throw new RuntimeException("The "+ fuelStockInput.getFuelType() + " fuel stock is already available, please add a new fuel type");
            }
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private static boolean isValidInput(FuelStockInput fuelStockInput) {
        return fuelStockInput == null || fuelStockInput.getFuelType() == null || fuelStockInput.getStockLevel() == null || fuelStockInput.getTankCapacity() == null || fuelStockInput.getPetrolPumpId() == null;
    }


}
