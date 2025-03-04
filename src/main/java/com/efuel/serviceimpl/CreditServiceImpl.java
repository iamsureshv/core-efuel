package com.efuel.serviceimpl;

import com.efuel.input.CreditApproveInput;
import com.efuel.input.FuelTypeCreditInput;
import com.efuel.input.NonFuelTypeInput;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.CreditApprovalResponse;
import com.efuel.response.FuelTypeCreditResponse;
import com.efuel.response.NonFuelTypeResponse;
import com.efuel.service.CreditService;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
@Slf4j
public class CreditServiceImpl implements CreditService {

    private final CreditRepository creditRepository;
    private final CustomerRepository customerRepository;
    private final VehicleRepository vehicleRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;


    @Override
    public String initiateCreditForFuel(FuelTypeCreditInput request) {
        try {
            try {
                FuelType.valueOf(request.getFuelType().toUpperCase());
            } catch (IllegalArgumentException e) {
                throw new RuntimeException("Invalid fuel type: " + request.getFuelType());
            }

            Customer customer = customerRepository.findById(request.getCustomerId())
                    .orElseThrow(() -> new RuntimeException("Customer not found"));

            User createdByUser = userRepository.findByFullName(request.getCreatedBy())
                    .orElseThrow(() -> new RuntimeException("Creator not found"));

            if (createdByUser.getRole().getId() != 1 && createdByUser.getRole().getId() != 2 && createdByUser.getRole().getId() != 3) {
                throw new RuntimeException("Creator must be a Manager, Customer Attendant, or an Admin");
            }

            CreditDetails creditDetails = new CreditDetails();
            creditDetails.setDriverName(request.getDriverFullName());
            creditDetails.setVehicleNumber(request.getVehicleNumber());
            creditDetails.setCreditAmount(request.getAmount());
            creditDetails.setCreatedBy(request.getCreatedBy());
            creditDetails.setStatus("Pending");
            creditDetails.setCreditRequestType(CreditRequestType.FUEL);
            creditDetails.setCustomer(customer);
            creditDetails.setUser(createdByUser);
            creditRepository.save(creditDetails);

            VehicleDetails vehicleDetails = new VehicleDetails();
            vehicleDetails.setAmount(request.getAmount());
            vehicleDetails.setFuelType(FuelType.valueOf(request.getFuelType().toUpperCase()));
            vehicleDetails.setFillType(request.getFillType().toUpperCase());
            vehicleDetails.setRequestedLitres(request.getRequestedLiters());
            vehicleRepository.save(vehicleDetails);

            creditDetails.setVehicleDetails(vehicleDetails);
            creditRepository.save(creditDetails);

            FuelTypeCreditResponse fuelCreditResponse = new FuelTypeCreditResponse();
            fuelCreditResponse.setDriverFullName(creditDetails.getDriverName());
            fuelCreditResponse.setVehicleNumber(creditDetails.getVehicleNumber());
            fuelCreditResponse.setFuelType(request.getFuelType());
            fuelCreditResponse.setFillType(request.getFillType());
            fuelCreditResponse.setAmount(creditDetails.getCreditAmount());
            fuelCreditResponse.setRequestedLiters(vehicleDetails.getRequestedLitres());
            fuelCreditResponse.setCreatedBy(creditDetails.getCreatedBy());
            fuelCreditResponse.setCustomerId(customer.getId());

            return "Create Fuel Type credit for customer ID: " + customer.getId();
        } catch (DuplicateKeyException e) {
            throw new RuntimeException("Error: Vehicle number already exists.");
        } catch (Exception e) {
            throw new RuntimeException("Error initiating credits: " + e.getMessage());
        }
    }

    @Override
    public String initiateCreditForNonFuel(NonFuelTypeInput request) {
        log.info("Searching for creator with full name: " + request.getCreatedBy());

        Customer customer = customerRepository.findById(request.getCustomerId())
                .orElseThrow(() -> new RuntimeException("Customer not found"));

        User createdByUser = userRepository.findByFullName(request.getCreatedBy())
                .orElseThrow(() -> new RuntimeException("Creator not found"));

        if (createdByUser.getRole().getId() != 1 && createdByUser.getRole().getId() != 2 && createdByUser.getRole().getId() != 3) {
            throw new RuntimeException("Creator must be a Manager, Customer Attendant, or an Admin");
        }
        userRepository.findById(createdByUser.getId())
                .orElseThrow(() -> new RuntimeException("User not found"));

        CreditDetails creditDetails = new CreditDetails();
        creditDetails.setDriverName(request.getDriverFullName());
        creditDetails.setVehicleNumber(request.getVehicleNumber());
        creditDetails.setCreatedBy(request.getCreatedBy());
        creditDetails.setStatus("Pending");
        creditDetails.setCreditRequestType(CreditRequestType.NON_FUEL);
        creditDetails.setCustomer(customer);
        creditDetails.setUser(createdByUser);

        ProductDetails productDetails = new ProductDetails();
        productDetails.setProductCategory(request.getProductCategory());
        productDetails.setProductName(request.getProductName());
        productDetails.setProductType(request.getProductType());
        productDetails.setUomQuantity(request.getUomQuantity());
        productRepository.save(productDetails);

        creditDetails.setProductDetails(productDetails);
        creditRepository.save(creditDetails);

        return "Credit request has been sent successfully for Fuel type: ";
    }


