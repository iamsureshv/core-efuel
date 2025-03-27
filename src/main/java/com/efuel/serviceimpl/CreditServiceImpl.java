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

import java.io.File;
import java.io.IOException;
import java.nio.file.AccessDeniedException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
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
    private final AdvanceSalaryRepository advanceSalaryRepository;
    private final AttendanceDetailsRepository attendanceDetailsRepository;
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
                if (request.getCustomerId() == null || request.getCreatedByEmailId() == null) {
                    throw new IllegalArgumentException("Customer ID and Created By Email ID must not be null.");
                }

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
        if (!approve && (remarks == null || remarks.isEmpty())) {
            throw new RuntimeException("Remarks are mandatory for rejection.");
        }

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
                creditDetails.setStatus("Approved");
                creditDetails.setRemarks(remarks);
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

                creditDetails.setApprovedBy(approver.getFullName());
            } else {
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

    public List<Map<String, Object>> getCreditDetailsByUserOrCustomer(Integer userId, Integer customerId, String creditReqType, LocalDateTime createdDateTime, Integer creditId) {
        if (customerId == null) {
            throw new IllegalArgumentException("customerId is mandatory.");
        }

        log.info("Fetching CreditDetails for customerId: {}, creditReqType: {}, createdDateTime: {}, creditId: {}", customerId, creditReqType, createdDateTime, creditId);
        List<CreditDetails> creditDetailsList;
        if (creditReqType == null || creditReqType.trim().isEmpty()) {
            creditDetailsList = creditRepository.findByCustomerId(customerId);
        } else {
            try {
                CreditRequestType reqType = CreditRequestType.valueOf(creditReqType.toUpperCase());
                creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(customerId, reqType);
            } catch (IllegalArgumentException e) {
                throw new IllegalArgumentException("Invalid creditReqType provided.");
            }
        }
        log.info("Fetched {} records from the database.", creditDetailsList.size());

        creditDetailsList = creditDetailsList.stream()
                .filter(cd -> "Pending".equalsIgnoreCase(cd.getStatus()))
                .collect(Collectors.toList());
        log.info("Records after 'Pending' status filter: {}", creditDetailsList.size());

        if (createdDateTime != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> {
                        LocalDateTime createdDate = cd.getCreatedDate().toInstant()
                                .atZone(ZoneId.systemDefault())
                                .toLocalDateTime();

                        return createdDate.getYear() == createdDateTime.getYear() &&
                                createdDate.getMonthValue() == createdDateTime.getMonthValue() &&
                                createdDate.getDayOfMonth() == createdDateTime.getDayOfMonth() &&
                                createdDate.getHour() == createdDateTime.getHour() &&
                                createdDate.getMinute() == createdDateTime.getMinute();
                    })
                    .collect(Collectors.toList());

            log.info("Records after 'createdDateTime' range filter: {}", creditDetailsList.size());
        }

        if (creditId != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getId().equals(creditId))
                    .collect(Collectors.toList());
            log.info("Records after 'creditId' filter: {}", creditDetailsList.size());
        }

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("No data found for the given criteria.");
        }

        Map<String, List<CreditDetails>> groupedCreditDetailsMap = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> cd.getCreatedBy() + "|" + cd.getCreditRequestType().name()));
        log.info("Grouped records into {} groups.", groupedCreditDetailsMap.size());

        return groupedCreditDetailsMap.values().stream()
                .map(this::mapToCombinedResponse)
                .collect(Collectors.toList());
    }


    private Map<String, Object> mapToCombinedResponse(List<CreditDetails> creditDetailsList) {
        Map<String, Object> responseMap = new LinkedHashMap<>();
        log.info("Processing group with {} records", creditDetailsList.size());

        if (!creditDetailsList.isEmpty()) {
            CreditDetails sample = creditDetailsList.get(0);

            responseMap.put("customerName", sample.getCustomer().getName());
            responseMap.put("customerId",sample.getCustomer().getId());
            responseMap.put("createdBy", sample.getCreatedBy());
            responseMap.put("createdByEmailId",sample.getUser().getEmailId());

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime createdDate = sample.getCreatedDate().toInstant()
                    .atZone(ZoneId.systemDefault())
                    .toLocalDateTime();
            responseMap.put("created_date", createdDate.format(formatter));

            creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.NON_FUEL)
                    .findFirst()
                    .ifPresent(nonFuelDetails -> {
                        responseMap.put("driverName", nonFuelDetails.getDriverName());
                        responseMap.put("vehicleNumber", nonFuelDetails.getVehicleNumber());
                    });

            List<Map<String, Object>> vehicleDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.FUEL && cd.getVehicleDetails() != null)
                    .map(cd -> {
                        Map<String, Object> vehicleDetailMap = new LinkedHashMap<>();
                        vehicleDetailMap.put("driverName", cd.getDriverName());
                        vehicleDetailMap.put("vehicleNumber", cd.getVehicleNumber());
                        vehicleDetailMap.put("fuelType", cd.getVehicleDetails().getFuelType());
                        vehicleDetailMap.put("fillType", cd.getVehicleDetails().getFillType());
                        vehicleDetailMap.put("creditId", cd.getId());
                        vehicleDetailMap.put("requestedLitres", cd.getVehicleDetails().getRequestedLitres());
                        return vehicleDetailMap;
                    })
                    .collect(Collectors.toList());

            if (!vehicleDetailsList.isEmpty()) {
                responseMap.put("vehicleDetails", vehicleDetailsList);
            }

            List<Map<String, Object>> productDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.NON_FUEL && cd.getProductDetails() != null)
                    .map(cd -> {
                        Map<String, Object> productDetailMap = new LinkedHashMap<>();
                        productDetailMap.put("productCategory", cd.getProductDetails().getProductCategory());
                        productDetailMap.put("productType", cd.getProductDetails().getProductType());
                        productDetailMap.put("productName", cd.getProductDetails().getProductName());
                        productDetailMap.put("creditId", cd.getId());
                        productDetailMap.put("requestedQuantity", cd.getProductDetails().getUomQuantity());
                        return productDetailMap;
                    })
                    .collect(Collectors.toList());

            if (!productDetailsList.isEmpty()) {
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

        // Group by month with distinct ApprovedResponse objects
        Map<String, Set<ApprovedResponse>> groupedByMonth = approvedCredits.stream()
                .map(this::mapToApprovedResponse)
                .collect(Collectors.groupingBy(
                        this::getMonthFromApprovedDate,
                        Collectors.toCollection(LinkedHashSet::new) // Use LinkedHashSet to ensure uniqueness and order
                ));

        // Convert grouped data into ApprovedMonthResponse
        return groupedByMonth.entrySet().stream()
                .map(entry -> new ApprovedMonthResponse(entry.getKey(), new ArrayList<>(entry.getValue())))
                .collect(Collectors.toList());
    }


    private ApprovedResponse mapToApprovedResponse(CreditDetails creditDetails) {
        Customer customer = creditDetails.getCustomer();

        String customerName = (customer != null) ? customer.getName() : null;
        Integer customerId=(customer!=null)?customer.getId():null;
        String approvedBy = creditDetails.getApprovedBy();
        String status=creditDetails.getStatus();
        Date createdDate = (creditDetails.getCreatedDate() != null) ? creditDetails.getCreatedDate() : new Date();
        String creditRequestType = (creditDetails.getCreditRequestType() != null) ? creditDetails.getCreditRequestType().name() : "N/A";


        return new ApprovedResponse(
                customerName,
                customerId,
                approvedBy,
                status,
                createdDate,
                creditRequestType
        );
    }

    private String getMonthFromApprovedDate(ApprovedResponse response) {
        LocalDate date = LocalDate.parse(
                response.getCreatedDate().toInstant().atZone(ZoneId.systemDefault()).toLocalDate().format(DateTimeFormatter.ofPattern("dd-MM-yyyy")),
                DateTimeFormatter.ofPattern("dd-MM-yyyy"));
        return date.format(DateTimeFormatter.ofPattern("MMMM-yyyy"));
    }

