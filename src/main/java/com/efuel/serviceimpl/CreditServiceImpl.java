package com.efuel.serviceimpl;

import com.efuel.input.FuelTypeCreditInput;
import com.efuel.input.NonFuelTypeInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.service.CreditService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class CreditServiceImpl implements CreditService {

    private final CreditRepository creditRepository;
    private final CustomerRepository customerRepository;
    private final VehicleRepository vehicleRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;


    public String initiateCreditForFuel(FuelTypeCreditInput request) {
        List<FuelTypeCreditInput> fuelCreditList = new ArrayList<>();

        Customer customer = customerRepository.findById(request.getCustomerId())
                .orElseThrow(() -> new RuntimeException("Customer not found"));

        User createdByUser =  userRepository.findByFullName(request.getCreatedBy())
                .orElseThrow(() -> new RuntimeException("Creator not found"));

        if (createdByUser.getRole().getId() != 1 && createdByUser.getRole().getId() != 2 && createdByUser.getRole().getId() != 3) {
            throw new RuntimeException("Creator must be a Manager, Customer Attendant, or an Admin");
        }

        CreditDetails creditDetails = new CreditDetails();
        creditDetails.setDriverName(request.getDriverFullName());
        creditDetails.setVehicleNumber(request.getVehicleNumber());
        creditDetails.setCreditAmount(request.getAmount());
        creditDetails.setCreatedBy(request.getCreatedBy());
        creditDetails.setStatus("PENDING");
        creditDetails.setCreditRequestType(CreditRequestType.FUEL);
        creditDetails.setCustomer(customer);
        creditRepository.save(creditDetails);

        VehicleDetails vehicleDetails = new VehicleDetails();
        vehicleDetails.setAmount(request.getAmount());
        try {
            FuelType fuelType = FuelType.valueOf(request.getFuelType().toUpperCase());
            vehicleDetails.setFuelType(fuelType);
        } catch (IllegalArgumentException e) {
            throw new RuntimeException("Invalid fuel type: " + request.getFuelType());
        }

        vehicleDetails.setFillType(String.valueOf(FillType.valueOf(request.getFillType().toUpperCase())));
        vehicleDetails.setRequestedLitres(request.getRequestedLiters());
        vehicleRepository.save(vehicleDetails);

        creditDetails.setVehicleDetails(vehicleDetails);
        creditRepository.save(creditDetails);

        FuelTypeCreditInput fuelCreditResponse = new FuelTypeCreditInput();
        fuelCreditResponse.setDriverFullName(creditDetails.getDriverName());
        fuelCreditResponse.setVehicleNumber(creditDetails.getVehicleNumber());
        fuelCreditResponse.setFuelType(request.getFuelType());
        fuelCreditResponse.setFillType(request.getFillType());
        fuelCreditResponse.setAmount(creditDetails.getCreditAmount());
        fuelCreditResponse.setRequestedLiters(vehicleDetails.getRequestedLitres());
        fuelCreditResponse.setCreatedBy(creditDetails.getCreatedBy());
        fuelCreditResponse.setCustomerId(customer.getId());
        fuelCreditList.add(fuelCreditResponse);

        return "Create Fuel Type credit for customer ID: " + customer.getId();
    }

    @Override
    public String initiateCreditForNonFuel(NonFuelTypeInput request) {
        List<NonFuelTypeInput> nonFuelTypeInputs=new ArrayList<>();
        Customer customer = customerRepository.findById(request.getCustomerId())
                .orElseThrow(() -> new RuntimeException("Customer not found"));

        User createdByUser =  userRepository.findByFullName(request.getCreatedBy())
                .orElseThrow(() -> new RuntimeException("Creator not found"));

        if (createdByUser.getRole().getId() != 1 && createdByUser.getRole().getId() != 2 && createdByUser.getRole().getId() != 3) {
            throw new RuntimeException("Creator must be a Manager, Customer Attendant, or an Admin");
        }

        CreditDetails creditDetails = new CreditDetails();
        creditDetails.setDriverName(request.getDriverFullName());
        creditDetails.setVehicleNumber(request.getVehicleNumber());
        creditDetails.setCreatedBy(request.getCreatedBy());
        creditDetails.setStatus("PENDING");
        creditDetails.setCreditRequestType(CreditRequestType.NON_FUEL);
        creditDetails.setCustomer(customer);
        creditRepository.save(creditDetails);

        ProductDetails productDetails=new ProductDetails();
        productDetails.setProductCategory(request.getProductCategory());
        productDetails.setProductName(request.getProductName());
        productDetails.setProductType(request.getProductType());
        productRepository.save(productDetails);
        return "Create Non Fuel Type credit for customer ID: " + customer.getId();
    }
}
