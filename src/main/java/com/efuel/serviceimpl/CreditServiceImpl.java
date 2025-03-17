package com.efuel.serviceimpl;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.exceptions.EfuelException;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.CreditService;
import jakarta.persistence.EntityNotFoundException;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.AccessDeniedException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class CreditServiceImpl implements CreditService {

    private final CreditRepository creditRepository;
    private final CustomerRepository customerRepository;
    private final VehicleRepository vehicleRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final UploadImageHelper uploadImageHelper;
    @Value("${shift.upload.path}")
    private String uploadPath;

    @Transactional
    @Override
    public String initiateCreditForFuel(List<FuelTypeCreditInput> requests) {

        Set<String> vehicleNumbers = new HashSet<>();
        try {
            for (FuelTypeCreditInput request : requests) {
                if (vehicleNumbers.contains(request.getVehicleNumber())) {
                    HashMap<String, String> errorMap = new HashMap<>();
                    errorMap.put("duplicateVehicleNumber", request.getVehicleNumber());
                    EfuelException e = new EfuelException("Duplicate vehicle number found: " + request.getVehicleNumber(), errorMap);
                    log.error("Duplicate vehicle number found: {}", request.getVehicleNumber());
                    throw e;
                }

                vehicleNumbers.add(request.getVehicleNumber());
                try {
                    FuelType.valueOf(request.getFuelType().toUpperCase());
                } catch (IllegalArgumentException e) {
                    log.error("Invalid fuel type: {}", request.getFuelType());
                    throw new RuntimeException("Invalid fuel type: " + request.getFuelType());
                }
                Customer customer = customerRepository.findById(request.getCustomerId())
                        .orElseThrow(() -> new RuntimeException("Customer not found"));

                User createdByUser = userRepository.findByEmailId(request.getCreatedByEmailId())
                        .orElseThrow(() -> new RuntimeException("Creator not found"));

                if (createdByUser.getRole().getId() != 1 && createdByUser.getRole().getId() != 2 && createdByUser.getRole().getId() != 3) {
                    log.error("Creator must be a Manager, Customer Attendant, or an Admin");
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
                creditDetails.setCreatedDate(new Date());
                creditRepository.save(creditDetails);

                VehicleDetails vehicleDetails = new VehicleDetails();
                vehicleDetails.setAmount(request.getAmount());
                vehicleDetails.setFuelType(FuelType.valueOf(request.getFuelType().toUpperCase()));
                vehicleDetails.setFillType(request.getFillType().toUpperCase());
                vehicleDetails.setRequestedLitres(request.getRequestedLiters());
                vehicleRepository.save(vehicleDetails);

                creditDetails.setVehicleDetails(vehicleDetails);
                creditRepository.save(creditDetails);
                log.info("Successfully created fuel type credit for customer ID: {}", customer.getId());
            }
            return "Fuel Type credits successfully created.";
        } catch (EfuelException e) {
            log.error("EfuelException occurred: {}", e.getMessage());
            throw e;
        } catch (Exception e) {
            log.error("Error initiating credits: {}", e.getMessage());
            throw e;
        }
    }

    @Transactional
    public String initiateCreditForNonFuel(List<NonFuelTypeInput> requests) {
        Set<String> vehicleNumbers = new HashSet<>();
        try {
            for (NonFuelTypeInput request : requests) {
                log.info("Processing request for vehicle number: {}", request.getVehicleNumber());

                if (vehicleNumbers.contains(request.getVehicleNumber())) {
                    throw new EfuelException("Duplicate vehicle number found: " + request.getVehicleNumber());
                }

                vehicleNumbers.add(request.getVehicleNumber());

                Customer customer = customerRepository.findById(request.getCustomerId())
                        .orElseThrow(() -> new RuntimeException("Customer not found"));
                log.info("Customer found: {}, ID: {}", customer.getName(), customer.getId());

                User createdByUser = userRepository.findByEmailId(request.getCreatedByEmailId())
                        .orElseThrow(() -> new RuntimeException("Creator not found"));
                log.info("Creator found: {}, ID: {}", createdByUser.getFullName(), createdByUser.getId());

                if (createdByUser.getRole().getId() != 1 && createdByUser.getRole().getId() != 2 && createdByUser.getRole().getId() != 3) {
                    throw new RuntimeException("Creator must be a Manager, Customer Attendant, or an Admin");
                }

                for (ProductInput product : request.getProducts()) {
                    log.info("Processing product: {}", product.getProductName());

                    ProductDetails productDetails = new ProductDetails();
                    productDetails.setProductCategory(product.getProductCategory());
                    productDetails.setProductName(product.getProductName());
                    productDetails.setProductType(product.getProductType());
                    productDetails.setUomQuantity(product.getUomQuantity());
                    productDetails = productRepository.save(productDetails);
                    log.info("Product saved: {}, ID: {}", productDetails.getProductName(), productDetails.getId());

                    CreditDetails creditDetails = new CreditDetails();
                    creditDetails.setDriverName(request.getDriverFullName());
                    creditDetails.setVehicleNumber(request.getVehicleNumber());
                    creditDetails.setCreatedBy(request.getCreatedBy());
                    creditDetails.setStatus("Pending");
                    creditDetails.setCreditRequestType(CreditRequestType.NON_FUEL);
                    creditDetails.setCustomer(customer);
                    creditDetails.setCreatedDate(new Date());
                    creditDetails.setUser(createdByUser);
                    creditDetails.setProductDetails(productDetails);

                    creditDetails = creditRepository.save(creditDetails);
                    log.info("Credit saved: {}, ID: {}", creditDetails.getVehicleNumber(), creditDetails.getId());
                }
            }
            return "Non Fuel type credits successfully created";
        } catch (EfuelException e) {
            log.error("EfuelException occurred: {}", e.getMessage(), e);
            throw e;
        } catch (Exception e) {
            log.error("Error initiating credits: {}", e.getMessage(), e);
            throw e;
        }
    }

    @Transactional
    public CreditApprovalResponse approveCredit(Integer customerId, List<CreditApproveInput> approvals, String remarks, boolean approve, Integer approverId) {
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

            // Validate non-fuel type with requested litres
            if (creditDetails.getCreditRequestType() == CreditRequestType.NON_FUEL && approval.getApproveLitres() != null) {
                throw new RuntimeException("Non-fuel credit request should not have requested litres.");
            }

            if (approve) {
                creditDetails.setStatus("Approved");
                creditDetails.setRemarks(null);

                // Handle non-fuel types with products
                if (creditDetails.getCreditRequestType() == CreditRequestType.NON_FUEL) {
                    ProductDetails productDetails = creditDetails.getProductDetails();
                    if (productDetails != null) {
                        if (approval.getApproveQuantity() != null && approval.getApproveQuantity() > productDetails.getUomQuantity()) {
                            throw new RuntimeException("Approved quantity cannot be greater than requested quantity.");
                        }
                        productDetails.setApprovedQuantity(approval.getApproveQuantity());
                        productRepository.save(productDetails);
                    }
                }
                if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
                    VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                    if (vehicleDetails != null) {
                        if (approval.getApproveLitres() != null && approval.getApproveLitres() > vehicleDetails.getRequestedLitres()) {
                            throw new RuntimeException("Approved litres cannot be greater than requested litres.");
                        }
                        vehicleDetails.setApprovedLitres(approval.getApproveLitres());
                        vehicleRepository.save(vehicleDetails);
                    }
                }

                creditDetails.setApprovedBy(approver.getFullName());
            } else {
                if (remarks == null || remarks.isEmpty()) {
                    throw new RuntimeException("Remarks are mandatory for rejection.");
                }
                creditDetails.setStatus("Rejected");
                creditDetails.setRemarks(remarks);
                creditDetails.setApprovedBy(approver.getFullName());
            }

            creditRepository.save(creditDetails);
        }

        CreditApprovalResponse response = new CreditApprovalResponse();
        response.setApprovals(approvals);
        response.setRemarks(remarks);

        return response;
    }


    public List<Map<String, Object>> getCreditDetailsByUserOrCustomer(Integer userId, Integer customerId, String creditReqType) {
        if (userId == null && customerId == null) {
            throw new IllegalArgumentException("Either userId or customerId must be provided");
        }

        if (userId != null) {
            userRepository.findById(userId).orElseThrow(() -> new RuntimeException("User not found"));
        }

        List<CreditDetails> creditDetailsList;

        if (customerId != null) {
            creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(
                    customerId, CreditRequestType.valueOf(creditReqType));
        } else {
            creditDetailsList = creditRepository.findByUserIdAndCreditRequestType(
                    userId, CreditRequestType.valueOf(creditReqType));
        }
        boolean hasApproved = creditDetailsList.stream()
                .anyMatch(cd -> "Approved".equalsIgnoreCase(cd.getStatus()));

        boolean hasPending = creditDetailsList.stream()
                .anyMatch(cd -> "Pending".equalsIgnoreCase(cd.getStatus()));

        if (hasApproved && !hasPending) {
            throw new IllegalStateException("Approved Credit request found for the given criteria.");
        }
        creditDetailsList = creditDetailsList.stream()
                .filter(cd -> "Pending".equalsIgnoreCase(cd.getStatus()))
                .collect(Collectors.toList());

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("No data found for the given criteria.");
        }


        Map<String, List<CreditDetails>> groupedCreditDetailsMap = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> cd.getCreditRequestType().name()));

        return groupedCreditDetailsMap.values().stream()
                .map(this::mapToCombinedResponse)
                .collect(Collectors.toList());
    }


    private Map<String, Object> mapToCombinedResponse(List<CreditDetails> creditDetailsList) {
        Map<String, Object> responseMap = new LinkedHashMap<>();

        if (!creditDetailsList.isEmpty()) {
            CreditDetails sample = creditDetailsList.get(0);

            responseMap.put("customer_name", sample.getCustomer().getName());
            responseMap.put("created_by", sample.getCreatedBy());

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime createdDate = sample.getCreatedDate().toInstant()
                    .atZone(ZoneId.systemDefault())
                    .toLocalDateTime();
            responseMap.put("created_date", createdDate.format(formatter));

            if (sample.getCreditRequestType() == CreditRequestType.FUEL) {
                List<Map<String, Object>> vehicleDetailsList = new ArrayList<>();
                for (CreditDetails creditDetail : creditDetailsList) {
                    if (creditDetail.getCreditRequestType() == CreditRequestType.FUEL &&
                            creditDetail.getVehicleDetails() != null) {
                        Map<String, Object> vehicleDetailMap = new LinkedHashMap<>();
                        vehicleDetailMap.put("driver_name", creditDetail.getDriverName());
                        vehicleDetailMap.put("vehicle_number", creditDetail.getVehicleNumber());
                        vehicleDetailMap.put("fuel_type", creditDetail.getVehicleDetails().getFuelType());
                        vehicleDetailMap.put("fill_type", creditDetail.getVehicleDetails().getFillType());
                        vehicleDetailMap.put("requested_litres", creditDetail.getVehicleDetails().getRequestedLitres());
                        vehicleDetailsList.add(vehicleDetailMap);
                    }
                }
                responseMap.put("vehicleDetails", vehicleDetailsList);
            } else if (sample.getCreditRequestType() == CreditRequestType.NON_FUEL) {
                List<Map<String, Object>> productDetailsList = new ArrayList<>();
                for (CreditDetails creditDetail : creditDetailsList) {
                    if (creditDetail.getCreditRequestType() == CreditRequestType.NON_FUEL &&
                            creditDetail.getProductDetails() != null) {
                        Map<String, Object> productDetailMap = new LinkedHashMap<>();
                        productDetailMap.put("product_category", creditDetail.getProductDetails().getProductCategory());
                        productDetailMap.put("product_type", creditDetail.getProductDetails().getProductType());
                        productDetailMap.put("product_name", creditDetail.getProductDetails().getProductName());
                        productDetailMap.put("requested_quantity", creditDetail.getProductDetails().getUomQuantity());
                        productDetailsList.add(productDetailMap);
                    }
                }
                responseMap.put("productDetails", productDetailsList);
            }
        }

        return responseMap;
    }

    @Override
    @Transactional
    public Customer addCustomerAndVehicles(Integer userId, CustomerVehicleInput request) throws Exception {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        boolean isAdmin = user.getRole().getId() == 3;
        if (!isAdmin) {
            throw new AccessDeniedException("Only admin users can add credit customers.");
        }

        Optional<Customer> existingCustomerByCompanyName = customerRepository.findByCompanyName(request.getCompanyName());
        Optional<Customer> existingCustomerByPhoneNumber = customerRepository.findByPhoneNumber(request.getPhoneNumber());

        if (existingCustomerByCompanyName.isPresent()) {
            throw new IllegalArgumentException("A customer with the company name '" + request.getCompanyName() + "' already exists.");
        }

        if (existingCustomerByPhoneNumber.isPresent()) {
            throw new IllegalArgumentException("A customer with the phone number '" + request.getPhoneNumber() + "' already exists.");
        }

        Customer customer = new Customer();
        customer.setName(request.getName());
        customer.setCompanyName(request.getCompanyName());
        customer.setPhoneNumber(request.getPhoneNumber());
        customer.setAddress(request.getAddress());
        customer.setStatus(request.getStatus());
        customer.setLimitAmount(request.getCreditLimitAmount());
        customer.setRepaymentTerm(request.getRepaymentTerms());
        customer.setInterestRate(request.getInterestRate());

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        customer.setStartDate(LocalDate.parse(request.getCreditStartDate(), formatter));
        customer.setEndDate(LocalDate.parse(request.getCreditEndDate(), formatter));

        MultipartFile identityProofFile = request.getIdentityProofFile();
        if (identityProofFile != null && !identityProofFile.isEmpty()) {
            List<MultipartFile> identityProofFiles = List.of(identityProofFile);
            String uploadedIdentityProofFileName = uploadImageHelper.uploadImages(identityProofFiles).getFileNames().get(0);
            customer.setIdentityProofFilename(uploadedIdentityProofFileName);
        }

        MultipartFile blankChequeFile = request.getBlankChequeFile();
        if (blankChequeFile != null && !blankChequeFile.isEmpty()) {
            List<MultipartFile> blankChequeFiles = List.of(blankChequeFile);
            String uploadedBlankChequeFileName = uploadImageHelper.uploadImages(blankChequeFiles).getFileNames().get(0);
            customer.setBlankChequeFilename(uploadedBlankChequeFileName);
        }

        List<VehicleDetails> vehicles = new ArrayList<>();
        if (request.getVehicles() != null) {
            for (VehicleInput vehicleInput : request.getVehicles()) {
                VehicleDetails vehicle = new VehicleDetails();
                vehicle.setVehicleType(vehicleInput.getVehicleType());
                vehicle.setVehicleNumber(vehicleInput.getVehicleNumber());
                vehicle.setFuelType(FuelType.valueOf(vehicleInput.getFuelType().toUpperCase()));
                vehicle.setTankCapacity(vehicleInput.getTankCapacity());
                vehicle.setCustomer(customer);
                vehicles.add(vehicle);
            }
        }

        customer.setVehicles(vehicles);
        Customer savedCustomer = customerRepository.save(customer);
        vehicleRepository.saveAll(vehicles);

        CreditDetails creditDetails = new CreditDetails();
        creditDetails.setCustomer(savedCustomer);
        if (!vehicles.isEmpty()) {
            creditDetails.setVehicleNumber(vehicles.get(0).getVehicleNumber());
        }
        creditRepository.save(creditDetails);

        return savedCustomer;
    }

    public List<ApprovedMonthResponse> getApprovedRequests() {
        List<CreditDetails> approvedCredits = creditRepository.findByStatus("Approved");
        log.info("Fetched approved credits: " + approvedCredits.size());

        Map<String, List<ApprovedResponse>> groupedByMonth = approvedCredits.stream()
                .map(this::mapToApprovedResponse)
                .collect(Collectors.groupingBy(this::getMonthFromApprovedDate));

        return groupedByMonth.entrySet().stream()
                .map(entry -> new ApprovedMonthResponse(entry.getKey(), entry.getValue()))
                .collect(Collectors.toList());
    }

    private ApprovedResponse mapToApprovedResponse(CreditDetails creditDetails) {
        Customer customer = creditDetails.getCustomer();

        String customerName = (customer != null) ? customer.getName() : null;
        Integer customerId=(customer!=null)?customer.getId():null;
        String approvedBy = creditDetails.getApprovedBy();
        Date approvedDate = (creditDetails.getCreatedDate() != null) ? creditDetails.getCreatedDate() : new Date();
        String creditRequestType = (creditDetails.getCreditRequestType() != null) ? creditDetails.getCreditRequestType().name() : "N/A";

        log.info("Mapping credit details to ApprovedResponse: customerName={}, approvedBy={}, approvedDate={}, creditRequestType={}",
                customerName, approvedBy, approvedDate, creditRequestType);

        return new ApprovedResponse(
                customerName,
                customerId,
                approvedBy,
                approvedDate,
                creditRequestType
        );
    }

    private String getMonthFromApprovedDate(ApprovedResponse response) {
        LocalDate date = LocalDate.parse(
                response.getApprovedDate().toInstant().atZone(ZoneId.systemDefault()).toLocalDate().format(DateTimeFormatter.ofPattern("dd-MM-yyyy")),
                DateTimeFormatter.ofPattern("dd-MM-yyyy"));
        return date.format(DateTimeFormatter.ofPattern("MMMM-yyyy"));
    }

    @Transactional
    public String completeCreditRequests(Integer customerId, List<CreditCompleteInput> inputList,
                                         MultipartFile driverPhoto, MultipartFile receiptPhoto) throws Exception {
        log.info("Received customerId: {}", customerId);

        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerId(customerId);
        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Credit request not found for customerId: " + customerId);
        }

        for (CreditCompleteInput creditCompleteInput : inputList) {
            CreditDetails creditDetails = creditDetailsList.stream()
                    .filter(cd -> cd.getId().equals(creditCompleteInput.getCreditId()))
                    .findFirst()
                    .orElseThrow(() -> new ResourceNotFoundException("Approved Credit request not found for creditId: " + creditCompleteInput.getCreditId()));

            if (!"Approved".equals(creditDetails.getStatus())) {
                throw new ResourceNotFoundException("Approved Credit request not found for creditId: " + creditCompleteInput.getCreditId());
            }

            if (creditDetails.getCustomer() == null) {
                throw new IllegalStateException("CreditDetails customer is null for customerId: " + customerId);
            }

            log.info("Found Approved CreditDetails: {}", creditDetails);

            if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                if (vehicleDetails != null) {
                    vehicleDetails.setGivenLitres(creditCompleteInput.getGivenLitres());
                    vehicleRepository.save(vehicleDetails);
                }
            } else {
                ProductDetails productDetails = creditDetails.getProductDetails();
                if (productDetails != null) {
                    productDetails.setGivenQuantity(creditCompleteInput.getGivenQuantity());
                    productRepository.save(productDetails);
                }
            }

            if (driverPhoto != null && !driverPhoto.isEmpty()) {
                String driverPhotoFileName = saveFile(driverPhoto);
                creditDetails.setDriverPhoto(driverPhotoFileName);
            }

            if (receiptPhoto != null && !receiptPhoto.isEmpty()) {
                String receiptPhotoFileName = saveFile(receiptPhoto);
                creditDetails.setReceiptPhoto(receiptPhotoFileName);
            }

            creditRepository.save(creditDetails);
        }

        return "Credit request completed successfully.";
    }

    @Override
    public List<CreditCompletedDetailResponse> fetchApprovedFuelCreditDetails(Integer customerId) throws Exception {
        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(customerId, CreditRequestType.FUEL);
        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Fuel credit details not found for customerId: " + customerId);
        }

        Map<String, CreditCompletedDetailResponse> responseMap = new HashMap<>();
        for (CreditDetails creditDetails : creditDetailsList) {
            if (!"Approved".equals(creditDetails.getStatus())) {
                continue;
            }
            CreditCompletedDetailResponse response = responseMap.get(creditDetails.getCustomer().getName());
            if (response == null) {
                response = new CreditCompletedDetailResponse();
                response.setCustomerName(creditDetails.getCustomer().getName());
                response.setCreatedBy(creditDetails.getCreatedBy());
                response.setCreatedDate(creditDetails.getCreatedDate());
                response.setAmount(creditDetails.getCreditAmount());

                List<VehicleDetailResponse> vehicleDetailsList = new ArrayList<>();
                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                if (vehicleDetails != null) {
                    VehicleDetailResponse vehicleDetail = new VehicleDetailResponse();
                    vehicleDetail.setVehicleNumber(creditDetails.getVehicleNumber());
                    vehicleDetail.setFuelType(vehicleDetails.getFuelType().toString());
                    vehicleDetail.setFillType(vehicleDetails.getFillType());
                    vehicleDetail.setRequestedLitres(vehicleDetails.getRequestedLitres());
                    vehicleDetail.setApprovedLitres(vehicleDetails.getApprovedLitres());
                    vehicleDetail.setGivenLitres(vehicleDetails.getGivenLitres());
                    vehicleDetail.setAmount(vehicleDetails.getAmount());
                    if (creditDetails.getDriverPhoto() != null) {
                        try {
                            vehicleDetail.setDriverPhoto(retrieveAndEncodePhoto(creditDetails.getDriverPhoto()));
                        } catch (Exception e) {
                            log.error("Error retrieving driver photo for creditId: " + creditDetails.getId(), e);
                            vehicleDetail.setDriverPhoto(null);
                        }
                    }
                    if (creditDetails.getReceiptPhoto() != null) {
                        try {
                            vehicleDetail.setReceiptPhoto(retrieveAndEncodePhoto(creditDetails.getReceiptPhoto()));
                        } catch (Exception e) {
                            log.error("Error retrieving receipt photo for creditId: " + creditDetails.getId(), e);
                            vehicleDetail.setReceiptPhoto(null);
                        }
                    }
                    vehicleDetailsList.add(vehicleDetail);
                }
                response.setVehicleDetails(vehicleDetailsList);
                responseMap.put(creditDetails.getCustomer().getName(), response);
            } else {
                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                if (vehicleDetails != null) {
                    VehicleDetailResponse vehicleDetail = new VehicleDetailResponse();
                    vehicleDetail.setVehicleNumber(creditDetails.getVehicleNumber());
                    vehicleDetail.setFuelType(vehicleDetails.getFuelType().toString());
                    vehicleDetail.setFillType(vehicleDetails.getFillType());
                    vehicleDetail.setRequestedLitres(vehicleDetails.getRequestedLitres());
                    vehicleDetail.setApprovedLitres(vehicleDetails.getApprovedLitres());
                    vehicleDetail.setGivenLitres(vehicleDetails.getGivenLitres());
                    vehicleDetail.setAmount(vehicleDetails.getAmount());
                    if (creditDetails.getDriverPhoto() != null) {
                        try {
                            vehicleDetail.setDriverPhoto(retrieveAndEncodePhoto(creditDetails.getDriverPhoto()));
                        } catch (Exception e) {
                            log.error("Error retrieving driver photo for creditId: " + creditDetails.getId(), e);
                            vehicleDetail.setDriverPhoto(null);
                        }
                    }
                    if (creditDetails.getReceiptPhoto() != null) {
                        try {
                            vehicleDetail.setReceiptPhoto(retrieveAndEncodePhoto(creditDetails.getReceiptPhoto()));
                        } catch (Exception e) {
                            log.error("Error retrieving receipt photo for creditId: " + creditDetails.getId(), e);
                            vehicleDetail.setReceiptPhoto(null);
                        }
                    }
                    response.getVehicleDetails().add(vehicleDetail);
                }
            }
        }

        return new ArrayList<>(responseMap.values());
    }


    @Override
    public List<CreditCompleteResponseNonFuel> fetchApprovedNonFuelCreditDetails(Integer customerId) throws Exception {
        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestTypes(customerId, CreditRequestType.NON_FUEL);
        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Non-fuel credit details not found for customerId: " + customerId);
        }

        Map<String, CreditCompleteResponseNonFuel> responseMap = new HashMap<>();
        for (CreditDetails creditDetails : creditDetailsList) {
            if (!"Approved".equals(creditDetails.getStatus())) {
                continue;
            }
            String key = creditDetails.getCustomer().getName() + "_" + creditDetails.getDriverName() + "_" + creditDetails.getCreatedBy();
            CreditCompleteResponseNonFuel response = responseMap.get(key);
            if (response == null) {
                response = new CreditCompleteResponseNonFuel();
                response.setCustomerName(creditDetails.getCustomer().getName());
                response.setCreatedBy(creditDetails.getCreatedBy());
                response.setCreatedDate(creditDetails.getCreatedDate());
                response.setAmount(creditDetails.getCreditAmount());
                response.setDriverFullName(creditDetails.getDriverName());
                response.setVehicleNumber(creditDetails.getVehicleNumber());

                if (creditDetails.getDriverPhoto() != null) {
                    try {
                        response.setDriverPhoto(retrieveAndEncodePhoto(creditDetails.getDriverPhoto()));
                    } catch (Exception e) {
                        log.error("Error retrieving driver photo for creditId: " + creditDetails.getId(), e);
                        response.setDriverPhoto(null);
                    }
                }

                if (creditDetails.getReceiptPhoto() != null) {
                    try {
                        response.setReceiptPhoto(retrieveAndEncodePhoto(creditDetails.getReceiptPhoto()));
                    } catch (Exception e) {
                        log.error("Error retrieving receipt photo for creditId: " + creditDetails.getId(), e);
                        response.setReceiptPhoto(null);
                    }
                }

                List<ProductDetailResponse> productDetailsList = new ArrayList<>();
                response.setProductDetails(productDetailsList);
                responseMap.put(key, response);
            }

            ProductDetails productDetails = creditDetails.getProductDetails();
            if (productDetails != null) {
                ProductDetailResponse productDetail = new ProductDetailResponse();
                productDetail.setProductCategory(productDetails.getProductCategory());
                productDetail.setProductType(productDetails.getProductType());
                productDetail.setProductName(productDetails.getProductName());
                productDetail.setRequestedQuantity(productDetails.getUomQuantity());
                productDetail.setApprovedQuantity(productDetails.getApprovedQuantity());
                log.info("Approved Quantity: " + productDetails.getApprovedQuantity() + ", Given Quantity: " + productDetails.getGivenQuantity());
                productDetail.setGivenQuantity(productDetails.getGivenQuantity());
                responseMap.get(key).getProductDetails().add(productDetail);
            }
        }
        return new ArrayList<>(responseMap.values());
    }


    private String retrieveAndEncodePhoto(String fileName) throws Exception {
        if (fileName == null) {
            throw new IllegalArgumentException("File name is null");
        }

        Path filePath = Paths.get(uploadPath + fileName);
        byte[] fileData = Files.readAllBytes(filePath);
        return Base64.getEncoder().encodeToString(fileData);
    }

    private String saveFile(MultipartFile file) throws IOException {
        String fileName = UUID.randomUUID().toString() + "_" + file.getOriginalFilename();
        Path filePath = Paths.get(uploadPath + fileName);
        Files.write(filePath, file.getBytes());
        return fileName;
    }


    @Override
    public List<CustomerResponse> getAllCustomers() {
        return customerRepository.findAll().stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }

    @Override
    public List<CustomerResponse> searchCustomersByNameOrCompanyName(String name) {
        if (name == null || name.trim().isEmpty()) {
            throw new IllegalArgumentException("Name must not be null or empty.");
        }

        List<Customer> customers = customerRepository.findByNameContainingIgnoreCaseOrCompanyNameContainingIgnoreCase(name, name);
        if (customers.isEmpty()) {
            throw new EntityNotFoundException("No customers found with name or company name: " + name);
        }

        return customers.stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }

    private CustomerResponse convertToResponse(Customer customer) {
        if (customer == null) {
            return null;
        }

        List<CreditDetails> creditDetailsList = customer.getCreditDetails();
        String createdByEmailId = "No credits created";
        LocalDate createdDate = null;
        String createdBy = null;
        String creditRequestType = "Unknown";

        if (!creditDetailsList.isEmpty()) {
            CreditDetails creditDetails = creditDetailsList.get(0);
            createdBy = creditDetails.getCreatedBy();

            createdDate = creditDetails.getCreatedDate() != null ?
                    creditDetails.getCreatedDate().toInstant().atZone(ZoneId.systemDefault()).toLocalDate() : null;

            creditRequestType = creditDetails.getCreditRequestType() != null ?
                    creditDetails.getCreditRequestType().name() : "Unknown";

            try {
                Optional<User> userDetailsOptional = userRepository.findByFullName(createdBy);
                if (userDetailsOptional.isPresent()) {
                    User userDetails = userDetailsOptional.get();
                    createdByEmailId = userDetails.getEmailId();
                } else {
                    log.error("User not found for createdBy: {}", createdBy);
                    createdByEmailId = "User not found";
                }
            } catch (Exception e) {
                log.error("Error occurred while fetching user details for createdBy: {}", createdBy, e);
                createdByEmailId = "Error retrieving email";
            }
        }

        return new CustomerResponse(
                customer.getId(),
                customer.getName(),
                customer.getCompanyName(),
                createdDate,
                createdBy,
                createdByEmailId,
                creditRequestType
        );
    }

    @Override
    public List<Map<String, Object>> getCreditDetailsAfterApproveByUserOrCustomer(
            Integer userId, Integer customerId, String creditReqType) {
        if (userId == null && customerId == null) {
            throw new IllegalArgumentException("Either userId or customerId must be provided.");
        }

        if (userId != null) {
            userRepository.findById(userId)
                    .orElseThrow(() -> new ResourceNotFoundException("User not found."));
        }

        List<CreditDetails> creditDetailsList;
        if (customerId != null) {
            creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(
                    customerId, CreditRequestType.valueOf(creditReqType));
        } else {
            creditDetailsList = creditRepository.findByUserIdAndCreditRequestType(
                    userId, CreditRequestType.valueOf(creditReqType));
        }

        creditDetailsList = creditDetailsList.stream()
                .filter(cd -> "Approved".equalsIgnoreCase(cd.getStatus()))
                .collect(Collectors.toList());

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Approved Credit details not found for the given criteria.");
        }

        Map<String, List<CreditDetails>> groupedCreditDetailsMap = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> cd.getCreditRequestType().name()));
        return groupedCreditDetailsMap.values().stream()
                .map(this::mapToApprovedCombinedResponse)
                .findFirst()
                .orElseThrow(() -> new ResourceNotFoundException("No data found!"));
    }

    public void deleteCreditsByCustomerAndDate(Integer customerId, String createdDate) {
        try {
            // Parse the input date
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime date = LocalDateTime.parse(createdDate, formatter);

            LocalDateTime startOfMinute = date.withSecond(0).withNano(0);
            LocalDateTime endOfMinute = date.withSecond(59).withNano(999_999_999);

            List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreatedDateRange(
                    customerId, startOfMinute, endOfMinute);

            if (creditDetailsList.isEmpty()) {
                throw new ResourceNotFoundException("No credit details found for the provided customer ID and date range.");
            }
            creditRepository.deleteAll(creditDetailsList);
        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("Error deleting credit details.", e);
        }
    }


    private List<Map<String, Object>> mapToApprovedCombinedResponse(List<CreditDetails> creditDetailsList) {
        List<Map<String, Object>> responseList = new ArrayList<>();

        if (!creditDetailsList.isEmpty()) {
            CreditDetails sample = creditDetailsList.get(0);
            Map<String, Object> customerDetailsMap = new LinkedHashMap<>();
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime createdDate = sample.getCreatedDate().toInstant()
                    .atZone(ZoneId.systemDefault())
                    .toLocalDateTime();

            customerDetailsMap.put("customer_name", sample.getCustomer().getName());
            customerDetailsMap.put("created_by", sample.getCreatedBy());
            customerDetailsMap.put("approved_by", sample.getApprovedBy());
            customerDetailsMap.put("created_date", createdDate.format(formatter));

            Set<Map<String, Object>> vehicleDetailsSet = new HashSet<>();
            for (CreditDetails creditDetail : creditDetailsList) {
                if (creditDetail.getCreditRequestType() == CreditRequestType.FUEL &&
                        creditDetail.getVehicleDetails() != null) {
                    Map<String, Object> vehicleDetailMap = new LinkedHashMap<>();
                    vehicleDetailMap.put("driver_name", creditDetail.getDriverName());
                    vehicleDetailMap.put("vehicle_number", creditDetail.getVehicleNumber());
                    vehicleDetailMap.put("fuel_type", creditDetail.getVehicleDetails().getFuelType());
                    vehicleDetailMap.put("fill_type", creditDetail.getVehicleDetails().getFillType());
                    vehicleDetailMap.put("requested_litres", creditDetail.getVehicleDetails().getRequestedLitres());
                    vehicleDetailMap.put("approved_litres", creditDetail.getVehicleDetails().getApprovedLitres());

                    vehicleDetailsSet.add(vehicleDetailMap);
                }
            }
            List<Map<String, Object>> vehicleDetailsList = new ArrayList<>(vehicleDetailsSet);
            if (!vehicleDetailsList.isEmpty()) {
                customerDetailsMap.put("vehicleDetails", vehicleDetailsList);
            }

            Set<Map<String, Object>> productDetailsSet = new HashSet<>();
            for (CreditDetails creditDetail : creditDetailsList) {
                if (creditDetail.getCreditRequestType() == CreditRequestType.NON_FUEL &&
                        creditDetail.getProductDetails() != null) {
                    Map<String, Object> productDetailMap = new LinkedHashMap<>();
                    productDetailMap.put("product_category", creditDetail.getProductDetails().getProductCategory());
                    productDetailMap.put("product_type", creditDetail.getProductDetails().getProductType());
                    productDetailMap.put("product_name", creditDetail.getProductDetails().getProductName());
                    productDetailMap.put("requested_quantity", creditDetail.getProductDetails().getUomQuantity());
                    productDetailMap.put("approved_quantity", creditDetail.getProductDetails().getApprovedQuantity());

                    productDetailsSet.add(productDetailMap);
                }
            }
            List<Map<String, Object>> productDetailsList = new ArrayList<>(productDetailsSet);
            if (!productDetailsList.isEmpty()) {
                customerDetailsMap.put("productDetails", productDetailsList);
            }

            responseList.add(customerDetailsMap);
        }

        return responseList;
    }

}