    @Override
    public FuelTypeCreditResponse getCreditDetailsForFuel(Integer userId, Integer creditId) {
        if (creditId == null) {
            throw new IllegalArgumentException("Credit ID must not be null");
        }

        if (userId != null) {
            userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        }

        CreditDetails creditDetails = creditRepository.findByIdAndCreditRequestType(creditId, CreditRequestType.FUEL)
                .orElseThrow(() -> new RuntimeException("Fuel credit details not found"));

        FuelTypeCreditResponse fuelTypeCreditResponse = new FuelTypeCreditResponse();
        fuelTypeCreditResponse.setDriverFullName(creditDetails.getDriverName());
        fuelTypeCreditResponse.setVehicleNumber(creditDetails.getVehicleNumber());
        fuelTypeCreditResponse.setAmount(creditDetails.getCreditAmount());
        fuelTypeCreditResponse.setFillType(creditDetails.getVehicleDetails().getFillType());
        fuelTypeCreditResponse.setFuelType(String.valueOf(creditDetails.getVehicleDetails().getFuelType()));
        fuelTypeCreditResponse.setRequestedLiters(creditDetails.getVehicleDetails().getRequestedLitres());
        fuelTypeCreditResponse.setCustomerId(creditDetails.getCustomer().getId());
        fuelTypeCreditResponse.setCreatedBy(creditDetails.getCreatedBy());

        return fuelTypeCreditResponse;
    }

    @Override
    public NonFuelTypeResponse getCreditDetailsForNonFuel(Integer userId, Integer creditId) {
        if (userId != null) {
            userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        }

        CreditDetails creditDetails = creditRepository.findByIdAndCreditRequestType(creditId, CreditRequestType.NON_FUEL)
                .orElseThrow(() -> new RuntimeException("Non-fuel credit details not found"));

        NonFuelTypeResponse nonFuelTypeResponse = new NonFuelTypeResponse();
        nonFuelTypeResponse.setDriverFullName(creditDetails.getDriverName());
        nonFuelTypeResponse.setCreatedBy(creditDetails.getCreatedBy());
        nonFuelTypeResponse.setProductType(creditDetails.getProductDetails().getProductType());
        nonFuelTypeResponse.setVehicleNumber(creditDetails.getVehicleNumber());
        nonFuelTypeResponse.setProductName(creditDetails.getProductDetails().getProductName());
        nonFuelTypeResponse.setUomQuantity(creditDetails.getProductDetails().getUomQuantity());
        nonFuelTypeResponse.setCustomerId(creditDetails.getCustomer().getId());
        nonFuelTypeResponse.setProductCategory(creditDetails.getProductDetails().getProductCategory());

        return nonFuelTypeResponse;
    }


    @Transactional
    public CreditApprovalResponse approveCredit(Integer customerId, Integer creditId, List<CreditApproveInput> approvals, String remarks, boolean approve, Integer approverId) {
        Customer customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new RuntimeException("Customer not found"));

        User approver = userRepository.findById(approverId)
                .orElseThrow(() -> new RuntimeException("Approver not found"));

        for (CreditApproveInput approval : approvals) {
            CreditDetails creditDetails = creditRepository.findById(approval.getCreditId())
                    .orElseThrow(() -> new RuntimeException("Credit not found"));

            if (!creditDetails.getCustomer().getId().equals(customer.getId())) {
                throw new RuntimeException("Customer and credit do not match.");
            }

            if (creditDetails.getCreatedBy().equals("customer_attendant") && (approver.getRole().getId() != 1 && approver.getRole().getId() != 3)) {
                throw new RuntimeException("Only Manager or Admin can approve credits created by Customer Attendant.");
            } else if (creditDetails.getCreatedBy().equals("manager") && approver.getRole().getId() != 3) {
                throw new RuntimeException("Only Admin can approve credits created by Manager.");
            } else if (creditDetails.getCreatedBy().equals("admin")) {
                throw new RuntimeException("Credits created by Admin do not need approval.");
            }

            if (approve) {
                creditDetails.setStatus("APPROVED");
                creditDetails.setRemarks(null);
                creditDetails.setApprovedQuantity(approval.getApproveQuantity());
            } else {
                if (remarks == null || remarks.isEmpty()) {
                    throw new RuntimeException("Remarks are mandatory for rejection.");
                }
                creditDetails.setStatus("REJECTED");
                creditDetails.setRemarks(remarks);
                creditDetails.setApprovedQuantity(null);
            }

            creditRepository.save(creditDetails);
        }

        CreditApprovalResponse response = new CreditApprovalResponse();
        response.setCustomerId(customer.getId());
        response.setApprovals(approvals);
        response.setRemarks(remarks);

        return response;
    }
}