//    @Override
//    @Transactional
//    public String completeCreditRequests(Integer customerId, List<CreditCompleteInput> inputList,
//                                         List<MultipartFile> driverPhotos, List<MultipartFile> receiptPhotos,String remarks) throws Exception {
//        log.info("Received customerId: {}, inputList: {}", customerId, inputList);
//        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerId(customerId);
//        if (creditDetailsList.isEmpty()) {
//            throw new ResourceNotFoundException("Credit request not found for customerId: " + customerId);
//        }
//
//        int photoIndex = 0;
//
//        for (CreditCompleteInput creditCompleteInput : inputList) {
//            CreditDetails creditDetails = creditDetailsList.stream()
//                    .filter(cd -> cd.getId().equals(creditCompleteInput.getCreditId()))
//                    .findFirst()
//                    .orElseThrow(() -> new ResourceNotFoundException(
//                            "Approved Credit request not found for creditId: " + creditCompleteInput.getCreditId()));
//            if (!"Approved".equals(creditDetails.getStatus())) {
//                throw new ResourceNotFoundException("Approved Credit request not found for creditId: " + creditCompleteInput.getCreditId());
//            }
//
//            if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
//                log.info("Processing Fuel Credit: {}", creditDetails);
//                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
//                if (vehicleDetails != null) {
//                    vehicleDetails.setGivenLitres(creditCompleteInput.getGivenLitres());
//                    vehicleRepository.save(vehicleDetails);
//                }
//                if (driverPhotos != null && driverPhotos.size() > photoIndex) {
//                    String driverPhotoFileName = saveFile(driverPhotos.get(photoIndex));
//                    creditDetails.setDriverPhoto(driverPhotoFileName);
//                }
//                if (receiptPhotos != null && receiptPhotos.size() > photoIndex) {
//                    String receiptPhotoFileName = saveFile(receiptPhotos.get(photoIndex));
//                    creditDetails.setReceiptPhoto(receiptPhotoFileName);
//                }
//
//                photoIndex++;
//            } else {
//                log.info("Processing Non-Fuel Credit: {}", creditDetails);
//
//                ProductDetails productDetails = creditDetails.getProductDetails();
//                if (productDetails != null) {
//                    productDetails.setGivenQuantity(creditCompleteInput.getGivenQuantity());
//                    productRepository.save(productDetails);
//                }
//
//                if (creditCompleteInput.getDriverPhoto() != null) {
//                    try {
//                        String driverPhotoFileName = saveBase64File(creditCompleteInput.getDriverPhoto(), "driver_" + creditCompleteInput.getCreditId() + ".jpg");
//                        creditDetails.setDriverPhoto(driverPhotoFileName);
//                    } catch (IOException e) {
//                        log.error("Error saving driver photo for Credit ID {}: {}", creditCompleteInput.getCreditId(), e.getMessage(), e);
//                    }
//                }
//
//                if (creditCompleteInput.getReceiptPhoto() != null) {
//                    try {
//                        String receiptPhotoFileName = saveBase64File(creditCompleteInput.getReceiptPhoto(), "receipt_" + creditCompleteInput.getCreditId() + ".jpg");
//                        creditDetails.setReceiptPhoto(receiptPhotoFileName);
//                    } catch (IOException e) {
//                        log.error("Error saving receipt photo for Credit ID {}: {}", creditCompleteInput.getCreditId(), e.getMessage(), e);
//                    }
//                }
//            }
//
//            creditDetails.setGivenRemarks(remarks);
//            creditDetails.setStatus("Completed");
//            creditRepository.save(creditDetails);
//        }
//
//        return "Credit request completed successfully.";
//    }
//
//    private String saveBase64File(String base64Data, String fileName) throws IOException {
//        byte[] decodedBytes = Base64.getDecoder().decode(base64Data);
//        Path filePath = Paths.get(uploadPath + fileName);
//        Files.createDirectories(filePath.getParent());
//        Files.write(filePath, decodedBytes);
//        log.info("File saved: {}", filePath.toString());
//        return filePath.toString();
//    }


    @Override
    @Transactional
    public String completeCreditRequests(Integer customerId, List<CreditCompleteInput> inputList,
                                         List<MultipartFile> driverPhotos, List<MultipartFile> receiptPhotos, String remarks) throws Exception {
        log.info("Received customerId: {}, inputList: {}", customerId, inputList);

        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerId(customerId);
        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Credit request not found for customerId: " + customerId);
        }

        for (CreditCompleteInput creditCompleteInput : inputList) {
            log.info("Processing creditId: {}", creditCompleteInput.getCreditId());
            CreditDetails creditDetails = creditDetailsList.stream()
                    .filter(cd -> cd.getId().equals(creditCompleteInput.getCreditId()))
                    .findFirst()
                    .orElseThrow(() -> new ResourceNotFoundException(
                            "Approved Credit request not found for creditId: " + creditCompleteInput.getCreditId()));

            if (!"Approved".equalsIgnoreCase(creditDetails.getStatus())) {
                throw new IllegalArgumentException("Credit request is not in the 'Approved' status for creditId: " + creditCompleteInput.getCreditId());
            }

            if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
                log.info("Processing Fuel Credit: {}", creditDetails);

                if (creditCompleteInput.getDriverPhoto() != null) {
                    validateAndSaveBase64Photo(creditCompleteInput.getDriverPhoto(), "driver", creditDetails);
                } else {
                    log.info("Driver photo missing for Fuel Credit ID: {}", creditCompleteInput.getCreditId());
                }

                if (creditCompleteInput.getReceiptPhoto() != null) {
                    validateAndSaveBase64Photo(creditCompleteInput.getReceiptPhoto(), "receipt", creditDetails);
                } else {
                    log.info("Receipt photo missing for Fuel Credit ID: {}", creditCompleteInput.getCreditId());
                }
                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                if (vehicleDetails != null) {
                    vehicleDetails.setGivenLitres(creditCompleteInput.getGivenLitres());
                    vehicleRepository.save(vehicleDetails);
                }
            } else if (creditDetails.getCreditRequestType() == CreditRequestType.NON_FUEL) {
                log.info("Processing Non-Fuel Credit: {}", creditDetails);

                ProductDetails productDetails = creditDetails.getProductDetails();
                if (productDetails != null) {
                    productDetails.setGivenQuantity(creditCompleteInput.getGivenQuantity());
                    productRepository.save(productDetails);
                }

                if (driverPhotos != null && !driverPhotos.isEmpty()) {
                    String driverPhotoFilePath = saveFile(driverPhotos.get(0), "driver", creditDetails.getId());
                    creditDetails.setDriverPhoto(driverPhotoFilePath);
                    log.info("Driver photo saved: {}", driverPhotoFilePath);
                }

                if (receiptPhotos != null && !receiptPhotos.isEmpty()) {
                    String receiptPhotoFilePath = saveFile(receiptPhotos.get(0), "receipt", creditDetails.getId());
                    creditDetails.setReceiptPhoto(receiptPhotoFilePath);
                    log.info("Receipt photo saved: {}", receiptPhotoFilePath);
                }
            }
            creditDetails.setGivenRemarks(remarks);
            creditDetails.setStatus("Completed");
            creditRepository.save(creditDetails);
        }

        return "Credit request completed successfully.";
    }


    private String getFileExtension(String fileName) {
        if (fileName == null || !fileName.contains(".")) {
            throw new IllegalArgumentException("Invalid file name: " + fileName);
        }
        return fileName.substring(fileName.lastIndexOf(".") + 1);
    }


    private String saveFile(MultipartFile file, String fileType, Integer creditId) throws IOException {
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmm").format(new Date());
        String extension = getFileExtension(file.getOriginalFilename());
        String fileName = fileType + "_" + creditId + "_" + timestamp + "." + extension;

        String directoryPath = uploadPath + "nonfuel/";
        File directory = new File(directoryPath);
        if (!directory.exists()) {
            directory.mkdirs();
        }

        Path filePath = Paths.get(directoryPath + fileName);
        file.transferTo(filePath.toFile());
        log.info("File saved: {}", filePath.toString());
        return filePath.toString();
    }

    private void validateAndSaveBase64Photo(String base64Data, String fileType, CreditDetails creditDetails) throws IOException {
        if (base64Data == null || base64Data.trim().isEmpty()) {
            log.error("{} Base64 data is missing for creditId: {}", fileType, creditDetails.getId());
            throw new IllegalArgumentException(fileType + " Base64 data cannot be null or empty for creditId: " + creditDetails.getId());
        }
        if (!isBase64Encoded(base64Data)) {
            log.error("Invalid Base64 format for {} photo for creditId: {}", fileType, creditDetails.getId());
            throw new IllegalArgumentException("Invalid Base64 format for " + fileType + " photo for creditId: " + creditDetails.getId());
        }

        String fileName = generateFileName(fileType, creditDetails.getId());
        log.info("Generated File Name for {}: {}", fileType, fileName);

        String filePath = saveBase64File(base64Data, fileName);

        if ("driver".equals(fileType)) {
            creditDetails.setDriverPhoto(filePath);
        } else if ("receipt".equals(fileType)) {
            creditDetails.setReceiptPhoto(filePath);
        }
    }


    private String saveBase64File(String base64Data, String fileName) throws IOException {
        byte[] decodedBytes = Base64.getDecoder().decode(base64Data);
        Path filePath = Paths.get(uploadPath + fileName);
        Files.createDirectories(filePath.getParent());
        Files.write(filePath, decodedBytes);
        log.info("File saved: {}", filePath.toString());
        return filePath.toString();
    }

    private String generateFileName(String fileType, Integer creditId) {
        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
        return fileType + "_" + creditId + "_" + timestamp + ".jpg";
    }

    private boolean isBase64Encoded(String base64Data) {
        try {
            Base64.getDecoder().decode(base64Data);
            return true;
        } catch (IllegalArgumentException | NullPointerException e) {
            log.error("Invalid Base64 data: {}", e.getMessage());
            return false;
        }
    }



    @Override
    public List<CreditCompletedDetailResponse> fetchApprovedFuelCreditDetails(Integer customerId) throws Exception {
        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(customerId, CreditRequestType.FUEL);
        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Fuel credit details not found for customerId: " + customerId);
        }

        Map<String, CreditCompletedDetailResponse> responseMap = new HashMap<>();
        for (CreditDetails creditDetails : creditDetailsList) {
            if (!"Completed".equals(creditDetails.getStatus())) {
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
            if (!"Completed".equals(creditDetails.getStatus())) {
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
    public List<CustomerResponse> searchCustomersByFilters(String creditReqType, String month, String status) {
        List<CustomerResponse> allCustomers = getAllCustomers();


        if (month != null && !month.trim().isEmpty()) {
            allCustomers = allCustomers.stream()
                    .filter(c -> {
                        if (c.getCreatedDate() != null) {
                            String formattedMonth = c.getCreatedDate().getMonth().name() + "-" + c.getCreatedDate().getYear();
                            return formattedMonth.equalsIgnoreCase(month);
                        }
                        return false;
                    })
                    .collect(Collectors.toList());
        }

        return allCustomers;
    }


    @Override
    @Transactional
    public void deleteCreditsByCustomerAndIds(Integer customerId, List<CreditApproveInput> creditInputs) {
        // Input validation
        if (customerId == null || creditInputs == null || creditInputs.isEmpty()) {
            throw new IllegalArgumentException("Customer ID and credit inputs must be provided.");
        }
        List<Integer> ids = creditInputs.stream()
                .map(CreditApproveInput::getCreditId)
                .collect(Collectors.toList());
        log.info("Credit IDs to delete: {}", ids);
        List<CreditDetails> creditDetailsList = creditRepository.findAllById(ids);
        List<CreditDetails> invalidCredits = creditDetailsList.stream()
                .filter(cd -> !cd.getCustomer().getId().equals(customerId))
                .collect(Collectors.toList());

        if (!invalidCredits.isEmpty()) {
            throw new RuntimeException("Some credit IDs do not belong to the specified customer.");
        }
        if (creditDetailsList.isEmpty() || creditDetailsList.size() != ids.size()) {
            throw new ResourceNotFoundException("Some credit IDs do not exist.");
        }
        creditRepository.deleteAll(creditDetailsList);
        log.info("Successfully deleted credit details for customerId: {}", customerId);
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
    @Transactional
    public List<Map<String, Object>> getCreditDetailsAfterApproveByUserOrCustomer(
            Integer userId, Integer customerId, String creditReqType) {
        if (customerId == null || creditReqType == null || creditReqType.trim().isEmpty()) {
            throw new IllegalArgumentException("customerId and creditReqType are mandatory.");
        }

        User user = null;
        if (userId != null) {
            user = userRepository.findById(userId)
                    .orElseThrow(() -> new ResourceNotFoundException("User not found."));
        }

        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(
                customerId, CreditRequestType.valueOf(creditReqType));

        creditDetailsList = creditDetailsList.stream()
                .filter(cd -> "Approved".equalsIgnoreCase(cd.getStatus()))
                .collect(Collectors.toList());

        if (userId != null) {
            String userFullName = user.getFullName();
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreatedBy() != null && cd.getCreatedBy().equals(userFullName))
                    .collect(Collectors.toList());
        }

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Approved credit details not found for the given criteria.");
        }

        // Aggregate product details for each customer and grouping logic
        Map<String, List<CreditDetails>> groupedCreditDetailsMap = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> cd.getCustomer().getName() + "|" +
                        cd.getCreatedBy() + "|" +
                        cd.getApprovedBy() + "|" +
                        cd.getCreatedDate().toInstant()
                                .atZone(ZoneId.systemDefault())
                                .toLocalDateTime().format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"))));

        return groupedCreditDetailsMap.values().stream()
                .map(this::mapToConsolidatedResponse)
                .collect(Collectors.toList());
    }


    private Map<String, Object> mapToConsolidatedResponse(List<CreditDetails> creditDetailsList) {
        Map<String, Object> responseMap = new LinkedHashMap<>();

        if (!creditDetailsList.isEmpty()) {
            CreditDetails sample = creditDetailsList.get(0);
            responseMap.put("customerName", sample.getCustomer().getName());
            responseMap.put("customerId",sample.getCustomer().getId());
            responseMap.put("createdBy", sample.getCreatedBy());
            responseMap.put("approvedBy", sample.getApprovedBy());

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime createdDate = sample.getCreatedDate().toInstant()
                    .atZone(ZoneId.systemDefault())
                    .toLocalDateTime();
            responseMap.put("createdDate", createdDate.format(formatter));


            creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.NON_FUEL)
                    .findFirst()
                    .ifPresent(nonFuelDetails -> {
                        responseMap.put("driverName", nonFuelDetails.getDriverName());
                        responseMap.put("vehicleNumber", nonFuelDetails.getVehicleNumber());
                    });
            List<Map<String, Object>> vehicleDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.FUEL && cd.getVehicleDetails() != null)
                    .map(cd -> {
                        Map<String, Object> vehicleDetailMap = new LinkedHashMap<>();
                        vehicleDetailMap.put("driverName", cd.getDriverName());
                        vehicleDetailMap.put("vehicleNumber", cd.getVehicleNumber());
                        vehicleDetailMap.put("creditId",cd.getId());
                        vehicleDetailMap.put("fuelType", cd.getVehicleDetails().getFuelType());
                        vehicleDetailMap.put("fillType", cd.getVehicleDetails().getFillType());
                        vehicleDetailMap.put("requestedLitres", cd.getVehicleDetails().getRequestedLitres());
                        vehicleDetailMap.put("approvedLitres", cd.getVehicleDetails().getApprovedLitres());
                        return vehicleDetailMap;
                    })
                    .collect(Collectors.toList());

            if (!vehicleDetailsList.isEmpty()) {
                responseMap.put("vehicleDetails", vehicleDetailsList);
            }
            List<Map<String, Object>> productDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.NON_FUEL && cd.getProductDetails() != null)
                    .map(cd -> {
                        ProductDetails pd = cd.getProductDetails();
                        Map<String, Object> productDetailMap = new LinkedHashMap<>();
                        productDetailMap.put("productCategory", pd.getProductCategory());
                        productDetailMap.put("productType", pd.getProductType());
                        productDetailMap.put("productName", pd.getProductName());
                        productDetailMap.put("creditId", cd.getId());
                        productDetailMap.put("requestedQuantity", pd.getUomQuantity());
                        return productDetailMap;
                    })
                    .collect(Collectors.toList());

            if (!productDetailsList.isEmpty()) {
                responseMap.put("productDetails", productDetailsList);
            }


        }

        return responseMap;
    }


    @Transactional
    public void updateCreditsByCustomer(Integer customerId, List<FuelTypeCreditInput> creditUpdateInputs) {
        if (customerId == null || creditUpdateInputs == null || creditUpdateInputs.isEmpty()) {
            throw new IllegalArgumentException("Customer ID and update details must be provided.");
        }

        for (FuelTypeCreditInput creditUpdateInput : creditUpdateInputs) {
            Integer creditId = creditUpdateInput.getCreditId();
            if (creditId == null) {
                throw new IllegalArgumentException("Credit ID must be provided for each update.");
            }
            CreditDetails creditDetails = creditRepository.findByIdAndCustomerId(creditId, customerId)
                    .orElseThrow(() -> new ResourceNotFoundException("Credit not found for the provided credit ID and customer ID."));
            if (!"Pending".equalsIgnoreCase(creditDetails.getStatus())) {
                throw new RuntimeException("Only credits with Pending status can be updated.");
            }
            if (creditUpdateInput.getDriverFullName() != null) {
                creditDetails.setDriverName(creditUpdateInput.getDriverFullName());
            }if(creditUpdateInput.getVehicleNumber()!=null){
                creditDetails.setVehicleNumber(creditUpdateInput.getVehicleNumber());
            }
            if (creditUpdateInput.getCreatedBy() != null) {
                User user = userRepository.findByFullName(creditUpdateInput.getCreatedBy())
                        .orElseThrow(() -> new IllegalArgumentException("The provided creator name does not match any user."));
                creditDetails.setCreatedBy(user.getFullName());
            }


            VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
            if (vehicleDetails == null) {
                throw new RuntimeException("Vehicle details not found for credit ID: " + creditId);
            }
            if (creditUpdateInput.getFuelType() != null) {
                vehicleDetails.setFuelType(FuelType.valueOf(creditUpdateInput.getFuelType()));
            }
            if (creditUpdateInput.getFillType() != null) {
                vehicleDetails.setFillType(creditUpdateInput.getFillType());
            }
            if (creditUpdateInput.getRequestedLiters() != null) {
                vehicleDetails.setRequestedLitres(creditUpdateInput.getRequestedLiters());
            }
            if(creditUpdateInput.getAmount()!=null){
                vehicleDetails.setAmount(creditUpdateInput.getAmount());
            }
            creditRepository.save(creditDetails);
            vehicleRepository.save(vehicleDetails);
        }
    }

    @Override
    @Transactional
    public void updateCreditsByCustomerForNonFuel(Integer customerId, List<NonFuelTypeInput> creditUpdateInputs) {
        if (customerId == null || creditUpdateInputs == null || creditUpdateInputs.isEmpty()) {
            throw new IllegalArgumentException("Customer ID and update details must be provided.");
        }

        for (NonFuelTypeInput nonFuelTypeInput : creditUpdateInputs) {
            if (nonFuelTypeInput.getProducts() != null && !nonFuelTypeInput.getProducts().isEmpty()) {
                for (ProductInput productInput : nonFuelTypeInput.getProducts()) {
                    Integer creditId = productInput.getCreditId();
                    if (creditId == null) {
                        throw new IllegalArgumentException("Credit ID must be provided for each product.");
                    }
                    CreditDetails creditDetails = creditRepository.findByIdAndCustomerId(creditId, customerId)
                            .orElseThrow(() -> new ResourceNotFoundException("Credit not found for the provided credit ID and customer ID."));
                    if (!"Pending".equalsIgnoreCase(creditDetails.getStatus())) {
                        throw new RuntimeException("Only credits with Pending status can be updated.");
                    }

                    ProductDetails productDetails = creditDetails.getProductDetails();
                    if (productDetails == null) {
                        productDetails = new ProductDetails();
                    }

                    productDetails.setProductCategory(productInput.getProductCategory());
                    productDetails.setProductName(productInput.getProductName());
                    productDetails.setProductType(productInput.getProductType());
                    productDetails.setUomQuantity(productInput.getUomQuantity());
                    creditDetails.setProductDetails(productDetails);
                    creditRepository.save(creditDetails);
                }
            }
            if (nonFuelTypeInput.getDriverFullName() != null) {
                for (ProductInput productInput : nonFuelTypeInput.getProducts()) {
                    Integer creditId = productInput.getCreditId();
                    CreditDetails creditDetailsForDriver = creditRepository.findByIdAndCustomerId(creditId, customerId)
                            .orElseThrow(() -> new ResourceNotFoundException("Credit not found for provided credit ID."));
                    creditDetailsForDriver.setDriverName(nonFuelTypeInput.getDriverFullName());
                    creditRepository.save(creditDetailsForDriver);
                }
            }
            if (nonFuelTypeInput.getVehicleNumber() != null) {
                for (ProductInput productInput : nonFuelTypeInput.getProducts()) {
                    Integer creditId = productInput.getCreditId();
                    CreditDetails creditDetailsForVehicle = creditRepository.findByIdAndCustomerId(creditId, customerId)
                            .orElseThrow(() -> new ResourceNotFoundException("Credit not found for provided credit ID."));
                    creditDetailsForVehicle.setVehicleNumber(nonFuelTypeInput.getVehicleNumber());
                    creditRepository.save(creditDetailsForVehicle);
                }
            }
        }
    }

    @Override
    @Transactional
    public void CreateAdvanceSalary(AdvanceSalaryInput advanceSalaryInput) {
        User user = userRepository.findById(advanceSalaryInput.getUserId())
                .orElseThrow(() -> new IllegalArgumentException("User not found for the given ID."));

        if (user.getRole() == null ||
                (!Roles.CUSTOMER_ATTENDANT.equals(user.getRole().getRoleName()) &&
                        !Roles.MANAGER.equals(user.getRole().getRoleName()))) {
            throw new IllegalArgumentException("Only Customer Attendant or Manager can request advance salary.");
        }

        if (advanceSalaryInput.getRequestedDate() == null) {
            throw new IllegalArgumentException("Requested date cannot be null.");
        }

        boolean exists = advanceSalaryRepository.existsByUserIdAndDate(advanceSalaryInput.getUserId(), advanceSalaryInput.getRequestedDate());
        if (exists) {
            throw new IllegalStateException("Advance salary request already exists for the same date.");
        }

        try {
            CreditDetails creditDetails = creditRepository.findTopByCreatedByOrderByCreatedDateDesc(user.getFullName())
                    .orElse(null);

            AdvanceSalary advanceSalary = new AdvanceSalary();
            advanceSalary.setDate(advanceSalaryInput.getRequestedDate());
            advanceSalary.setStatus("Pending");
            advanceSalary.setPurpose(advanceSalaryInput.getPurpose());
            advanceSalary.setRequestedAmount(advanceSalaryInput.getRequestedAmount());
            advanceSalary.setUser(user);

            System.out.println("AdvanceSalary Entity: " + advanceSalary);

            advanceSalaryRepository.save(advanceSalary);
            System.out.println("AdvanceSalary saved successfully!");
        } catch (Exception e) {
            System.err.println("Error occurred while saving AdvanceSalary: " + e.getMessage());
            e.printStackTrace();
            throw new RuntimeException("An error occurred while saving the advance salary request.");
        }
    }


    @Override
    public List<Map<String, Object>> getCreditDetails(Integer customerId, String creditReqType, Integer creditId, String statusGroup, YearMonth month) {
        List<CreditDetails> creditDetailsList;
        if (customerId != null) {
            creditDetailsList = creditRepository.findByCustomerIdOrderByCreatedDateDesc(customerId);
            log.info("Fetched {} records for customer ID {}.", creditDetailsList.size(), customerId);
        } else {
            creditDetailsList = creditRepository.findAllOrderByCreatedDateDesc();
            log.info("Fetched {} records for all customers.", creditDetailsList.size());
        }
        creditDetailsList = creditDetailsList.stream()
                .filter(cd -> cd.getCreatedDate() != null && cd.getCreatedBy() != null && cd.getStatus() != null)
                .collect(Collectors.toList());
        log.info("Records after excluding null entries: {}", creditDetailsList.size());

        if (creditReqType != null && !creditReqType.trim().isEmpty()) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() != null &&
                            cd.getCreditRequestType().name().equalsIgnoreCase(creditReqType))
                    .collect(Collectors.toList());
            log.info("Records after 'creditReqType' filter: {}", creditDetailsList.size());
        }

        if (creditId != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getId().equals(creditId))
                    .collect(Collectors.toList());
            log.info("Records after 'creditId' filter: {}", creditDetailsList.size());
        }

        if (statusGroup != null && !statusGroup.trim().isEmpty()) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> {
                        switch (statusGroup.toLowerCase()) {
                            case "pending,approved":
                                return "Pending".equalsIgnoreCase(cd.getStatus()) || "Approved".equalsIgnoreCase(cd.getStatus());
                            case "pending":
                                return "Pending".equalsIgnoreCase(cd.getStatus());
                            case "approved":
                                return "Approved".equalsIgnoreCase(cd.getStatus());
                            case "rejected":
                                return "Rejected".equalsIgnoreCase(cd.getStatus());
                            case "completed":
                                return "Completed".equalsIgnoreCase(cd.getStatus());
                            default:
                                return false;
                        }
                    })
                    .collect(Collectors.toList());
            log.info("Records after 'statusGroup' filter: {}", creditDetailsList.size());
        }

        if (month != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> {
                        LocalDateTime createdDate = cd.getCreatedDate().toInstant()
                                .atZone(ZoneId.systemDefault())
                                .toLocalDateTime();
                        return createdDate.getYear() == month.getYear() &&
                                createdDate.getMonthValue() == month.getMonthValue();
                    })
                    .collect(Collectors.toList());
            log.info("Records after 'month' filter: {}", creditDetailsList.size());
        }

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("No data found for the given criteria.");
        }
        return creditDetailsList.stream()
                .collect(Collectors.groupingBy(
                        cd -> Map.of(
                                "customerId", cd.getCustomer().getId(),
                                "customerName", cd.getCustomer().getName(),
                                "createdBy", cd.getCreatedBy(),
                                "companyName", cd.getCustomer().getCompanyName(),
                                "createdDate", cd.getCreatedDate() != null
                                        ? cd.getCreatedDate().toInstant().atZone(ZoneId.systemDefault())
                                        .toLocalDateTime().format(DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm"))
                                        : null,
                                "creditReqType", cd.getCreditRequestType() != null
                                        ? formatCreditRequestType(cd.getCreditRequestType().name())
                                        : "Unknown Request Type",
                                "status", cd.getStatus()
                        ),
                        Collectors.mapping(cd -> cd.getId(), Collectors.toList())
                ))
                .entrySet().stream()
                .map(entry -> {
                    Map<String, Object> responseMap = new LinkedHashMap<>(entry.getKey());
                    responseMap.put("creditIds", entry.getValue());
                    return responseMap;
                })
                .collect(Collectors.toList());
    }


    private String formatCreditRequestType(String value) {
        if (value == null || value.isEmpty()) {
            return value;
        }
        value = value.toLowerCase();
        if (value.contains("_")) {
            String[] parts = value.split("_");
            return Character.toUpperCase(parts[0].charAt(0)) + parts[0].substring(1) + " " +
                    Character.toUpperCase(parts[1].charAt(0)) + parts[1].substring(1);
        }
        return Character.toUpperCase(value.charAt(0)) + value.substring(1);
    }

    public List<Map<String, Object>> getCreditsAndAdvanceSalary() {
        List<Map<String, Object>> responseList = new ArrayList<>();
        List<Map<String, Object>> creditDetails = creditRepository.findAllOrderByCreatedDateDesc()
                .stream()
                .filter(credit -> credit.getStatus() != null && credit.getStatus().trim().equalsIgnoreCase("Pending")) // Strictly include only Pending
                .collect(Collectors.groupingBy(
                        credit -> Map.of(
                                "customerName", credit.getCustomer().getName(),
                                "customerId", credit.getCustomer().getId(),
                                "createdBy", credit.getCreatedBy(),
                                "createdDate", formatDate(credit.getCreatedDate()),
                                "creditRequestedType", credit.getCreditRequestType() != null ? credit.getCreditRequestType().name() : "Unknown"
                        ),
                        Collectors.mapping(credit -> credit.getId(), Collectors.toList())
                ))
                .entrySet().stream()
                .map(entry -> {
                    Map<String, Object> creditMap = new LinkedHashMap<>(entry.getKey());
                    creditMap.put("creditIds", entry.getValue()); // Aggregate credit IDs
                    return creditMap;
                })
                .collect(Collectors.toList());

        List<Map<String, Object>> advanceSalaries = advanceSalaryRepository.findAll()
                .stream()
                .filter(salary -> salary.getStatus() != null && salary.getStatus().trim().equalsIgnoreCase("Pending")) // Strictly include only Pending
                .map(salary -> {
                    Map<String, Object> salaryMap = new LinkedHashMap<>();
                    salaryMap.put("requestedByUserId", salary.getUser().getId());
                    salaryMap.put("requestedByUser", salary.getUser().getFullName());
                    salaryMap.put("requestedAmount", salary.getRequestedAmount());
                    salaryMap.put("createdDate", formatDate(salary.getDate()));
                    return salaryMap;
                })
                .collect(Collectors.toList());
        responseList.addAll(creditDetails);
        responseList.addAll(advanceSalaries);

        responseList.sort((entry1, entry2) -> {
            String date1Str = (String) entry1.get("date");
            String date2Str = (String) entry2.get("date");

            if (date1Str == null) return 1;
            if (date2Str == null) return -1;

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
            LocalDate date1 = LocalDate.parse(date1Str, formatter);
            LocalDate date2 = LocalDate.parse(date2Str, formatter);

            return date2.compareTo(date1);
        });

        return responseList;
    }



    @Override
    public List<Map<String, Object>> getAdvanceSalary(Integer requestId) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(requestId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found for the requested ID: " + requestId));
        Map<String, Object> salaryDetails = new LinkedHashMap<>();
        salaryDetails.put("requestedBy", advanceSalary.getUser().getFullName());
        salaryDetails.put("requestedAmount", advanceSalary.getRequestedAmount());
        salaryDetails.put("purpose", advanceSalary.getPurpose());

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        LocalDateTime requestedDate = advanceSalary.getDate() != null
                ? advanceSalary.getDate().toInstant().atZone(ZoneId.systemDefault()).toLocalDateTime()
                : null;
        salaryDetails.put("requestedDate", requestedDate != null ? requestedDate.format(formatter) : null);
        return List.of(salaryDetails);
    }

    private String formatDate(Date date) {
        if (date == null) return null;
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        return date.toInstant().atZone(ZoneId.systemDefault()).toLocalDate().format(formatter);
    }

    @Override
    public Map<String, Object> updateAdvanceSalaryStatus(Integer requestId, Boolean isApproved, Double approvedAmount, String remarks, Integer approverUserId) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(requestId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found for the requested ID: " + requestId));

        User approver = userRepository.findById(approverUserId)
                .orElseThrow(() -> new ResourceNotFoundException("Approver not found with ID: " + approverUserId));

        if (approver.getRole() == null || approver.getRole().getId() != 3) {
            throw new IllegalArgumentException("Only admins are allowed to approve advance salary requests.");
        }

        if (Boolean.TRUE.equals(isApproved)) {
            if (approvedAmount == null || approvedAmount <= 0) {
                throw new IllegalArgumentException("Invalid approved amount. Approved amount must be greater than 0.");
            }
            advanceSalary.setStatus("Approved");
            advanceSalary.setRequestedAmount(approvedAmount);
        }
        else {
            advanceSalary.setStatus("Rejected");
            advanceSalary.setRemarks(remarks != null ? remarks : "No remarks provided");
        }

        advanceSalaryRepository.save(advanceSalary);
        Map<String, Object> response = new LinkedHashMap<>();
        response.put("requestId", advanceSalary.getId());
        response.put("status", advanceSalary.getStatus());
        response.put("approvedAmount", isApproved ? advanceSalary.getRequestedAmount() : null);
        response.put("remarks", isApproved ? null : advanceSalary.getRemarks());
        response.put("message", isApproved ? "Advance salary approved successfully!" : "Advance salary rejected successfully!");
        return response;
    }

    @Override
    public void deleteAdvanceSalary(Integer advanceSalaryId) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(advanceSalaryId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found with ID: " + advanceSalaryId));
        if (!"Pending".equalsIgnoreCase(advanceSalary.getStatus())) {
            throw new IllegalStateException("Advance salary can only be deleted if it is in 'Pending' status.");
        }
        advanceSalaryRepository.deleteById(advanceSalaryId);
    }

    @Override
    public Map<String, Object> updateAdvanceSalary(Integer advanceSalaryId, AdvanceSalaryInput input) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(advanceSalaryId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found with ID: " + advanceSalaryId));
        if (!"Pending".equalsIgnoreCase(advanceSalary.getStatus())) {
            throw new IllegalArgumentException("Advance salary can only be updated when the status is 'Pending'.");
        }
        if (input.getRequestedAmount() == null || input.getRequestedAmount() <= 0) {
            throw new IllegalArgumentException("Invalid requested amount. It must be greater than 0.");
        }
        if (input.getRequestedDate() != null) {
            advanceSalary.setDate(input.getRequestedDate());
        }
        if (input.getPurpose() != null && !input.getPurpose().trim().isEmpty()) {
            advanceSalary.setPurpose(input.getPurpose());
        }
        advanceSalary.setRequestedAmount(input.getRequestedAmount());
        advanceSalaryRepository.save(advanceSalary);
        return Collections.singletonMap("message", "Updated successfully");
    }

    public String getRejectedRemarkByCreditIds(List<Integer> creditIds, Integer customerId) {
        if (creditIds == null || creditIds.isEmpty()) {
            throw new IllegalArgumentException("No credit IDs provided.");
        }
        List<CreditDetails> creditDetailsList = creditRepository.findAllById(creditIds).stream()
                .filter(cd -> "Rejected".equalsIgnoreCase(cd.getStatus())) // Filter for rejected status
                .filter(cd -> customerId == null || cd.getCustomer().getId().equals(customerId)) // Filter by customerId if provided
                .collect(Collectors.toList());

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("No rejected credit details found for the provided criteria.");
        }
        Set<String> uniqueRemarks = creditDetailsList.stream()
                .map(CreditDetails::getRemarks)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());

        return String.join("; ", uniqueRemarks);
    }

    public String getRejectedRemarksByAdvanceSalaryId(Integer advanceSalaryId) {
        if (advanceSalaryId == null) {
            throw new IllegalArgumentException("Advance salary ID must be provided.");
        }

        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(advanceSalaryId)
                .orElseThrow(() -> new ResourceNotFoundException("Advance salary not found for ID: " + advanceSalaryId));

        if (!"Rejected".equalsIgnoreCase(advanceSalary.getStatus())) {
            throw new ResourceNotFoundException("Advance salary is not rejected for ID: " + advanceSalaryId);
        }

        String remarks = advanceSalary.getRemarks();
        if (remarks == null || remarks.trim().isEmpty()) {
            throw new ResourceNotFoundException("No rejected remarks found for advance salary ID: " + advanceSalaryId);
        }

        return remarks;
    }


    @Override
    public List<AdvanceSalaryResponse> getAdvanceSalaryList() {
        List<AdvanceSalary> salaries = advanceSalaryRepository.findAll();

        return salaries.stream()
                .map(this::mapToAdvanceSalaryResponse)
                .collect(Collectors.toList());
    }

    private AdvanceSalaryResponse mapToAdvanceSalaryResponse(AdvanceSalary advanceSalary) {
        return new AdvanceSalaryResponse(
                advanceSalary.getId(),
                advanceSalary.getUser().getFullName(),
                advanceSalary.getUser().getId(),
                advanceSalary.getRequestedAmount(),
                advanceSalary.getDate(),
                advanceSalary.getPurpose(),
                advanceSalary.getStatus(),
                advanceSalary.getRemarks()
        );
    }

}