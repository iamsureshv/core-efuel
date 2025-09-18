package com.efuel.serviceimpl;

import com.amazonaws.services.applicationdiscovery.model.ResourceNotFoundException;
import com.efuel.constants.EfuelConstants;
import com.efuel.exceptions.EfuelException;
import com.efuel.helper.NotificationRequestNew;
import com.efuel.helper.PushNotificationService;
import com.efuel.helper.RetrieveImageHelper;
import com.efuel.helper.UploadImageHelper;
import com.efuel.input.*;
import com.efuel.model.*;
import com.efuel.repository.*;
import com.efuel.response.*;
import com.efuel.service.CreditService;
import com.efuel.service.UserService;
import com.efuel.util.EfuelUtil;
import jakarta.persistence.EntityNotFoundException;
import jakarta.transaction.Transactional;
import jakarta.validation.constraints.NotNull;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.file.*;
import java.sql.Timestamp;
import java.text.DecimalFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.*;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.atomic.AtomicReference;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class CreditServiceImpl implements CreditService {

    private final UserService userService;
    private final CreditRepository creditRepository;
    private final CustomerRepository customerRepository;
    private final VehicleRepository vehicleRepository;
    private final ProductsDetailsRepository productDetailsRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final ProductsDetailsRepository productsDetailsRepository;
    private final UploadImageHelper uploadImageHelper;
    private final DropDownRepository dropDownRepository;
    private final AdvanceSalaryRepository advanceSalaryRepository;
    private final CreditAmountRepository creditAmountRepository;
    private final AttendanceDetailsRepository attendanceDetailsRepository;
    private final PaymentRepository paymentRepository;
    private final PetrolPumpRepository petrolPumpRepository;
    private final VehicleDetailsTableRepository vehicleDetailsTableRepository;
    private final NonFuelStockRepository nonFuelStockRepository;
    private final  NotificationDetailsRepository notificationDetailsRepository;
    private final UserNoticeMappingRepository userNoticeMappingRepository;
    private final FuelStockRepository fuelStockRepository;
    private final FuelStockLogRepository fuelStockLogRepository;
    private final FuelDetailsTableRepository fuelDetailsTableRepository;
    private final NonFuelProductsRepository nonFuelProductsRepository;
    private final RetrieveImageHelper retrieveImageHelper;

    @Value("${shift.upload.path}")
    private String uploadPath;


//    @Transactional(rollbackOn = Exception.class)
//    @Override
//    public String initiateCreditForFuel(List<FuelTypeCreditInput> requests) {
//        Set<String> vehicleNumbers = new HashSet<>();
//        double totalAmount = 0.0;
//        Integer customerId = null;
//
//        if (requests == null || requests.isEmpty()) {
//            throw new RuntimeException("Fuel credit request list cannot be empty.");
//        }
//
//        FuelTypeCreditInput firstRequest = requests.get(0);
//        Integer petrolPumpId = firstRequest.getPetrolPumpId();
//        Integer createdByUserId = firstRequest.getCreatedByUserId();
//
//        User createdByUser = userRepository.findById(createdByUserId)
//                .orElseThrow(() -> new RuntimeException("Creator not found with ID: " + createdByUserId));
//        int roleId = createdByUser.getRole().getId();
//
//    // ✅ Check shift only for attendants (role_id = 2)
//        if (roleId == 2) {
//            int ongoingShiftCount = userRepository.isUserInOngoingShift(createdByUserId, petrolPumpId);
//            if (ongoingShiftCount == 0) {
//                throw new RuntimeException("User " + createdByUser.getFullName() + " is not in an ongoing shift. Credit cannot be initiated.");
//            }
//        }
//
//        boolean isAdmin = createdByUser.getRole().getId() == 3;
//        String status = isAdmin ? EfuelConstants.APPROVED : EfuelConstants.PENDING;
//
//        for (FuelTypeCreditInput request : requests) {
//
//            if (EfuelConstants.VEHICLE.equalsIgnoreCase(request.getFillType())) {
//                if (request.getVehicleNumber() == null || request.getVehicleNumber().isEmpty()) {
//                    throw new RuntimeException(EfuelConstants.VEHICLE_NUMBER_REQUIRED);
//                }
//                if (request.getDriverFullName() == null || request.getDriverFullName().isEmpty()) {
//                    throw new RuntimeException(EfuelConstants.DRIVER_NAME_REQUIRED);
//                }
//                if (!vehicleNumbers.add(request.getVehicleNumber())) {
//                    throw new RuntimeException(EfuelConstants.DUPLICATE_VEHICLE_NUMBER + request.getVehicleNumber());
//                }
//            }
//
//            if (EfuelConstants.JAR.equalsIgnoreCase(request.getFillType())) {
//                if (request.getRecipientName() == null || request.getRecipientName().isEmpty()) {
//                    throw new RuntimeException(EfuelConstants.RECIPIENT_NAME_REQUIRED);
//                }
//                if (request.getVehicleNumber() != null) {
//                    throw new RuntimeException(EfuelConstants.VEHICLE_NUMBER_NOT_ALLOWED_FOR_JAR);
//                }
//            }
//
//            try {
//                FuelType.valueOf(request.getFuelType().toUpperCase());
//            } catch (IllegalArgumentException e) {
//                throw new RuntimeException(EfuelConstants.INVALID_FUEL_TYPE + request.getFuelType());
//            }
//
//            List<FuelStock> fuelStocks = fuelStockRepository.findByPetrolPumpIdAndFuelType(
//                    request.getPetrolPumpId(), request.getFuelType().toUpperCase());
//
//            if (fuelStocks.isEmpty()) {
//                throw new RuntimeException("Fuel stock not found for type: " + request.getFuelType());
//            }
//
//            FuelStock fuelStock = fuelStocks.get(0);
//            double available = fuelStock.getCurrentStock() != null ? fuelStock.getCurrentStock() : 0.0;
//
//            if (request.getRequestedLiters() > available) {
//                throw new RuntimeException("Insufficient fuel stock for " + request.getFuelType()
//                        + ". Available: " + available + "L, Requested: " + request.getRequestedLiters() + "L");
//            }
//
//            if (customerId == null) {
//                customerId = request.getCustomerId();
//            }
//
//            Customer customer = customerRepository
//                    .findByIdAndStatus(request.getCustomerId(), "ACTIVE")
//                    .orElseThrow(() -> new RuntimeException(EfuelConstants.NO_CUSTOMER_FOUND));
//
//            VehicleDetails vehicleDetails = new VehicleDetails();
//            vehicleDetails.setAmount(request.getPrice());
//            vehicleDetails.setFuelType(FuelType.valueOf(request.getFuelType().toUpperCase()));
//            vehicleDetails.setFillType(request.getFillType().toUpperCase());
//            vehicleDetails.setRequestedLitres(request.getRequestedLiters());
//            vehicleDetails.setApprovedLitres(request.getRequestedLiters());
//            vehicleDetails.setFullTank(request.getFullTank());
//            vehicleDetails.setPetrolPumpId(request.getPetrolPumpId());
//            vehicleDetails.setVehicleNumber(request.getVehicleNumber());
//            vehicleDetails.setCustomer(customer);
//
//            CreditDetails creditDetails = new CreditDetails();
//            creditDetails.setDriverName(request.getDriverFullName());
//            creditDetails.setVehicleNumber(request.getVehicleNumber());
//            creditDetails.setCreatedBy(createdByUser.getFullName());
//            creditDetails.setCustomer(customer);
//            creditDetails.setAssignedToUserId(request.getAssignedToUserId());
//            creditDetails.setUser(createdByUser);
//            creditDetails.setStatus(status);
//            creditDetails.setPetrolPumpId(request.getPetrolPumpId());
//            creditDetails.setCreditRequestType(CreditRequestType.FUEL);
//            creditDetails.setCreatedDate(new Date());
//            creditDetails.setCreditAmount(request.getPrice());
//
//            if (EfuelConstants.JAR.equalsIgnoreCase(request.getFillType())) {
//                creditDetails.setRecipientName(request.getRecipientName());
//            }
//
//            creditDetails.setVehicleDetails(vehicleDetails);
//
//            if (isAdmin) {
//                creditDetails.setApprovedBy(createdByUser.getFullName());
//                creditDetails.setApprovedDate(new Date());
//            }
//            creditDetails.setIsApprovedRequest(isAdmin);
//
//            creditRepository.save(creditDetails);
//            vehicleRepository.save(vehicleDetails);
//
//            totalAmount += request.getPrice();
//
//            log.info("Successfully created fuel credit for customer ID: {}", customer.getId());
//        }
//        CreditAmount creditAmount = new CreditAmount();
//        creditAmount.setTotalCreditGivenAmount(totalAmount);
//        creditAmount.setPetrolPumpId(petrolPumpId);
//        creditAmount.setCustomerId(customerId);
//        creditAmount.setStatus(status);
//        creditAmountRepository.save(creditAmount);
//
//        sendCreditNotification(createdByUser.getId(), petrolPumpId, CreditRequestType.FUEL);
//
//        return EfuelConstants.FUEL_TYPE_CREDIT_SUCCESSFULL;
//    }

    @Transactional
    @Override
    public String   initiateCreditForFuel(List<FuelTypeCreditInput> requests) {

        long startTime = System.currentTimeMillis();

        if (requests == null || requests.isEmpty()) {
            throw new RuntimeException("Fuel credit request list cannot be empty.");
        }
   try{
        Set<String> vehicleNumbers = new HashSet<>();
        double totalAmount = 0.0;

        FuelTypeCreditInput firstRequest = requests.get(0);
        Integer petrolPumpId = firstRequest.getPetrolPumpId();
        Integer createdByUserId = firstRequest.getCreatedByUserId();

        // ✅ Fetch user once
        User createdByUser = userRepository.findById(createdByUserId)
                .orElseThrow(() -> new RuntimeException("Creator not found with ID: " + createdByUserId));
        int roleId = createdByUser.getRole().getId();

        // ✅ Validate shift in memory
        if (roleId == 2 && userRepository.isUserInOngoingShift(createdByUserId, petrolPumpId) == 0) {
            throw new RuntimeException("User " + createdByUser.getFullName() + " is not in an ongoing shift.");
        }

        boolean isAdmin = (roleId == 3);
        String status = isAdmin ? EfuelConstants.APPROVED : EfuelConstants.PENDING;

        // ✅ Get all fuel types requested
        List<String> fuelTypes = requests.stream()
                .map(r -> r.getFuelType().toUpperCase())
                .distinct()
                .toList();

        // ✅ Fetch ACTIVE FuelStock
        Map<String, FuelStock> fuelStockMap = fuelStockRepository
                .findActiveStocks(petrolPumpId, fuelTypes)
                .stream()
                .collect(Collectors.toMap(fs -> fs.getFuelType().toUpperCase(), fs -> fs, (a, b) -> a));

//        Map<String, Double> latestCapacityMap = fuelStockLogRepository
//                .findLatestLogs(petrolPumpId, fuelTypes)
//                .stream()
//                .collect(Collectors.toMap(
//                        log -> log.getFuelStock().getFuelType().toUpperCase(),
//                        FuelStockLog::getCurrentStock,
//                        Double::sum
//                ));

           Map<String, Double> latestCapacityMap = fuelStockLogRepository
                   .findLatestLogs(petrolPumpId, fuelTypes)
                   .stream()
                   .filter(log -> log.getFuelStock() != null && log.getFuelStock().getFuelType() != null)
                   .filter(log -> log.getCurrentStock() != null)
                   .collect(Collectors.toMap(
                           log -> log.getFuelStock().getFuelType().toUpperCase(),
                           FuelStockLog::getCurrentStock,
                           Double::sum
                   ));


           // ✅ Fetch customer once
        Integer customerId = firstRequest.getCustomerId();
        Customer customer = customerRepository
                .findByIdAndStatus(customerId, "ACTIVE")
                .orElseThrow(() -> new RuntimeException(EfuelConstants.NO_CUSTOMER_FOUND));

        List<CreditDetails> creditList = new ArrayList<>();
        List<VehicleDetails> vehicleList = new ArrayList<>();

        // ✅ Build all objects in memory
        for (FuelTypeCreditInput request : requests) {
            validateRequest(request, vehicleNumbers);

            String fuelType = request.getFuelType().toUpperCase();

            // ✅ Check if active stock exists
            if (!fuelStockMap.containsKey(fuelType)) {
                throw new RuntimeException("Fuel stock not found for type: " + fuelType);
            }

            // ✅ Check latest capacity
            Double currentCapacity = latestCapacityMap.get(fuelType);
            if (currentCapacity == null) {
                throw new RuntimeException("No capacity information found for " + fuelType);
            }

            if (request.getRequestedLiters() > currentCapacity) {
                throw new RuntimeException("Insufficient stock for " + fuelType + ". Available: " + currentCapacity);
            }

            // ✅ Prepare VehicleDetails
            VehicleDetails vehicleDetails = new VehicleDetails();
            vehicleDetails.setAmount(request.getPrice());
            vehicleDetails.setFuelType(FuelType.valueOf(fuelType));
            vehicleDetails.setFillType(request.getFillType().toUpperCase());
            vehicleDetails.setRequestedLitres(request.getRequestedLiters());
            vehicleDetails.setApprovedLitres(request.getRequestedLiters());
            vehicleDetails.setFullTank(request.getFullTank());
            vehicleDetails.setPetrolPumpId(petrolPumpId);
            vehicleDetails.setVehicleNumber(request.getVehicleNumber());
            vehicleDetails.setCustomer(customer);

            // ✅ Prepare CreditDetails
            CreditDetails creditDetails = new CreditDetails();
            creditDetails.setDriverName(request.getDriverFullName());
            creditDetails.setVehicleNumber(request.getVehicleNumber());
            creditDetails.setCreatedBy(createdByUser.getFullName());
            creditDetails.setCustomer(customer);
            creditDetails.setAssignedToUserId(request.getAssignedToUserId());
            creditDetails.setUser(createdByUser);
            creditDetails.setStatus(status);
            creditDetails.setPetrolPumpId(petrolPumpId);
            creditDetails.setCreditRequestType(CreditRequestType.FUEL);
            creditDetails.setCreatedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            creditDetails.setCreditAmount(request.getPrice());
            if (EfuelConstants.JAR.equalsIgnoreCase(request.getFillType())) {
                creditDetails.setRecipientName(request.getRecipientName());
            }
            creditDetails.setVehicleDetails(vehicleDetails);
            if (isAdmin) {
                creditDetails.setApprovedBy(createdByUser.getFullName());
                creditDetails.setApprovedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
            }
            creditDetails.setIsApprovedRequest(isAdmin);

            creditList.add(creditDetails);
            vehicleList.add(vehicleDetails);

            totalAmount += request.getPrice();
        }

        // ✅ Save all
        vehicleRepository.saveAll(vehicleList);
        List<CreditDetails> saveAllCreditDetails = creditRepository.saveAll(creditList);

        List<Integer> creditId = saveAllCreditDetails.stream().map(CreditDetails::getId).collect(Collectors.toList());

        CreditAmount creditAmount = new CreditAmount();
        creditAmount.setTotalCreditGivenAmount(totalAmount);
        creditAmount.setPetrolPumpId(petrolPumpId);
        creditAmount.setCustomerId(customerId);
        creditAmount.setStatus(status);
        creditAmountRepository.save(creditAmount);

        CompletableFuture.runAsync(() -> sendCreditNotification(createdByUser.getId(), petrolPumpId, CreditRequestType.FUEL, creditId));

        log.info("Total execution time: {} ms", (System.currentTimeMillis() - startTime));
        return EfuelConstants.FUEL_TYPE_CREDIT_SUCCESSFULL;
        }

   catch (Exception e) {
       log.error("Error in initiateCreditForFuel: {}", e.getMessage(), e);
       throw e;  // 🔥 don’t return a String here
   }
    }


    private void validateRequest(FuelTypeCreditInput request, Set<String> vehicleNumbers) {
        if (EfuelConstants.VEHICLE.equalsIgnoreCase(request.getFillType())) {
            if (request.getVehicleNumber() == null || request.getVehicleNumber().isEmpty()) {
                throw new RuntimeException(EfuelConstants.VEHICLE_NUMBER_REQUIRED);
            }
            if (request.getDriverFullName() == null || request.getDriverFullName().isEmpty()) {
                throw new RuntimeException(EfuelConstants.DRIVER_NAME_REQUIRED);
            }
            if (!vehicleNumbers.add(request.getVehicleNumber())) {
                throw new RuntimeException(EfuelConstants.DUPLICATE_VEHICLE_NUMBER + request.getVehicleNumber());
            }
        }

        if (EfuelConstants.JAR.equalsIgnoreCase(request.getFillType())) {
            if (request.getRecipientName() == null || request.getRecipientName().isEmpty()) {
                throw new RuntimeException(EfuelConstants.RECIPIENT_NAME_REQUIRED);
            }
            if (request.getVehicleNumber() != null) {
                throw new RuntimeException(EfuelConstants.VEHICLE_NUMBER_NOT_ALLOWED_FOR_JAR);
            }
        }

        try {
            FuelType.valueOf(request.getFuelType().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new RuntimeException(EfuelConstants.INVALID_FUEL_TYPE + request.getFuelType());
        }
    }




//    @Transactional(rollbackOn = Exception.class)
//    public String initiateCreditForNonFuel(List<NonFuelTypeInput> requests) {
//        Set<String> vehicleNumbers = new HashSet<>();
//        Integer customerId = null;
//        Integer petrolPumpId;
//        double totalCreditAmount = 0.0;
//
//        if (requests == null || requests.isEmpty()) {
//            throw new RuntimeException("Non-fuel credit request list cannot be empty.");
//        }
//
//        NonFuelTypeInput firstRequest = requests.get(0);
//        petrolPumpId = firstRequest.getPetrolPumpId();
//        Integer createdByUserId = firstRequest.getCreatedByUserId();
//
//        User createdByUser = userRepository.findById(createdByUserId)
//                .orElseThrow(() -> new RuntimeException("Creator not found with ID: " + createdByUserId));
//
//        boolean isAdmin = createdByUser.getRole().getId() == 3;
//        String status = isAdmin ? EfuelConstants.APPROVED : EfuelConstants.PENDING;
//
//        Integer finalPetrolPumpId = petrolPumpId;
//
//        for (NonFuelTypeInput request : requests) {
//
//            if (request.getCustomerId() == null) {
//                throw new RuntimeException(EfuelConstants.CUSTOMER_ID_AND_EMAIL_ID_NOT_NULL);
//            }
//
//            if (vehicleNumbers.contains(request.getVehicleNumber())) {
//                throw new RuntimeException(EfuelConstants.DUPLICATE_VEHICLE_NUMBER + request.getVehicleNumber());
//            }
//            vehicleNumbers.add(request.getVehicleNumber());
//
//            if (customerId == null) {
//                customerId = request.getCustomerId();
//            }
//
//            Integer finalCustomerId = customerId;
//            Customer customer = customerRepository.findById(finalCustomerId)
//                    .orElseThrow(() -> new RuntimeException(EfuelConstants.CUSTOMER_NOT_FOUND_FOR_THIS_ID + finalCustomerId));
//
//            for (ProductInput product : request.getProducts()) {
//
//                NonFuelStock stock = nonFuelStockRepository.findByProductCategoryAndProductTypeAndProductNameAndPetrolPumpId(
//                                product.getProductCategory(),
//                                product.getProductType(),
//                                product.getProductName(),
//                                finalPetrolPumpId)
//                        .orElseThrow(() -> new RuntimeException("Stock not found for product: " + product.getProductName()));
//
//                log.info("Fetched Stock Details - Quantity: {}, Product: {}", stock.getQuantity(), stock.getProductName());
//
//                if (stock.getQuantity() == null || stock.getQuantity() < product.getUomQuantity()) {
//                    throw new RuntimeException("Insufficient stock for product: " + product.getProductName());
//                }
//
//                stock.setQuantity(stock.getQuantity() - product.getUomQuantity());
//                nonFuelStockRepository.save(stock);
//
//                ProductDetails productDetails = new ProductDetails();
//                productDetails.setProductCategory(product.getProductCategory());
//                productDetails.setProductName(product.getProductName());
//                productDetails.setProductType(product.getProductType());
//                productDetails.setPetrolPumpId(request.getPetrolPumpId());
//                productDetails.setPrice(product.getPrice());
//                productDetails.setUomQuantity(product.getUomQuantity());
//                productDetails.setApprovedQuantity(product.getUomQuantity());
//                productDetails.setSoldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10));
//
//                ProductDetails savedProduct = productRepository.save(productDetails);
//
//                CreditDetails creditDetails = new CreditDetails();
//                creditDetails.setDriverName(request.getDriverFullName());
//                creditDetails.setVehicleNumber(request.getVehicleNumber());
//                creditDetails.setCreatedBy(createdByUser.getFullName());
//                creditDetails.setStatus(status);
//                creditDetails.setPetrolPumpId(request.getPetrolPumpId());
//                creditDetails.setCreditAmount(product.getPrice());
//                creditDetails.setCreditRequestType(CreditRequestType.NON_FUEL);
//                creditDetails.setCustomer(customer);
//                creditDetails.setCreatedDate(new Date());
//                creditDetails.setUser(createdByUser);
//                creditDetails.setProductDetails(savedProduct);
//
//                if (isAdmin) {
//                    creditDetails.setApprovedBy(createdByUser.getFullName());
//                    creditDetails.setApprovedDate(new Date());
//                }
//
//                creditRepository.save(creditDetails);
//
//                totalCreditAmount += product.getPrice();
//                log.info("Saved credit for product: {}, amount: {}", savedProduct.getProductName(), product.getPrice());
//            }
//        }
//
//        CreditAmount creditAmount = new CreditAmount();
//        creditAmount.setStatus(status);
//        creditAmount.setCustomerId(customerId);
//        creditAmount.setPetrolPumpId(petrolPumpId);
//        creditAmount.setTotalCreditGivenAmount(totalCreditAmount);
//
//        creditAmountRepository.save(creditAmount);
//        log.info("Total non-fuel credit amount saved: {}", totalCreditAmount);
//
//        sendCreditNotification(createdByUser.getId(), petrolPumpId, CreditRequestType.NON_FUEL);
//
//        return EfuelConstants.NON_FUEL_CREDIT_SUCCESSSFULL;
//    }


    @Transactional(rollbackOn = Exception.class)
    public String initiateCreditForNonFuel(List<NonFuelTypeInput> requests) {
        if (requests == null || requests.isEmpty()) {
            throw new RuntimeException("Non-fuel credit request list cannot be empty.");
        }

        Set<String> vehicleNumbers = new HashSet<>();
        double totalCreditAmount = 0.0;

        NonFuelTypeInput firstRequest = requests.get(0);
        Integer customerId = firstRequest.getCustomerId();
        Integer petrolPumpId = firstRequest.getPetrolPumpId();
        Integer createdByUserId = firstRequest.getCreatedByUserId();

        if (customerId == null || createdByUserId == null) {
            throw new RuntimeException("Customer ID and CreatedByUserId must be provided.");
        }

        User createdByUser = userRepository.findById(createdByUserId)
                .orElseThrow(() -> new RuntimeException("Creator not found with ID: " + createdByUserId));

        int roleId = createdByUser.getRole().getId();

        // ✅ Check shift only for attendants (role_id = 2)
        if (roleId == 2) {
            int ongoingShiftCount = userRepository.isUserInOngoingShift(createdByUserId, petrolPumpId);
            if (ongoingShiftCount == 0) {
                throw new RuntimeException(" You have not started the shift. Credit cannot be initiated without shift start!.");
            }
        }
        Customer customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new RuntimeException(EfuelConstants.CUSTOMER_NOT_FOUND_FOR_THIS_ID + customerId));

        boolean isAdmin = createdByUser.getRole().getId() == 3;
        String status = isAdmin ? EfuelConstants.APPROVED : EfuelConstants.PENDING;
        List<Integer> creditId = new ArrayList<>();
        for (NonFuelTypeInput request : requests) {

            if (!customerId.equals(request.getCustomerId())) {
                throw new RuntimeException("All requests must have the same customer ID.");
            }

            for (ProductInput product : request.getProducts()) {
                NonFuelStock stock = nonFuelStockRepository.findByProductCategoryAndProductTypeAndProductNameAndPetrolPumpId(
                        product.getProductCategory(),
                        product.getProductType(),
                        product.getProductName(),
                        petrolPumpId
                ).orElseThrow(() -> new RuntimeException("Stock not found for product: " + product.getProductName()));

                if (stock.getQuantity() == null || stock.getQuantity() < product.getUomQuantity()) {
                    throw new RuntimeException("Insufficient stock for product: " + product.getProductName());
                }

                ProductDetails productDetails = new ProductDetails();
                productDetails.setProductCategory(product.getProductCategory());
                productDetails.setProductName(product.getProductName());
                productDetails.setProductType(product.getProductType());
                productDetails.setPetrolPumpId(petrolPumpId);
                productDetails.setPrice(product.getPrice());
                productDetails.setUomQuantity(product.getUomQuantity());
                productDetails.setApprovedQuantity(product.getUomQuantity());
                productDetails.setSoldDate(EfuelUtil.changeCurrentTimeToLocalDateFromGmtToISTInString().substring(0, 10));

                ProductDetails savedProduct = productRepository.save(productDetails);

                CreditDetails creditDetails = new CreditDetails();
                creditDetails.setDriverName(request.getDriverFullName());
                creditDetails.setVehicleNumber(request.getVehicleNumber());
                creditDetails.setCreatedBy(createdByUser.getFullName());
                creditDetails.setStatus(status);
                creditDetails.setPetrolPumpId(petrolPumpId);
                creditDetails.setAssignedToUserId(request.getAssignedToUserId());
                creditDetails.setCreditAmount(product.getPrice());
                creditDetails.setCreditRequestType(CreditRequestType.NON_FUEL);
                creditDetails.setCustomer(customer);
                creditDetails.setCreatedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
                creditDetails.setUser(createdByUser);
                creditDetails.setProductDetails(savedProduct);

                if (isAdmin) {
                    creditDetails.setApprovedBy(createdByUser.getFullName());
                    creditDetails.setApprovedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
                }
                creditDetails.setIsApprovedRequest(isAdmin);
                CreditDetails saveCreditDetails = creditRepository.save(creditDetails);
                totalCreditAmount += product.getPrice();
                creditId.add(saveCreditDetails.getId());
            }
        }

        CreditAmount creditAmount = new CreditAmount();
        creditAmount.setStatus(status);
        creditAmount.setCustomerId(customerId);
        creditAmount.setPetrolPumpId(petrolPumpId);
        creditAmount.setTotalCreditGivenAmount(totalCreditAmount);
        creditAmountRepository.save(creditAmount);

        sendCreditNotification(createdByUserId, petrolPumpId, CreditRequestType.NON_FUEL, creditId);

        return EfuelConstants.NON_FUEL_CREDIT_SUCCESSSFULL;
    }

//    private void sendCreditNotification(Integer senderUserId, Integer petrolPumpId, CreditRequestType creditRequestType) {
//        try {
//            User senderUser = userRepository.findById(senderUserId)
//                    .orElseThrow(() -> new RuntimeException("Sender user not found for ID: " + senderUserId));
//
//            int senderRoleId = senderUser.getRole().getId();
//            Integer targetRoleId = null;
//
//            if (senderRoleId == 1) {
//                targetRoleId = 2;
//            } else if (senderRoleId == 2) {
//                targetRoleId = 3;
//            } else {
//                log.info("Admin created the credit. No approval or notification needed.");
//                return;
//            }
//
//            LocalDateTime todaysDate=EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
//            List<User> recipients = userRepository.findByRoleIdAndPetrolPumpId(targetRoleId, petrolPumpId,todaysDate);
//            if (recipients == null || recipients.isEmpty()) {
//                log.warn("No user found with role {} at petrol pump ID: {}", targetRoleId, petrolPumpId);
//                return;
//            }
//
//            String title = "New Credit Request - " + creditRequestType.name();
//            String body = String.format("User %s has initiated a %s credit at petrol pump ID %d. Approval required.",
//                    senderUser.getFullName(), creditRequestType.name(), petrolPumpId);
//
//            NotificationDetails notificationDetails = new NotificationDetails();
//            notificationDetails.setTitle(title);
//            notificationDetails.setSubject(body);
//            notificationDetails.setNotificationType("CREDIT_REQUEST");
//            notificationDetails.setStatus("Pending");
//            notificationDetails.setPetrolPumpId(petrolPumpId);
//            notificationDetails = notificationDetailsRepository.save(notificationDetails);
//
//            log.info("Sending credit notification for approval to role ID: {}", targetRoleId);
//
//            List<UserNoticeMapping> mappings = new ArrayList<>();
//
//            for (User recipient : recipients) {
//                UserNoticeMapping mapping = new UserNoticeMapping();
//                mapping.setSenderId(senderUserId);
//                mapping.setReceiverId(recipient.getId());
//                mapping.setNotificationId(notificationDetails.getId());
//                mapping.setIsRead(false);
//                mappings.add(mapping);
//            }
//            userNoticeMappingRepository.saveAll(mappings);
//            List<String> deviceTokens = recipients.stream()
//                    .map(User::getDeviceId)
//                    .filter(Objects::nonNull)
//                    .toList();
//
//            if (deviceTokens.isEmpty()) {
//                log.warn("No device tokens found for users with role {} at petrol pump ID: {}", targetRoleId, petrolPumpId);
//                return;
//            }
//
//            NotificationRequestNew request = new NotificationRequestNew();
//            request.setTitle(title);
//            request.setBody(body);
//            request.setDeviceTokens(deviceTokens);
//
//            log.info("Sending push notification to devices: {}", deviceTokens);
//            String result = PushNotificationService.sendNotificationToMultipleDevices(request);
//            log.info("Push notification result: {}", result);
//
//        } catch (Exception e) {
//            log.error("Error sending credit notification: {}", e.getMessage(), e);
//        }
//    }


    private void sendCreditNotification(Integer senderUserId, Integer petrolPumpId, CreditRequestType creditRequestType, List creditId) {
        try {
            User senderUser = userRepository.findById(senderUserId)
                    .orElseThrow(() -> new RuntimeException("Sender user not found for ID: " + senderUserId));

            int senderRoleId = senderUser.getRole().getId();
            List<Integer> targetRoleIds = new ArrayList<>();

            if (senderRoleId == 2) {
                // Cashier/Attendant → Manager + Admin
                targetRoleIds.add(1);
                targetRoleIds.add(3);
            } else if (senderRoleId == 1) {
                // Manager → Admin only
                targetRoleIds.add(2);
                targetRoleIds.add(3);
            } else {
                targetRoleIds.add(2);
            }

            List<User> recipients;

            if (targetRoleIds.contains(2)) {
                // ✅ Get the assigned user only (not all role=2 users)
                List<CreditDetails> credit = creditRepository
                        .findByIds(creditId); // or fetch credit by id in your method

                Integer assignedUserId = credit.get(0).getAssignedToUserId();

                recipients = userRepository.findByRoleIdsAndPetrolPumpId(
                                List.of(2),
                                petrolPumpId,
                                assignedUserId)
                        .stream()
                        .filter(user -> !user.getId().equals(senderUserId)) // exclude sender
                        .toList();

            } else {
                // ✅ Manager/Admin flow → existing logic
                recipients = userRepository.findByRoleIdsAndPetrolPumpId(targetRoleIds, petrolPumpId)
                        .stream()
                        .filter(user -> !user.getId().equals(senderUserId)) // exclude sender
                        .toList();
            }


            if (recipients == null || recipients.isEmpty()) {
                log.warn("No users found with roles {} at petrol pump ID: {}", targetRoleIds, petrolPumpId);
                return;
            }


            String roleName = String.valueOf(senderUser.getRole().getRoleName()); // assuming Role entity has getName()
            String raisedByName=senderUser.getFullName();
            String body = String.format(
                    "%s (%s) has initiated a %s credit request.",
                    raisedByName, // e.g., "John Doe"
                    roleName,     // e.g., "Manager"
                    creditRequestType.name() // e.g., "Fuel" or "Cash"
            );



            String title = "New Credit Request - " + creditRequestType.name();
//            String body = String.format("User %s has initiated a %s credit. Approval required.",
//                    senderUser.getFullName(), creditRequestType.name(), petrolPumpId);

            NotificationDetails notificationDetails = new NotificationDetails();
            notificationDetails.setTitle(title);
            notificationDetails.setSubject(body);
            notificationDetails.setNotificationType("Credit Request");
            notificationDetails.setStatus("Pending");
            notificationDetails.setPetrolPumpId(petrolPumpId);
            notificationDetails = notificationDetailsRepository.save(notificationDetails);

            log.info("Sending credit notification for approval to roles: {}", targetRoleIds);

            List<UserNoticeMapping> mappings = new ArrayList<>();
            for (User recipient : recipients) {
                UserNoticeMapping mapping = new UserNoticeMapping();
                mapping.setSenderId(senderUserId);
                mapping.setReceiverId(recipient.getId());
                mapping.setNotificationId(notificationDetails.getId());
                mapping.setIsRead(false);
                mappings.add(mapping);
            }
            userNoticeMappingRepository.saveAll(mappings);

            List<String> deviceTokens = recipients.stream()
                    .map(User::getDeviceId)
                    .filter(Objects::nonNull)
                    .filter(token -> !token.isEmpty())
                    .toList();

            if (deviceTokens.isEmpty()) {
                log.warn("No device tokens found for roles {} at petrol pump ID: {}", targetRoleIds, petrolPumpId);
                return;
            }

            NotificationRequestNew request = new NotificationRequestNew();
            request.setTitle(title);
            request.setBody(body);
            request.setDeviceTokens(deviceTokens);
            request.setData(Map.of("action", "Credit Created"));

            log.info("Sending push notification to devices: {}", deviceTokens);
            String result = PushNotificationService.sendNotificationToMultipleDevices(request);
            log.info("Push notification result: {}", result);

        } catch (Exception e) {
            log.error("Error sending credit notification: {}", e.getMessage(), e);
        }
    }


    private boolean isValidRole(Integer roleId) {

        return roleId == 1 || roleId == 2 || roleId == 3;
    }

    @Transactional(rollbackOn = Exception.class)
    @Override
    public CreditApprovalResponse approveCredit(Integer customerId,
                                                List<CreditApproveInput> approvals,
                                                String remarks,
                                                boolean approve,
                                                Integer approverId) throws ParseException {

        // --- Basic validations ---
        if (customerId == null) {
            throw new RuntimeException("Customer ID is required.");
        }
        if (approverId == null) {
            throw new RuntimeException("Approver ID is required.");
        }
        if (!approve && (remarks == null || remarks.trim().isEmpty())) {
            throw new RuntimeException("Remarks are mandatory for rejection.");
        }
        if (approvals == null || approvals.isEmpty()) {
            throw new RuntimeException("At least one credit item must be provided.");
        }

        // --- Load entities ---
        Customer customer = customerRepository.findById(customerId)
                .orElseThrow(() -> new RuntimeException(EfuelConstants.CUSTOMER_NOT_FOUND));

        User approver = userRepository.findById(approverId)
                .orElseThrow(() -> new RuntimeException(EfuelConstants.APPROVER_NOT_FOUND));

        final Integer approverRoleId = approver.getRole() != null ? approver.getRole().getId() : null;
        if (approverRoleId == null) {
            throw new RuntimeException("Approver role not found.");
        }

        // --- Process each credit ---
        for (CreditApproveInput approval : approvals) {
            if (approval == null || approval.getCreditId() == null) {
                throw new RuntimeException("Each approval must include a valid creditId.");
            }

            CreditDetails creditDetails = creditRepository.findById(approval.getCreditId())
                    .orElseThrow(() -> new RuntimeException("Credit not found"));

            if (creditDetails.getCustomer() == null || !creditDetails.getCustomer().getId().equals(customer.getId())) {
                throw new RuntimeException("Customer and credit do not match.");
            }

            // Permission checks by creator
            final String createdBy = creditDetails.getCreatedBy();
            if ("customer_attendant".equalsIgnoreCase(createdBy)) {
                if (approverRoleId != 1 && approverRoleId != 3) {
                    throw new RuntimeException("Only Manager or Admin can approve/reject credits created by Customer Attendant.");
                }
            } else if ("manager".equalsIgnoreCase(createdBy)) {
                if (approverRoleId != 3) {
                    throw new RuntimeException("Only Admin can approve/reject credits created by Manager.");
                }
            } else if ("admin".equalsIgnoreCase(createdBy)) {
                throw new RuntimeException("Credits created by Admin do not need approval.");
            }

            creditDetails.setApprovedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());

            if (approve) {
                // --- APPROVAL path (full validations) ---
                creditDetails.setStatus("Approved");
                creditDetails.setRemarks(remarks);
                creditDetails.setIsApprovedRequest(true);
                creditDetails.setApprovedBy(approver.getFullName());

                if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
                    if (approval.getApproveLitres() == null) {
                        throw new RuntimeException("Approved litres cannot be null for fuel credits.");
                    }
                    VehicleDetails vehicleDetails = vehicleRepository.findById(
                            creditDetails.getVehicleDetails().getId()
                    ).orElseThrow(() -> new RuntimeException("Vehicle not found."));
                    if (approval.getApproveLitres() > vehicleDetails.getRequestedLitres()) {
                        throw new RuntimeException("Approved litres cannot exceed requested litres.");
                    }
                    vehicleDetails.setApprovedLitres(approval.getApproveLitres());
                    vehicleRepository.save(vehicleDetails);

                } else if (creditDetails.getCreditRequestType() == CreditRequestType.NON_FUEL) {
                    if (approval.getApproveQuantity() == null) {
                        throw new RuntimeException("Approved quantity cannot be null for product credits.");
                    }
                    ProductDetails productDetails = productRepository.findById(
                            creditDetails.getProductDetails().getId()
                    ).orElseThrow(() -> new RuntimeException("Product not found."));
                    if (approval.getApproveQuantity() > productDetails.getUomQuantity()) {
                        throw new RuntimeException("Approved quantity cannot exceed requested quantity.");
                    }
                    productDetails.setApprovedQuantity(approval.getApproveQuantity());
                    productRepository.save(productDetails);
                }

                // Update CreditAmount only for approval
                creditAmountRepository.findTopByCustomerIdAndStatusOrderByCreatedDateDesc(customer.getId(), EfuelConstants.PENDING)
                        .ifPresent(approvedAmount -> {
                            approvedAmount.setStatus(EfuelConstants.APPROVED);
                            approvedAmount.setUpdatedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());
                            creditAmountRepository.save(approvedAmount);

                            if (approvedAmount.getTotalCreditGivenAmount() != null) {
                                if (customer.getDueAmount() == null) {
                                    customer.setDueAmount(0.0);
                                }
                                customer.setDueAmount(customer.getDueAmount() + approvedAmount.getTotalCreditGivenAmount());
                                customerRepository.save(customer);
                            }
                        });

            } else {
                // --- REJECTION path (minimal) ---
                creditDetails.setStatus("Rejected");
                creditDetails.setRemarks(remarks);
                creditDetails.setIsApprovedRequest(false);
                creditDetails.setApprovedBy(approver.getFullName());
                // ⚠️ No credit amount changes on rejection
            }

            creditRepository.save(creditDetails);
            sendCreditApprovalNotification(approver, creditDetails.getStatus(), creditDetails.getId(), creditDetails.getPetrolPumpId());
        }

        CreditApprovalResponse response = new CreditApprovalResponse();
        response.setApprovals(approvals);
        response.setRemarks(remarks);
        return response;
    }

    public void sendCreditApprovalNotification(User approver,
                                               String creditStatus,
                                               Integer creditId,
                                               Integer petrolPumpId) {
        if (approver == null) {
            return;
        }

        // Fetch credit request (to know the attendant who created it)
        CreditDetails creditRequest = creditRepository.findById(creditId)
                .orElseThrow(() -> new RuntimeException("Credit request not found for ID: " + creditId));

        User attendant = creditRequest.getUser();
        if (attendant == null) {
            log.warn("No attendant (creator) found for credit ID: {}", creditId);
            return;
        }

        NotificationDetails notification = new NotificationDetails();
        notification.setTitle("CREDIT " + creditStatus.toUpperCase());
        notification.setSubject("Your credit request has been " + creditStatus.toLowerCase() +" by "+approver.getFullName()+ " .");
        notification.setNotificationType("CREDIT_APPROVAL");
        notification.setStatus(EfuelConstants.PENDING);
        notification.setPetrolPumpId(petrolPumpId);
        notificationDetailsRepository.save(notification);

        // Map sender (approver) -> receiver (attendant)
        UserNoticeMapping mapping = new UserNoticeMapping();
        mapping.setSenderId(approver.getId());
        mapping.setReceiverId(attendant.getId());
        mapping.setNotificationId(notification.getId());
        mapping.setIsRead(false);
        userNoticeMappingRepository.save(mapping);

        // Push notification (optional; guard device token)
        String deviceId = attendant.getDeviceId();
        if (deviceId == null || deviceId.isEmpty()) {
            log.warn("Device ID missing for attendant id={} (credit id={}), skipping push.", attendant.getId(), creditId);
            return;
        }

        NotificationRequestNew notificationRequest = new NotificationRequestNew();
        notificationRequest.setTitle(notification.getTitle());
        notificationRequest.setBody(notification.getSubject());
        notificationRequest.setData(Map.of("action","CREDIT"+creditStatus.toUpperCase() ));

        notificationRequest.setDeviceTokens(List.of(deviceId));

        try {
            PushNotificationService.sendNotificationToMultipleDevices(notificationRequest);
        } catch (Exception ex) {
            // Do not fail the transaction because of push notification issues
            log.error("Push notification failed for credit ID {}: {}", creditId, ex.getMessage(), ex);
        }
    }




    @Override
    public List<Map<String, Object>> getCreditDetailsByUserOrCustomer(
            Integer userId, Integer customerId, String creditReqType,
            LocalDateTime createdDateTime, Integer creditId,Integer petrolPumpId) {

        if (customerId == null) {
            throw new IllegalArgumentException(EfuelConstants.MANDATORY_FIELD);
        }

        log.info("Fetching CreditDetails for customerId: {}, creditReqType: {}", customerId, creditReqType);

        List<CreditDetails> creditDetailsList;

        CreditRequestType reqTypeEnum = null;
        if (creditReqType != null && !creditReqType.trim().isEmpty()) {
            try {
                reqTypeEnum = CreditRequestType.valueOf(creditReqType.trim().toUpperCase());
                creditDetailsList = creditRepository.findPendingCreditsByCustomerIdAndType(customerId, reqTypeEnum);
            } catch (IllegalArgumentException e) {
                throw new IllegalArgumentException("Invalid creditReqType provided.");
            }
        } else {
            creditDetailsList = creditRepository.findPendingCreditsByCustomerId(customerId);
        }

        log.info("Fetched {} 'Pending' records from the database.", creditDetailsList.size());

        if (createdDateTime != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> {
                        LocalDateTime dbCreated = cd.getCreatedDate()
                                .atZone(ZoneId.systemDefault())
                                .toLocalDateTime()
                                .withSecond(0)
                                .withNano(0);
                        LocalDateTime inputCreated = createdDateTime.withSecond(0).withNano(0);
                        return dbCreated.equals(inputCreated);
                    })
                    .collect(Collectors.toList());

            log.info("CreditDetails size after createdDateTime filter: {}", creditDetailsList.size());
        }

        if (creditId != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getId().equals(creditId))
                    .collect(Collectors.toList());

            log.info("CreditDetails size after creditId filter: {}", creditDetailsList.size());
        }

        if (creditDetailsList.isEmpty()) {
            log.warn("No matching records found.");
            return Collections.emptyList();
        }

        Map<String, List<CreditDetails>> groupedCreditDetailsMap = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> cd.getCreatedBy() + "|" +
                        (cd.getCreditRequestType() != null ? cd.getCreditRequestType().name() : "UNKNOWN")));

        log.info("Grouped records into {} groups.", groupedCreditDetailsMap.size());

        return groupedCreditDetailsMap.values().stream()
                .map(detailsList -> {
                    CreditRequestType type = detailsList.get(0).getCreditRequestType();
                    return mapToCombinedResponse(detailsList, type);
                })
                .collect(Collectors.toList());
    }



    private Map<String, Object> mapToCombinedResponse(List<CreditDetails> creditDetailsList, CreditRequestType requestedType) {
        Map<String, Object> responseMap = new LinkedHashMap<>();
        log.info("Processing group with {} records", creditDetailsList.size());

        if (!creditDetailsList.isEmpty()) {
            CreditDetails sample = creditDetailsList.get(0);

            responseMap.put(EfuelConstants.CUSTOMER_NAME, sample.getCustomer().getName());
            responseMap.put(EfuelConstants.CUSTOMER_ID, sample.getCustomer().getId());
            responseMap.put(EfuelConstants.CREATED_BY, sample.getCreatedBy());
            responseMap.put(EfuelConstants.PETROL_PUMP_ID, sample.getPetrolPumpId());
            responseMap.put(EfuelConstants.CREATED_BY_EMAILID, sample.getUser().getEmailId());

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime createdDate = sample.getCreatedDate()
                    .atZone(ZoneId.systemDefault())
                    .toLocalDateTime();
            responseMap.put(EfuelConstants.CREATED_DATE, createdDate.format(formatter));

            double totalAmount = 0.0;

            if (requestedType == CreditRequestType.FUEL) {
                List<Map<String, Object>> vehicleDetailsList = creditDetailsList.stream()
                        .filter(cd -> CreditRequestType.FUEL.equals(cd.getCreditRequestType()))
                        .map(cd -> {
                            Map<String, Object> vehicleDetailMap = new LinkedHashMap<>();
                            vehicleDetailMap.put(EfuelConstants.VEHICLE_ID, cd.getVehicleDetails().getId());
                            vehicleDetailMap.put(EfuelConstants.FUEL_TYPE, cd.getVehicleDetails().getFuelType());
                            vehicleDetailMap.put(EfuelConstants.FILL_TYPE, cd.getVehicleDetails().getFillType());
                            vehicleDetailMap.put(EfuelConstants.CREDIT_ID, cd.getId());
                            vehicleDetailMap.put(EfuelConstants.PETROL_PUMP_ID, cd.getVehicleDetails().getPetrolPumpId());
                            vehicleDetailMap.put(EfuelConstants.PRICE, sample.getCreditAmount());
                            vehicleDetailMap.put(EfuelConstants.REQUESTED_LITRES, cd.getVehicleDetails().getRequestedLitres());

                            String fillType = cd.getVehicleDetails().getFillType();
                            if ("JAR".equalsIgnoreCase(fillType)) {
                                vehicleDetailMap.put(EfuelConstants.RECIPIENT_NAME, cd.getRecipientName());
                            } else if ("VEHICLE".equalsIgnoreCase(fillType)) {
                                vehicleDetailMap.put(EfuelConstants.DRIVER_NAME, cd.getDriverName());
                                vehicleDetailMap.put(EfuelConstants.VEHICLE_NUMBER, cd.getVehicleNumber());
                            }
                            return vehicleDetailMap;
                        })
                        .collect(Collectors.toList());

                if (!vehicleDetailsList.isEmpty()) {
                    responseMap.put(EfuelConstants.VEHICLE_DETAILS, vehicleDetailsList);
                }

                // ✅ calculate total fuel amount outside map
                totalAmount = creditDetailsList.stream()
                        .filter(cd -> CreditRequestType.FUEL.equals(cd.getCreditRequestType()))
                        .mapToDouble(cd -> cd.getCreditAmount() != null ? cd.getCreditAmount() : 0.0)
                        .sum();

            } else if (requestedType == CreditRequestType.NON_FUEL) {
                responseMap.put(EfuelConstants.DRIVER_NAME, sample.getDriverName());
                responseMap.put(EfuelConstants.VEHICLE_NUMBER, sample.getVehicleNumber());

                List<Map<String, Object>> productList = creditDetailsList.stream()
                        .filter(cd -> CreditRequestType.NON_FUEL.equals(cd.getCreditRequestType()))
                        .map(cd -> {
                            Map<String, Object> productMap = new LinkedHashMap<>();
                            productMap.put(EfuelConstants.PRODUCTCATEGORY, cd.getProductDetails().getProductCategory());
                            productMap.put(EfuelConstants.PRODUCTNAME, cd.getProductDetails().getProductName());
                            productMap.put(EfuelConstants.PRODUCTTYPE, cd.getProductDetails().getProductType());
                            productMap.put(EfuelConstants.PRICE, sample.getCreditAmount());
                            productMap.put(EfuelConstants.PETROL_PUMP_ID, cd.getProductDetails().getPetrolPumpId());
                            productMap.put(EfuelConstants.PRODUCT_ID, cd.getProductDetails().getId());
                            productMap.put(EfuelConstants.CREDIT_ID, cd.getId());
                            productMap.put(EfuelConstants.REQUESTED_QUANTITY, cd.getProductDetails().getUomQuantity());
                            return productMap;
                        })
                        .collect(Collectors.toList());

                if (!productList.isEmpty()) {
                    responseMap.put(EfuelConstants.PRODUCT_DETAILS, productList);
                }

                // ✅ calculate total non-fuel amount outside map
                totalAmount = creditDetailsList.stream()
                        .filter(cd -> CreditRequestType.NON_FUEL.equals(cd.getCreditRequestType()))
                        .mapToDouble(cd -> cd.getCreditAmount() != null ? cd.getCreditAmount() : 0.0)
                        .sum();
            }
            responseMap.put("totalAmount", totalAmount);
        }

        return responseMap;
    }

    @Override
    @Transactional(rollbackOn = Exception.class)
    public Customer addCustomerAndVehicles(Integer userId, CustomerVehicleInput request) throws Exception {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException(EfuelConstants.USER_NOT_FOUND));

        boolean isAdmin = user.getRole().getId() == 3;
        if (!isAdmin) {
            throw new AccessDeniedException(EfuelConstants.ADMIN_CAN_ADD);
        }
        Optional<Customer> customerOptional = customerRepository.findByPhoneNumberANDPetrolPumpId(request.getPhoneNumber(), request.getPetrolPumpId());

        if (customerOptional.isPresent()) {
            Customer existingCustomer = customerOptional.get();
            if (existingCustomer.getStatus().equals(EfuelConstants.STATUS_ACTIVE)) {
                throw new IllegalArgumentException(EfuelConstants.CUSTOMER_WITH_PHONE_NUMBER + request.getPhoneNumber() + EfuelConstants.EXISTS);
            } else {
                existingCustomer.setStatus(EfuelConstants.STATUS_ACTIVE);
                existingCustomer.setName(request.getName());
                existingCustomer.setCompanyName(request.getCompanyName());
                existingCustomer.setAddress(request.getAddress());
                existingCustomer.setLimitAmount(request.getCreditLimitAmount());
                existingCustomer.setDueAmount(request.getDueAmount());
                existingCustomer.setRepaymentTerm(request.getRepaymentTerms());
                existingCustomer.setInterestRate(request.getInterestRate());
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
                existingCustomer.setStartDate(LocalDate.parse(request.getCreditStartDate(), formatter));
                existingCustomer.setEndDate(LocalDate.parse(request.getCreditEndDate(), formatter));

                MultipartFile identityProofFile = request.getIdentityProofFile();
                if (identityProofFile != null && !identityProofFile.isEmpty()) {
                    List<MultipartFile> identityProofFiles = List.of(identityProofFile);
                    String uploadedIdentityProofFileName = uploadImageHelper.uploadImages(identityProofFiles).getFileNames().get(0);
                    existingCustomer.setIdentityProofFilename(uploadedIdentityProofFileName);
                }

                MultipartFile blankChequeFile = request.getBlankChequeFile();
                if (blankChequeFile != null && !blankChequeFile.isEmpty()) {
                    List<MultipartFile> blankChequeFiles = List.of(blankChequeFile);
                    String uploadedBlankChequeFileName = uploadImageHelper.uploadImages(blankChequeFiles).getFileNames().get(0);
                    existingCustomer.setBlankChequeFilename(uploadedBlankChequeFileName);
                }
                Customer savedCustomer = customerRepository.save(existingCustomer);
                List<VehicleDetailsTable> vehicles = new ArrayList<>();
                if (request.getVehicles() != null) {
                    for (VehicleInput vehicleInput : request.getVehicles()) {
                        VehicleDetailsTable vehicle = buildVehicleObject(vehicleInput, savedCustomer);
                        vehicles.add(vehicle);
                    }
                }
                vehicleDetailsTableRepository.saveAll(vehicles);
                return savedCustomer;
            }

        }else {
            Customer customer = new Customer();
            customer.setName(request.getName());
            customer.setCompanyName(request.getCompanyName());
            customer.setPhoneNumber(request.getPhoneNumber());
            customer.setAddress(request.getAddress());
            customer.setStatus(request.getStatus());
            customer.setLimitAmount(request.getCreditLimitAmount());
            customer.setDueAmount(request.getDueAmount());
            customer.setRepaymentTerm(request.getRepaymentTerms());
            customer.setInterestRate(request.getInterestRate());
            customer.setPetrolPumpId(request.getPetrolPumpId());
            customer.setStatus(EfuelConstants.STATUS_ACTIVE);
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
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
            Customer savedCustomer = customerRepository.save(customer);
            List<VehicleDetailsTable> vehicles = new ArrayList<>();
            if (request.getVehicles() != null) {
                for (VehicleInput vehicleInput : request.getVehicles()) {
                    VehicleDetailsTable vehicle = buildVehicleObject(vehicleInput, savedCustomer);
                    vehicles.add(vehicle);
                }
            }
            vehicleDetailsTableRepository.saveAll(vehicles);
            return savedCustomer;
        }
    }

    @NotNull
    private static VehicleDetailsTable buildVehicleObject(VehicleInput vehicleInput, Customer savedCustomer) {
        VehicleDetailsTable vehicle = new VehicleDetailsTable();
        vehicle.setVehicleType(vehicleInput.getVehicleType());
        vehicle.setVehicleNumber(vehicleInput.getVehicleNumber());
        vehicle.setPetrolPumpId(vehicleInput.getPetrolPumpId());
        vehicle.setFuelType(vehicleInput.getFuelType());
        vehicle.setTankCapacity(vehicleInput.getTankCapacity());
        vehicle.setCustomerId(savedCustomer.getId());
        vehicle.setPetrolPumpId(savedCustomer.getPetrolPumpId());
        vehicle.setStatus(EfuelConstants.STATUS_ACTIVE);
        return vehicle;
    }

    public List<ApprovedMonthResponse> getApprovedRequests(Integer petrolPumpId) {
        List<ApprovedResponse> approvedCredits =
                creditRepository.findApprovedResponses(EfuelConstants.APPROVED, petrolPumpId);

        log.info("Fetched approved credits: {}", approvedCredits.size());

        DateTimeFormatter monthFormatter = DateTimeFormatter.ofPattern("MMMM-yyyy");
        ZoneId zone = ZoneId.of("Asia/Kolkata");

        Map<String, List<ApprovedResponse>> groupedByMonth = approvedCredits.stream()
                .collect(Collectors.groupingBy(response -> {
                    try {
                        if (response.getApprovedDate() != null) {
                            YearMonth ym = YearMonth.from(
                                    response.getApprovedDate().atZone(zone).toLocalDate()
                            );
                            return ym.format(monthFormatter);
                        }
                    } catch (Exception e) {
                        log.error("Error formatting date: {}", response.getApprovedDate(), e);
                    }
                    return "Unknown";
                }, LinkedHashMap::new, Collectors.toList()));

        return groupedByMonth.entrySet().stream()
                .map(entry -> new ApprovedMonthResponse(entry.getKey(), entry.getValue()))
                .collect(Collectors.toList());
    }



        @Override
        @Transactional
        public String completeCreditRequests(Integer customerId, List<CreditCompleteInput> inputList,
                                             List<MultipartFile> driverPhotos, List<MultipartFile> receiptPhotos, String remarks) throws Exception {
            log.info("Received customerId: {}, inputList: {}", customerId, inputList);

            List<CreditDetails> creditDetailsList = creditRepository.findByCustomerId(customerId);
            if (creditDetailsList.isEmpty()) {
                throw new ResourceNotFoundException(EfuelConstants.CREDIT_REQUEST_NOT_FOUND + customerId);
            }

            List<String> savedDriverPhotos = new ArrayList<>();
            if (driverPhotos != null && !driverPhotos.isEmpty()) {
                for (MultipartFile file : driverPhotos) {
                    savedDriverPhotos.add(saveMultipartFile(file, EfuelConstants.DRIVER, customerId));
                }
                log.info("Stored {} driver photos: {}", savedDriverPhotos.size(), savedDriverPhotos);
            }

            List<String> savedReceiptPhotos = new ArrayList<>();
            if (receiptPhotos != null && !receiptPhotos.isEmpty()) {
                for (MultipartFile file : receiptPhotos) {
                    savedReceiptPhotos.add(saveMultipartFile(file, EfuelConstants.RECEIPT, customerId));
                }
                log.info("Stored {} receipt photos: {}", savedReceiptPhotos.size(), savedReceiptPhotos);
            }

            int driverIndex = 0;
            int receiptIndex = 0;


            List<Integer> pendingCreditIds = new ArrayList<>();
    //        List<Integer> completedCreditIds = new ArrayList<>();
            List<Integer> completedFuelCreditIds = new ArrayList<>();
            List<Integer> completedNonFuelCreditIds = new ArrayList<>();

            List<Integer> unchangedCreditIds = new ArrayList<>();

            for (CreditCompleteInput creditCompleteInput : inputList) {
                log.info("Processing creditId: {}", creditCompleteInput.getCreditId());

                CreditDetails creditDetails = creditDetailsList.stream()
                        .filter(cd -> cd.getId().equals(creditCompleteInput.getCreditId()))
                        .findFirst()
                        .orElseThrow(() -> new ResourceNotFoundException(
                                "Approved Credit request not found for creditId: " + creditCompleteInput.getCreditId()));

                if (!EfuelConstants.APPROVED.equalsIgnoreCase(creditDetails.getStatus()) &&
                        !EfuelConstants.COMPLETED.equalsIgnoreCase(creditDetails.getStatus())) {
                    throw new IllegalArgumentException("Credit request is not in the 'Approved' or 'Completed' status for creditId: " + creditCompleteInput.getCreditId());
                }

                boolean isEdited = false;
                boolean isCompleted = false;

                if (creditCompleteInput.getDriverPhoto() != null) {
                    creditDetails.setDriverPhoto(uploadImageHelper.uploadImages(List.of(creditCompleteInput.getDriverPhoto())).getFileNames().get(0));
                    isCompleted = true;
                } else if (!savedDriverPhotos.isEmpty() && driverIndex < savedDriverPhotos.size()) {
                    creditDetails.setDriverPhoto(savedDriverPhotos.get(driverIndex++));
                    isCompleted = true;
                }
                if (creditCompleteInput.getReceiptPhoto() != null) {
                    creditDetails.setReceiptPhoto(uploadImageHelper.uploadImages(List.of(creditCompleteInput.getReceiptPhoto())).getFileNames().get(0));
                    isCompleted = true;
                } else if (!savedReceiptPhotos.isEmpty() && receiptIndex < savedReceiptPhotos.size()) {
                    creditDetails.setReceiptPhoto(savedReceiptPhotos.get(receiptIndex++));
                    isCompleted = true;
                }

                if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
                    if (creditCompleteInput.getRequestedLitres() != null) {
                        VehicleDetails vehicleDetails = vehicleRepository.findById(creditDetails.getVehicleDetails().getId())
                                .orElseThrow(() -> new ResourceNotFoundException(
                                        "Vehicle not found for ID: " + creditDetails.getVehicleDetails().getId()));

                        String fuelType = vehicleDetails.getFuelType().toString();

                        List<FuelStock> fuelStocks = fuelStockRepository.findByPetrolPumpIdAndFuelType(
                                creditDetails.getPetrolPumpId(), fuelType);

                        if (fuelStocks.isEmpty()) {
                            throw new ResourceNotFoundException("Fuel stock not found for petrolPumpId: "
                                    + creditDetails.getPetrolPumpId() + " and fuelType: " + fuelType);
                        }
                        double totalAvailableStock = 0.0;
                        for (FuelStock fuelStock : fuelStocks) {
                            FuelStockLog fuelStockLog = fuelStockLogRepository.findByFuelStockId(fuelStock.getId())
                                    .orElseThrow(() -> new ResourceNotFoundException(
                                            "Fuel stock log not found for fuelStockId: " + fuelStock.getId()));

                            totalAvailableStock += fuelStockLog.getCurrentStock();
                        }

                        if (totalAvailableStock < creditCompleteInput.getRequestedLitres()) {
                            throw new IllegalArgumentException("Insufficient stock for fuelType: " + fuelType +
                                    ". Current stock: " + totalAvailableStock +
                                    ", Requested: " + creditCompleteInput.getRequestedLitres());
                        }

                        // ✅ Only update if stock is sufficient
                        creditDetails.getVehicleDetails().setRequestedLitres(creditCompleteInput.getRequestedLitres());
                        isEdited = true;
                    }

                    if (creditCompleteInput.getVehicleId() == null) {
                        throw new IllegalArgumentException("VehicleId is required for Fuel credit request during editing...");
                    }
                    if (creditCompleteInput.getGivenLitres() != null) {
                        creditDetails.getVehicleDetails().setGivenLitres(creditCompleteInput.getGivenLitres());
                        isCompleted = true;
                    }
                } else {
                    if (creditCompleteInput.getRequestedQuantity() != null) {
                        creditDetails.getProductDetails().setUomQuantity(creditCompleteInput.getRequestedQuantity());
                        isEdited = true;
                    }
                    if (creditCompleteInput.getProductId() == null) {
                        throw new IllegalArgumentException("ProductId is required...");
                    }
                    if (creditCompleteInput.getGivenQuantity() != null) {
                        creditDetails.getProductDetails().setGivenQuantity(creditCompleteInput.getGivenQuantity());
                        isCompleted = true;
                    }
                }
                creditDetails.setGivenRemarks(remarks);
                creditDetails.setCompletedDate(EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST());

                if (isEdited) {
                    creditDetails.setStatus(EfuelConstants.PENDING);
                    creditDetails.setCreditAmount(creditCompleteInput.getTotalAmount());
                    pendingCreditIds.add(creditCompleteInput.getCreditId());
                } else if (isCompleted) {
                    creditDetails.setIsApprovedRequest(false);
                    creditDetails.setStatus(EfuelConstants.COMPLETED);

                    if (creditDetails.getCreditRequestType() == CreditRequestType.FUEL) {
                        completedFuelCreditIds.add(creditCompleteInput.getCreditId());
                    } else {
                        completedNonFuelCreditIds.add(creditCompleteInput.getCreditId());
                    }

                    if (creditCompleteInput.getTotalAmount() != null) {
                        Customer customer = customerRepository.findById(customerId)
                                .orElseThrow(() -> new ResourceNotFoundException("Customer not found for ID: " + customerId));

                        double currentDue = customer.getDueAmount() != null ? customer.getDueAmount() : 0.0;
                        customer.setDueAmount(currentDue + creditCompleteInput.getTotalAmount());

                        customerRepository.save(customer);
                    }
                }

                else {
                    unchangedCreditIds.add(creditCompleteInput.getCreditId());
                }

                CreditDetails saveCreditDetails = creditRepository.save(creditDetails);

                /** I commented this code for confirmation from the client and leads
                 *
                 * **/

                CreditDetails credit = creditRepository.findById(saveCreditDetails.getId()).orElseThrow(() -> new ResourceNotFoundException("Credit not found after save for ID: " + saveCreditDetails.getId()));
                String creditType = credit.getCreditRequestType().toString();

                if (creditType.equalsIgnoreCase("NON_FUEL")){
                    ProductDetails productDetails = productRepository.findById(credit.getProductDetails().getId()).orElseThrow(()-> new ResourceNotFoundException("Product not found for ID: " + credit.getProductDetails().getId()));
                    Optional<NonFuelStock> nonFuelStocks = nonFuelStockRepository.findByProductCategoryAndProductTypeAndProductNameAndPetrolPumpId(
                            productDetails.getProductCategory(),
                            productDetails.getProductType(),
                            productDetails.getProductName(),
                            credit.getPetrolPumpId()
                    );
                    if (nonFuelStocks.isEmpty()) {
                        throw new ResourceNotFoundException("Non-Fuel stock not found for product: " + productDetails.getProductName() + " at petrolPumpId: " + credit.getPetrolPumpId());
                    }
                    NonFuelStock nonFuelStock = nonFuelStocks.get();
                    if (creditCompleteInput.getGivenQuantity() != null) {
                        if (nonFuelStock.getQuantity() < creditCompleteInput.getGivenQuantity()) {
                            throw new IllegalArgumentException("Insufficient stock for product: " + productDetails.getProductName() + ". Current stock: " + nonFuelStock.getQuantity() + ", Requested: " + creditCompleteInput.getGivenQuantity());}
                        nonFuelStock.setQuantity(nonFuelStock.getQuantity() - creditCompleteInput.getGivenQuantity());
                        nonFuelStockRepository.save(nonFuelStock);
                    }
                }

                if (isEdited){
                    //send push notification for edited credit requests
                    sendCreditNotification(saveCreditDetails.getUser().getId(), saveCreditDetails.getPetrolPumpId(), saveCreditDetails.getCreditRequestType(), List.of(saveCreditDetails.getId()));

                }
            }
            StringBuilder statusMessage = new StringBuilder();

            if (!pendingCreditIds.isEmpty()) {
                statusMessage.append("Credit requests updated successfully ");
            }
            if (!completedFuelCreditIds.isEmpty()) {
                statusMessage.append("The fuel has been successfully dispensed on credit ");
            }
            if (!completedNonFuelCreditIds.isEmpty()) {
                statusMessage.append("Non-fuel has been successfully delivered to the customer ");
            }

            if (!unchangedCreditIds.isEmpty()) {
                statusMessage.append("No changes detected for creditIds ");
            }


            return statusMessage.toString();
        }


//        private String saveBase64File(String base64Data, String fileType, Integer creditId) throws IOException {
//            if (base64Data == null || base64Data.trim().isEmpty()) {
//                throw new IllegalArgumentException(fileType + " Base64 data cannot be null or empty for creditId: " + creditId);
//            }
//
//            byte[] decodedBytes;
//            try {
//                decodedBytes = Base64.getDecoder().decode(base64Data);
//            } catch (IllegalArgumentException e) {
//                log.error("Invalid Base64 format for {} photo for creditId: {}", fileType, creditId, e);
//                throw new IllegalArgumentException("Invalid Base64 format for " + fileType + " photo for creditId: " + creditId, e);
//            }
//            String timestamp = new SimpleDateFormat("yyyyMMdd_HHmm").format(new Date());
//            String fileName = fileType + "_" + creditId + "_" + timestamp;
//            Path directoryPath = Paths.get(uploadPath).toAbsolutePath().normalize();
//            Path filePath = directoryPath.resolve(fileName).normalize();
//
//            Files.createDirectories(directoryPath);
//            Files.write(filePath, decodedBytes);
//
//            log.info("{} photo saved at: {}", fileType, filePath.toString());
//
//            return fileName;
//        }

        private String saveMultipartFile(MultipartFile file, String fileType, Integer customerId) throws IOException {
            String fileName = fileType + "_" + customerId + "_" + System.currentTimeMillis() ;
            Path directoryPath = Paths.get(uploadPath).toAbsolutePath().normalize();
            Path filePath = directoryPath.resolve(fileName).normalize();

            Files.createDirectories(directoryPath);
            Files.copy(file.getInputStream(), filePath, StandardCopyOption.REPLACE_EXISTING);

            log.info("File saved at: {}", filePath.toString());

            return fileName;
        }


//    private void validateAndSaveBase64Photo(String base64Data, String fileType, CreditDetails creditDetails) throws IOException {
//        if (base64Data == null || base64Data.trim().isEmpty()) {
//            log.error("{} Base64 data is missing for creditId: {}", fileType, creditDetails.getId());
//            throw new IllegalArgumentException(fileType + " Base64 data cannot be null or empty for creditId: " + creditDetails.getId());
//        }
//        if (!isBase64Encoded(base64Data)) {
//            log.error("Invalid Base64 format for {} photo for creditId: {}", fileType, creditDetails.getId());
//            throw new IllegalArgumentException("Invalid Base64 format for " + fileType + " photo for creditId: " + creditDetails.getId());
//        }
//        String fileName = generateFileName(fileType, creditDetails.getId());
//        log.info("Generated File Name for {}: {}", fileType, fileName);
//
//        String filePath = saveBase64File(base64Data, fileName);
//
//        if (EfuelConstants.DRIVER.equals(fileType)) {
//            creditDetails.setDriverPhoto(filePath);
//        } else if (EfuelConstants.RECEIPT.equals(fileType)) {
//            creditDetails.setReceiptPhoto(filePath);
//        }
//    }


//    private String saveBase64File(String base64Data, String fileName) throws IOException {
//        byte[] decodedBytes = Base64.getDecoder().decode(base64Data);
//        Path directoryPath = Paths.get(uploadPath).toAbsolutePath().normalize();
//        Path filePath = directoryPath.resolve(fileName).normalize();
//
//        Files.createDirectories(directoryPath);
//        Files.write(filePath, decodedBytes);
//
//        log.info("File saved at: {}", filePath.toString());
//
//        return fileName;
//    }
//
//
//    private String generateFileName(String fileType, Integer creditId) {
//        String timestamp = new SimpleDateFormat("yyyyMMdd_HHmmss").format(new Date());
//        return fileType + "_" + creditId + "_" + timestamp + ".jpg";
//    }
//
//    private boolean isBase64Encoded(String base64Data) {
//        try {
//            Base64.getDecoder().decode(base64Data);
//            return true;
//        } catch (IllegalArgumentException | NullPointerException e) {
//            log.error("Invalid Base64 data: {}", e.getMessage());
//            return false;
//        }
//    }


    @Override
    public List<CreditCompletedDetailResponse> fetchApprovedFuelCreditDetails(Integer customerId, List<Integer> creditIds) throws Exception {
        // Fetch all credit details in one query
        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(customerId, CreditRequestType.FUEL);

        if (creditDetailsList.isEmpty()) {
           return Collections.emptyList();
        }

        // Cache user names for assigned user IDs to avoid multiple DB calls
        Map<Integer, String> assignedUserCache = new HashMap<>();

        // Response map grouped by customer name
        Map<String, CreditCompletedDetailResponse> responseMap = new HashMap<>();

        for (CreditDetails creditDetails : creditDetailsList) {
            // Skip if not completed or not in creditIds
            if (!"Completed".equals(creditDetails.getStatus()) || (creditIds != null && !creditIds.contains(creditDetails.getId()))) {
                continue;
            }

            String customerName = creditDetails.getCustomer().getName();
            CreditCompletedDetailResponse response = responseMap.get(customerName);

            if (response == null) {
                response = new CreditCompletedDetailResponse();
                response.setCustomerName(customerName);
                response.setCreatedBy(creditDetails.getCreatedBy());
                response.setCreatedDate(creditDetails.getCreatedDate());
                response.setCompletedDate(creditDetails.getCompletedDate());
                response.setPetrolPumpId(creditDetails.getPetrolPumpId());
                response.setApprovedDate(creditDetails.getApprovedDate());
                response.setAssignedToUserId(creditDetails.getAssignedToUserId());

                // ✅ Optimize user lookup with cache
                if (creditDetails.getAssignedToUserId() != null) {
                    Integer assignedId = creditDetails.getAssignedToUserId();
                    String assignedUserName = assignedUserCache.computeIfAbsent(
                            assignedId,
                            id -> userRepository.findById(id).map(User::getFullName).orElse("Unknown")
                    );
                    response.setAssignedToUserName(assignedUserName);
                }

                // ✅ Decrypt images only when needed
                response.setDriverPhoto(
                        creditDetails.getDriverPhoto()
                );
                response.setReceiptPhoto(
                        creditDetails.getReceiptPhoto()
                );

                // Add vehicle details
                List<VehicleDetailResponse> vehicleDetailsList = new ArrayList<>();
                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                if (vehicleDetails != null) {
                    VehicleDetailResponse vehicleDetail = createVehicleDetailResponse(creditDetails, vehicleDetails);
                    vehicleDetailsList.add(vehicleDetail);
                }
                response.setVehicleDetails(vehicleDetailsList);

                responseMap.put(customerName, response);
            } else {
                // Add extra vehicle details if multiple exist
                VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
                if (vehicleDetails != null) {
                    VehicleDetailResponse vehicleDetail = createVehicleDetailResponse(creditDetails, vehicleDetails);
                    response.getVehicleDetails().add(vehicleDetail);
                }
            }
        }

        return new ArrayList<>(responseMap.values());
    }


    @Override
    public List<CreditCompleteResponseNonFuel> fetchApprovedNonFuelCreditDetails(Integer customerId, List<Integer> creditIds) throws Exception {
        log.info("Fetching credit details for customerId: {} with CreditRequestType: {}", customerId, CreditRequestType.NON_FUEL);

        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestTypes(customerId, CreditRequestType.NON_FUEL);
        log.info("Fetched {} credit details from DB", creditDetailsList.size());

        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("Non-fuel credit details not found for customerId: " + customerId);
        }
        if (creditIds != null && !creditIds.isEmpty()) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(credit -> creditIds.contains(credit.getId()))
                    .toList();

            if (creditDetailsList.isEmpty()) {
                throw new ResourceNotFoundException("No matching credit details found for the provided creditIds.");
            }
        }

        Map<String, CreditCompleteResponseNonFuel> responseMap = new HashMap<>();

        for (CreditDetails creditDetails : creditDetailsList) {
            if (!EfuelConstants.COMPLETED.equalsIgnoreCase(creditDetails.getStatus())) {
                continue;
            }

            String key = creditDetails.getCustomer().getName() + "_" + creditDetails.getDriverName() + "_" + creditDetails.getCreatedBy();
            CreditCompleteResponseNonFuel response = responseMap.get(key);

            if (response == null) {
                response = new CreditCompleteResponseNonFuel();
                response.setAmount(creditDetails.getProductDetails().getPrice());
                response.setCustomerName(creditDetails.getCustomer().getName());
                response.setCreatedBy(creditDetails.getCreatedBy());
                response.setPetrolPumpId(creditDetails.getPetrolPumpId());
                response.setCreatedDate(creditDetails.getCreatedDate());
                response.setAssignedToUserId(creditDetails.getAssignedToUserId());
                response.setApprovedDate(creditDetails.getApprovedDate());
                response.setCompletedDate(creditDetails.getCompletedDate());
                response.setAmount(creditDetails.getCreditAmount());
                response.setDriverFullName(creditDetails.getDriverName());
                response.setVehicleNumber(creditDetails.getVehicleNumber());
                response.setProductDetails(new ArrayList<>());
                responseMap.put(key, response);
            }

            if (creditDetails.getDriverPhoto() != null) {
                try {
//                    String driverPhotoEncoded = retrieveAndEncodePhoto(creditDetails.getDriverPhoto());
                    response.setDriverPhoto(creditDetails.getDriverPhoto());
                } catch (Exception e) {
                    log.error("Error retrieving driver photo for creditId: " + creditDetails.getId(), e);
                    response.setDriverPhoto(null);
                }
            }

            if (creditDetails.getReceiptPhoto() != null) {
                try {
//                    String receiptPhotoEncoded = retrieveAndEncodePhoto(creditDetails.getReceiptPhoto());
                    response.setReceiptPhoto(creditDetails.getReceiptPhoto());
                } catch (Exception e) {
                    log.error("Error retrieving receipt photo for creditId: " + creditDetails.getId(), e);
                    response.setReceiptPhoto(null);
                }
            }

            ProductDetails productDetails = creditDetails.getProductDetails();
            if (productDetails != null) {
                ProductDetailResponse productDetail = new ProductDetailResponse();
                productDetail.setProductCategory(productDetails.getProductCategory());
                productDetail.setProductType(productDetails.getProductType());
                productDetail.setProductName(productDetails.getProductName());
                productDetail.setPrice(productDetails.getPrice());
                productDetail.setRequestedQuantity(productDetails.getUomQuantity());
                productDetail.setApprovedQuantity(productDetails.getApprovedQuantity());
                productDetail.setGivenQuantity(productDetails.getGivenQuantity());
                response.getProductDetails().add(productDetail);
            }
        }

        return new ArrayList<>(responseMap.values());
    }

    private String retrieveAndEncodePhoto(String fileName) throws Exception {
        if (fileName == null || fileName.trim().isEmpty()) {
            throw new IllegalArgumentException(EfuelConstants.FILE_NAME_IS_NULL);
        }
        log.info("Database File Name: '{}'", fileName);
        String cleanedUploadPath = uploadPath.trim().replaceAll("[/\\\\]+$", "");
        fileName = Paths.get(fileName).getFileName().toString().trim();
        log.info("Cleaned File Name: '{}'", fileName);
        Path filePath = Paths.get(cleanedUploadPath, fileName);

        log.info("Final File Path: {}", filePath.toString());

        if (!Files.exists(filePath)) {
            log.error("File does not exist: {}", filePath.toString());
            return null;
        }

        byte[] fileData = Files.readAllBytes(filePath);
        return Base64.getEncoder().encodeToString(fileData);
    }


    private VehicleDetailResponse createVehicleDetailResponse(CreditDetails creditDetails, VehicleDetails vehicleDetails) {
        VehicleDetailResponse vehicleDetail = new VehicleDetailResponse();
        vehicleDetail.setVehicleNumber(creditDetails.getVehicleNumber());
        vehicleDetail.setFuelType(vehicleDetails.getFuelType().toString());
        if (EfuelConstants.VEHICLE.equalsIgnoreCase(vehicleDetails.getFillType())) {
            vehicleDetail.setVehicleNumber(vehicleDetails.getVehicleNumber());
            vehicleDetail.setDriverName(creditDetails.getDriverName());
        } else if (EfuelConstants.JAR.equalsIgnoreCase(vehicleDetails.getFillType())) {
            vehicleDetail.setRecipientName(creditDetails.getRecipientName());

        }
        vehicleDetail.setFillType(vehicleDetails.getFillType());
        vehicleDetail.setPrice(vehicleDetails.getAmount());
        vehicleDetail.setPetrolPumpId(vehicleDetails.getPetrolPumpId());
        vehicleDetail.setRequestedLitres(vehicleDetails.getRequestedLitres());
        vehicleDetail.setApprovedLitres(vehicleDetails.getApprovedLitres());
        vehicleDetail.setGivenLitres(vehicleDetails.getGivenLitres());
        try {
            if (creditDetails.getDriverPhoto() != null) {
                vehicleDetail.setDriverPhoto(creditDetails.getDriverPhoto());
            }
        } catch (Exception e) {
            log.error("Error retrieving driver photo for creditId: {}", creditDetails.getId(), e);
            vehicleDetail.setDriverPhoto(null);
        }

        try {
            if (creditDetails.getReceiptPhoto() != null) {
                vehicleDetail.setReceiptPhoto(creditDetails.getReceiptPhoto());
            }
        } catch (Exception e) {
            log.error("Error retrieving receipt photo for creditId: {}", creditDetails.getId(), e);
            vehicleDetail.setReceiptPhoto(null);
        }

        return vehicleDetail;
    }


    @Override
    public List<CustomerResponse> getAllCustomers(Integer petrolPumpId) {
        return customerRepository.findAllStatusActiveCustomerByPetrolPumpId(petrolPumpId).stream()
                .map(this::convertToResponse)
                .collect(Collectors.toList());
    }

    @Override
    public List<CustomerResponse> searchCustomersByFilters(String creditReqType, String month, String status, Integer petrolPumpId) {
        List<CustomerResponse> allCustomers = getAllCustomers(petrolPumpId);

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
        allCustomers.sort(Comparator.comparing(CustomerResponse::getCreatedDate, Comparator.nullsLast(Comparator.reverseOrder())));

        return allCustomers;
    }


    @Override
    @Transactional
    public void deleteCreditsByCustomerAndIds(Integer customerId, List<CreditApproveInput> creditInputs) {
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
            throw new IllegalArgumentException(EfuelConstants.NAME_NOT_NULL);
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
                    creditDetails.getCreatedDate().atZone(ZoneId.systemDefault()).toLocalDate() : null;

            creditRequestType = creditDetails.getCreditRequestType() != null ?
                    creditDetails.getCreditRequestType().name() : "Unknown";

            try {
                Optional<User> userDetailsOptional = userRepository.findByFullName(createdBy);
                if (userDetailsOptional.isPresent()) {
                    User userDetails = userDetailsOptional.get();
                    createdByEmailId = userDetails.getEmailId();
                } else {
                    log.error("User not found for createdBy: {}", createdBy);
                    createdByEmailId = EfuelConstants.USER_NOT_FOUND;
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
            Integer userId, Integer customerId, String creditReqType, String approvedDate) {

        if (customerId == null || creditReqType == null || creditReqType.trim().isEmpty()) {
            throw new IllegalArgumentException("customerId and creditReqType are mandatory.");
        }

        User user = null;
        if (userId != null) {
            user = userRepository.findById(userId)
                    .orElseThrow(() -> new RuntimeException(EfuelConstants.USER_NOT_FOUND));
        }

        List<CreditDetails> creditDetailsList = creditRepository.findByCustomerIdAndCreditRequestType(
                customerId, CreditRequestType.valueOf(creditReqType));
        System.out.println("Total Records Retrieved: " + creditDetailsList.size());

        // Filter APPROVED only
        creditDetailsList = creditDetailsList.stream()
                .filter(cd -> EfuelConstants.APPROVED.equalsIgnoreCase(cd.getStatus()))
                .collect(Collectors.toList());
        System.out.println("After APPROVED Filter: " + creditDetailsList.size());

//         Filter by user if provided
        if (userId != null) {
            String userFullName = user.getFullName();
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreatedBy() != null && cd.getCreatedBy().equals(userFullName))
                    .collect(Collectors.toList());
            System.out.println("After CreatedBy Filter: " + creditDetailsList.size());
        }

        // Filter by approved date if provided
        if (approvedDate != null && !approvedDate.isEmpty()) {
            String normalizedDate = approvedDate.trim().replaceAll("\\s+", " ");
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

            try {
                // Convert input string to LocalDateTime
                LocalDateTime filterDate = LocalDateTime.parse(normalizedDate, formatter);

                creditDetailsList = creditDetailsList.stream()
                        .filter(cd -> {
                            if (cd.getApprovedDate() == null) return false;

                            // Format both dates to minute precision
                            String entityDateFormatted = cd.getApprovedDate().format(formatter);
                            String filterDateFormatted = filterDate.format(formatter);

                            return entityDateFormatted.equals(filterDateFormatted);
                        })
                        .collect(Collectors.toList());

            } catch (Exception e) {
                throw new IllegalArgumentException(
                        "Invalid date format. Use 'dd-MM-yyyy HH:mm' with a space between date and time."
                );
            }
        }

        if (creditDetailsList.isEmpty()) {
            return Collections.emptyList();
        }

// Group results using LocalDateTime directly
        DateTimeFormatter groupFormatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        Map<String, List<CreditDetails>> groupedCreditDetailsMap = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> cd.getCustomer().getName() + "|" +
                        cd.getCreatedBy() + "|" +
                        cd.getApprovedBy() + "|" +
                        (cd.getApprovedDate() != null ? cd.getApprovedDate().format(groupFormatter) : "")
                ));

        return groupedCreditDetailsMap.values().stream()
                .map(this::mapToConsolidatedResponse)
                .collect(Collectors.toList());


    }

        private Map<String, Object> mapToConsolidatedResponse(List<CreditDetails> creditDetailsList) {
        Map<String, Object> responseMap = new LinkedHashMap<>();

        if (!creditDetailsList.isEmpty()) {
            CreditDetails sample = creditDetailsList.get(0);
            responseMap.put(EfuelConstants.CUSTOMER_NAME, sample.getCustomer().getName());
            responseMap.put(EfuelConstants.CUSTOMER_ID, sample.getCustomer().getId());
            responseMap.put(EfuelConstants.APPROVED_BY, sample.getApprovedBy());
            responseMap.put(EfuelConstants.CREATED_BY,sample.getCreatedBy());
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

            LocalDateTime createdDate = sample.getCreatedDate()
                    .atZone(ZoneId.systemDefault())
                    .toLocalDateTime();
            responseMap.put(EfuelConstants.CREATED_DATE, createdDate.format(formatter));

            if (sample.getApprovedDate() != null) {
                LocalDateTime approvedDate = sample.getApprovedDate()
                        .atZone(ZoneId.systemDefault())
                        .toLocalDateTime();
                responseMap.put(EfuelConstants.APPROVED_DATE, approvedDate.format(formatter));
            }

            creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.NON_FUEL)
                    .findFirst()
                    .ifPresent(nonFuelDetails -> {
                        responseMap.put(EfuelConstants.DRIVER_NAME, nonFuelDetails.getDriverName());
                        responseMap.put(EfuelConstants.VEHICLE_NUMBER, nonFuelDetails.getVehicleNumber());
                    });

            List<Map<String, Object>> vehicleDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.FUEL && cd.getVehicleDetails() != null)
                    .map(cd -> {
                        Map<String, Object> vehicleDetailMap = new LinkedHashMap<>();
                        String fillType = cd.getVehicleDetails().getFillType();

                        if (EfuelConstants.JAR.equalsIgnoreCase(fillType)) {
                            vehicleDetailMap.put(EfuelConstants.RECIPIENT_NAME, cd.getRecipientName());
                        } else if (EfuelConstants.VEHICLE.equalsIgnoreCase(fillType)) {
                            vehicleDetailMap.put(EfuelConstants.DRIVER_NAME, cd.getDriverName());
                            vehicleDetailMap.put(EfuelConstants.VEHICLE_NUMBER, cd.getVehicleNumber());
                        }

                        vehicleDetailMap.put(EfuelConstants.CREDIT_ID, cd.getId());
                        vehicleDetailMap.put(EfuelConstants.VEHICLE_ID, cd.getVehicleDetails().getId());
                        vehicleDetailMap.put(EfuelConstants.PETROL_PUMP_ID,cd.getVehicleDetails().getPetrolPumpId());
                        vehicleDetailMap.put(EfuelConstants.FUEL_TYPE, cd.getVehicleDetails().getFuelType());
                        vehicleDetailMap.put(EfuelConstants.FILL_TYPE, fillType);
                        vehicleDetailMap.put(EfuelConstants.PRICE,cd.getVehicleDetails().getAmount());

                        vehicleDetailMap.put(EfuelConstants.REQUESTED_LITRES, cd.getVehicleDetails().getRequestedLitres());
                        vehicleDetailMap.put(EfuelConstants.APPROVED_LITRES, cd.getVehicleDetails().getApprovedLitres());

                        return vehicleDetailMap;
                    })
                    .collect(Collectors.toList());

            if (!vehicleDetailsList.isEmpty()) {
                responseMap.put(EfuelConstants.VEHICLE_DETAILS, vehicleDetailsList);
            }

            List<Map<String, Object>> productDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getCreditRequestType() == CreditRequestType.NON_FUEL && cd.getProductDetails() != null)
                    .map(cd -> {
                        ProductDetails pd = cd.getProductDetails();
                        Map<String, Object> productDetailMap = new LinkedHashMap<>();
                        productDetailMap.put(EfuelConstants.PRODUCTCATEGORY, pd.getProductCategory());
                        productDetailMap.put(EfuelConstants.PRODUCTTYPE, pd.getProductType());
                        productDetailMap.put(EfuelConstants.PRODUCTNAME, pd.getProductName());
                        productDetailMap.put(EfuelConstants.PRODUCT_ID, pd.getId());
                        productDetailMap.put(EfuelConstants.PRICE,pd.getPrice());
                        productDetailMap.put(EfuelConstants.CREDIT_ID, cd.getId());
                        productDetailMap.put(EfuelConstants.REQUESTED_QUANTITY, pd.getUomQuantity());
                        productDetailMap.put(EfuelConstants.APPROVED_QUANTITY, pd.getApprovedQuantity());
                        return productDetailMap;
                    })
                    .collect(Collectors.toList());

            if (!productDetailsList.isEmpty()) {
                responseMap.put(EfuelConstants.PRODUCT_DETAILS, productDetailsList);
            }
        }

        return responseMap;
    }


    @Transactional
    public void updateCreditsByCustomer(Integer customerId, List<FuelTypeCreditInput> creditUpdateInputs) {
        if (customerId == null || creditUpdateInputs == null || creditUpdateInputs.isEmpty()) {
            throw new IllegalArgumentException("Customer ID and update details must be provided.");
        }

        Map<Integer, Double> totalAmountMap = new HashMap<>();

        for (FuelTypeCreditInput creditUpdateInput : creditUpdateInputs) {
            Integer creditId = creditUpdateInput.getCreditId();
            if (creditId == null) {
                throw new IllegalArgumentException("Credit ID must be provided for each update.");
            }

            CreditDetails creditDetails = creditRepository.findByIdAndCustomer_IdAndPetrolPumpId(
                            creditId, customerId, creditUpdateInput.getPetrolPumpId()
                    )
                    .orElseThrow(() -> new ResourceNotFoundException("Credit not found for the provided credit ID, customer ID, and petrol pump ID."));

            if (!EfuelConstants.PENDING.equalsIgnoreCase(creditDetails.getStatus())) {
                throw new RuntimeException("Only credits with Pending status can be updated.");
            }

            if (creditUpdateInput.getRecipientName() != null) {
                creditDetails.setRecipientName(creditUpdateInput.getRecipientName());
            }
            if (creditUpdateInput.getDriverFullName() != null) {
                creditDetails.setDriverName(creditUpdateInput.getDriverFullName());
            }
            if (creditUpdateInput.getVehicleNumber() != null) {
                creditDetails.setVehicleNumber(creditUpdateInput.getVehicleNumber());
            }
            if(creditUpdateInput.getAssignedToUserId()!= null){
                creditDetails.setAssignedToUserId(creditUpdateInput.getAssignedToUserId());
            }

            if (creditUpdateInput.getCreatedByUserId() != null) {
                User user = userRepository.findById(creditUpdateInput.getCreatedByUserId())
                        .orElseThrow(() -> new IllegalArgumentException("No user found for the provided creator ID."));
                creditDetails.setCreatedBy(user.getFullName());
            }

            VehicleDetails vehicleDetails = creditDetails.getVehicleDetails();
            if (vehicleDetails == null) {
                throw new RuntimeException("Vehicle details not found for credit ID: " + creditId);
            }

            if (creditUpdateInput.getFuelType() != null) {
                vehicleDetails.setFuelType(FuelType.valueOf(creditUpdateInput.getFuelType()));
            }
            if (creditUpdateInput.getPetrolPumpId() != null) {
                vehicleDetails.setPetrolPumpId(creditUpdateInput.getPetrolPumpId());
                creditDetails.setPetrolPumpId(creditUpdateInput.getPetrolPumpId());
            }
            if (creditUpdateInput.getFillType() != null) {
                vehicleDetails.setFillType(creditUpdateInput.getFillType());
            }

            Double requestedLiters = creditUpdateInput.getRequestedLiters();
            if (requestedLiters != null) {
                vehicleDetails.setRequestedLitres(requestedLiters);
            }

            Double price = creditUpdateInput.getPrice();
            if (price != null) {
                vehicleDetails.setAmount(price);

                Integer pumpId = creditUpdateInput.getPetrolPumpId();
                totalAmountMap.put(pumpId, totalAmountMap.getOrDefault(pumpId, 0.0) + price);
            }

            creditRepository.save(creditDetails);
            vehicleRepository.save(vehicleDetails);
        }

        List<CreditAmount> creditAmounts = creditAmountRepository.findByCustomerIdAndPetrolPumpIdIn(customerId, totalAmountMap.keySet());
        Map<Integer, CreditAmount> pumpIdToCreditAmount = creditAmounts.stream()
                .collect(Collectors.toMap(
                        CreditAmount::getPetrolPumpId,
                        ca -> ca,
                        (existing, duplicate) -> existing
                ));

        List<CreditAmount> toSave = new ArrayList<>();

        for (Map.Entry<Integer, Double> entry : totalAmountMap.entrySet()) {
            Integer pumpId = entry.getKey();
            Double amount = entry.getValue();

            CreditAmount existingCreditAmount = pumpIdToCreditAmount.get(pumpId);
            if (existingCreditAmount == null) {
                throw new ResourceNotFoundException("CreditAmount not found for customerId: " + customerId + " and petrolPumpId: " + pumpId);
            }

            existingCreditAmount.setTotalCreditGivenAmount(amount);
            existingCreditAmount.setStatus(EfuelConstants.PENDING);

            toSave.add(existingCreditAmount);
        }
        creditAmountRepository.saveAll(toSave);
    }



    @Override
    @Transactional
    public void updateCreditsByCustomerForNonFuel(Integer customerId, List<NonFuelTypeInput> creditUpdateInputs) {
        if (customerId == null || creditUpdateInputs == null || creditUpdateInputs.isEmpty()) {
            throw new IllegalArgumentException("Customer ID and update details must be provided.");
        }

        Map<Integer, Double> totalAmountPerPump = new HashMap<>();

        for (NonFuelTypeInput nonFuelTypeInput : creditUpdateInputs) {
            Integer petrolPumpId = nonFuelTypeInput.getPetrolPumpId();
            if (petrolPumpId == null) {
                throw new IllegalArgumentException("Petrol Pump ID must be provided.");
            }

            List<ProductInput> productInputs = nonFuelTypeInput.getProducts();
            if (productInputs == null || productInputs.isEmpty()) continue;

            for (ProductInput productInput : productInputs) {
                Integer creditId = productInput.getCreditId();
                if (creditId == null) {
                    throw new IllegalArgumentException("Credit ID must be provided for each product.");
                }

                CreditDetails creditDetails = creditRepository.findByIdAndCustomerId(creditId, customerId)
                        .orElseThrow(() -> new ResourceNotFoundException("Credit not found for ID: " + creditId + ", Customer ID: " + customerId));

                if (!EfuelConstants.PENDING.equalsIgnoreCase(creditDetails.getStatus())) {
                    throw new RuntimeException("Only credits with Pending status can be updated.");
                }

                ProductDetails productDetails = creditDetails.getProductDetails();
                if (productDetails == null) {
                    productDetails = new ProductDetails();
                }

                productDetails.setProductCategory(productInput.getProductCategory());
                productDetails.setProductName(productInput.getProductName());
                productDetails.setProductType(productInput.getProductType());
                productDetails.setPrice(productInput.getPrice());
                productDetails.setUomQuantity(productInput.getUomQuantity());
                productDetails.setPetrolPumpId(petrolPumpId);

                creditDetails.setProductDetails(productDetails);
                creditDetails.setPetrolPumpId(petrolPumpId);

                if (nonFuelTypeInput.getDriverFullName() != null) {
                    creditDetails.setDriverName(nonFuelTypeInput.getDriverFullName());
                }
                if (nonFuelTypeInput.getVehicleNumber() != null) {
                    creditDetails.setVehicleNumber(nonFuelTypeInput.getVehicleNumber());
                }
                if(nonFuelTypeInput.getAssignedToUserId()!=null){
                    creditDetails.setAssignedToUserId(nonFuelTypeInput.getAssignedToUserId());
                }
                creditRepository.save(creditDetails);

                Double price = productInput.getPrice();
                if (price != null) {
                    totalAmountPerPump.put(
                            petrolPumpId,
                            totalAmountPerPump.getOrDefault(petrolPumpId, 0.0) + price
                    );
                }
            }
        }

        for (Map.Entry<Integer, Double> entry : totalAmountPerPump.entrySet()) {
            Integer pumpId = entry.getKey();
            Double totalAmount = entry.getValue();

            CreditAmount creditAmount = creditAmountRepository
                    .findTopByCustomerIdAndPetrolPumpIdOrderByUpdatedDateDesc(customerId, pumpId)
                    .orElseThrow(() -> new ResourceNotFoundException("CreditAmount not found for pump ID: " + pumpId));

            creditAmount.setTotalCreditGivenAmount(totalAmount);
            creditAmount.setStatus(EfuelConstants.PENDING);
            creditAmountRepository.save(creditAmount);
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
            advanceSalary.setStatus(EfuelConstants.PENDING);
            advanceSalary.setPetrolPumpId(advanceSalaryInput.getPetrolPumpId());
            advanceSalary.setPurpose(advanceSalaryInput.getPurpose());
            advanceSalary.setRequestedAmount(advanceSalaryInput.getRequestedAmount());
            advanceSalary.setIsActive(true);
            advanceSalary.setUser(user);

            advanceSalaryRepository.save(advanceSalary);

            sendAdvanceSalaryNotificationToAdmins(
                    user,
                    advanceSalaryInput.getPetrolPumpId(),
                    advanceSalaryInput.getPurpose(),
                    advanceSalaryInput.getRequestedAmount(),
                    LocalDateTime.now()
            );
            System.out.println("AdvanceSalary saved successfully!");
        } catch (Exception e) {
            System.err.println("Error occurred while saving AdvanceSalary: " + e.getMessage());
            throw new RuntimeException("An error occurred while saving the advance salary request.");
        }
    }

    public void sendAdvanceSalaryNotificationToAdmins(User sender, Integer petrolPumpId, String purpose, Double requestedAmount, LocalDateTime requestedDate) {
//        List<User> adminUsers = userRepository.findAdminsByPetrolPumpId(petrolPumpId);
        List<UserResponseDTO> adminUsers=userService.getUsersByPumpAndRole(petrolPumpId,3);
        //List<User> adminUsers = userRepository.findAllAdminByPetrolPumpIds(Set.of(petrolPumpId));

        if (CollectionUtils.isEmpty(adminUsers)) {
            log.warn("No Admin users found. Notification not sent.");
            return;
        }
        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle("Advance Salary Request");
        notificationDetails.setSubject("Advance salary requested by " + sender.getFullName() + " for: " + purpose);
        notificationDetails.setNotificationType("ADVANCE_SALARY");
        notificationDetails.setStatus(EfuelConstants.PENDING);
        notificationDetails.setPetrolPumpId(petrolPumpId);
        notificationDetailsRepository.save(notificationDetails);

        NotificationRequestNew notification = new NotificationRequestNew();
        notification.setTitle("Advance Salary Request");
        notification.setData(Map.of("action","Advance Salary Request"));
        DecimalFormat df = new DecimalFormat("###.##");
        String formattedAmount = "₹" + df.format(requestedAmount);

        String messageBody = String.format(
                "%s\nHe has requested an advance salary of %s. Please review and take appropriate action.",
                sender.getFullName(),
                formattedAmount
        );

        notification.setBody(messageBody);

        List<String> deviceTokens = adminUsers.stream()
                .map(UserResponseDTO::getDeviceId)
                .filter(Objects::nonNull)
                .filter(token -> !token.trim().isEmpty())
                .collect(Collectors.toList());

        System.err.println(deviceTokens);

        if (CollectionUtils.isEmpty(deviceTokens)) {
            log.warn("No device tokens available. Push notification will not be sent.");
        } else {
            notification.setDeviceTokens(deviceTokens);

            Map<String, String> dataMap = Map.of(
                    "status", EfuelConstants.PENDING,
                    "userId", String.valueOf(sender.getId()),
                    "notificationId", String.valueOf(notificationDetails.getId())
            );
            notification.setData(dataMap);

            String notificationResponse = PushNotificationService.sendNotificationToMultipleDevices(notification);
            log.info("Push Notification Result: {}", notificationResponse);
        }

        List<UserNoticeMapping> mappings = new ArrayList<>();
        for (UserResponseDTO admin : adminUsers) {
            UserNoticeMapping mapping = new UserNoticeMapping();
            mapping.setReceiverId(admin.getUserId());
            mapping.setSenderId(sender.getId());
            mapping.setNotificationId(notificationDetails.getId());
            mapping.setIsRead(false);
            mappings.add(mapping);
        }
        userNoticeMappingRepository.saveAll(mappings);

        log.info("Advance salary notification created and mapped for all Admins.");
    }

    @Override
    public List<Map<String, Object>> getCreditDetails(Integer customerId, String creditReqType, Integer creditId,Integer petrolPumpId, String statusGroup, YearMonth month) {
        List<CreditDetails> creditDetailsList = (customerId != null)
                ? creditRepository.findByCustomerIdOrderByCreatedDateDesc(customerId)
                : creditRepository.findAllOrderByCreatedDateDesc(petrolPumpId);

        log.info("Fetched {} records for {}.", creditDetailsList.size(), customerId != null ? "customer ID " + customerId : "all customers");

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
                    .filter(cd -> creditId.equals(cd.getId()))
                    .collect(Collectors.toList());
            log.info("Records after 'creditId' filter: {}", creditDetailsList.size());
        }

        if (statusGroup != null && !statusGroup.trim().isEmpty()) {
            Set<String> statusSet = Arrays.stream(statusGroup.split("[/,]"))
                    .map(String::trim)
                    .map(String::toLowerCase)
                    .collect(Collectors.toSet());

            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> statusSet.contains(cd.getStatus().toLowerCase()))
                    .collect(Collectors.toList());
            log.info("Records after 'statusGroup' filter: {}", creditDetailsList.size());
        }

        if (month != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> {
                        LocalDateTime createdDate = cd.getCreatedDate().atZone(ZoneId.systemDefault()).toLocalDateTime();
                        return createdDate.getYear() == month.getYear() && createdDate.getMonthValue() == month.getMonthValue();
                    })
                    .collect(Collectors.toList());
            log.info("Records after 'month' filter: {}", creditDetailsList.size());
        }

        if (petrolPumpId != null) {
            creditDetailsList = creditDetailsList.stream()
                    .filter(cd -> cd.getPetrolPumpId() != null && petrolPumpId.equals(cd.getPetrolPumpId()))
                    .collect(Collectors.toList());
            log.info("Records after 'petrolPumpId' filter: {}", creditDetailsList.size());
        }


        if (creditDetailsList.isEmpty()) {
            throw new ResourceNotFoundException("No data found for the given criteria.");
        }
        creditDetailsList.sort(Comparator.comparing(CreditDetails::getCreatedDate, Comparator.nullsLast(Comparator.reverseOrder())));

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");

//        List<Map<String, Object>> finalList = creditDetailsList.stream()
//                .collect(Collectors.groupingBy(cd -> {
//                    Map<String, Object> keyMap = new LinkedHashMap<>();
//                    keyMap.put(EfuelConstants.CUSTOMER_ID, cd.getCustomer() != null ? cd.getCustomer().getId() : "Unknown ID");
//                    keyMap.put(EfuelConstants.CUSTOMER_NAME, cd.getCustomer() != null ? cd.getCustomer().getName() : "Unknown Name");
//
//                    keyMap.put(EfuelConstants.CREATED_BY, cd.getCreatedBy() != null ? cd.getCreatedBy() : "Unknown Creator");
//                    keyMap.put(EfuelConstants.COMPANY_NAME, cd.getCustomer() != null ? cd.getCustomer().getCompanyName() : "Unknown Company");
//                    keyMap.put(EfuelConstants.APPROVED_DATE, cd.getApprovedDate() != null
//                            ? cd.getApprovedDate().toInstant().atZone(ZoneId.systemDefault()).toLocalDateTime().format(formatter)
//                            : "Not Approved");
//                    keyMap.put(EfuelConstants.CREATED_DATE, cd.getCreatedDate() != null
//                            ? cd.getCreatedDate().toInstant().atZone(ZoneId.systemDefault()).toLocalDateTime().format(formatter)
//                            : "01-01-1970 00:00");
//                    keyMap.put("creditReqType", cd.getCreditRequestType() != null
//                            ? formatCreditRequestType(cd.getCreditRequestType().name())
//                            : "Unknown Request Type");
//                    keyMap.put(EfuelConstants.STATUS, cd.getStatus() != null ? cd.getStatus() : "Unknown Status");
//                    return keyMap;
//                }, LinkedHashMap::new, Collectors.mapping(CreditDetails::getId, Collectors.toList())))
//                .entrySet().stream()
//                .map(entry -> {
//                    Map<String, Object> responseMap = new LinkedHashMap<>(entry.getKey());
//                    responseMap.put(EfuelConstants.CREDIT_IDS, entry.getValue());
//                    return responseMap;
//                })
//                .sorted(Comparator.comparing(map -> {
//                    String createdDateStr = (String) map.get(EfuelConstants.CREATED_DATE);
//                    try {
//                        return LocalDateTime.parse(createdDateStr, formatter);
//                    } catch (DateTimeParseException e) {
//                        log.error("Invalid date format in map: {}", createdDateStr);
//                        return LocalDateTime.MIN;
//                    }
//                }, Comparator.reverseOrder()))
//                .collect(Collectors.toList());

        List<Map<String, Object>> finalList = creditDetailsList.stream()
                .collect(Collectors.groupingBy(cd -> {
                    Map<String, Object> keyMap = new LinkedHashMap<>();
                    keyMap.put(EfuelConstants.CUSTOMER_ID, cd.getCustomer() != null ? cd.getCustomer().getId() : "Unknown ID");
                    keyMap.put(EfuelConstants.CUSTOMER_NAME, cd.getCustomer() != null ? cd.getCustomer().getName() : "Unknown Name");
                    keyMap.put(EfuelConstants.CREATED_BY, cd.getCreatedBy() != null ? cd.getCreatedBy() : "Unknown Creator");
                    keyMap.put(EfuelConstants.COMPANY_NAME, cd.getCustomer() != null ? cd.getCustomer().getCompanyName() : "Unknown Company");
//                    keyMap.put(EfuelConstants.REJECTED_REMARK,cd.getGivenRemarks())

                    AtomicReference<String> assignedToName = new AtomicReference<>("Not Assigned");
                    if (cd.getAssignedToUserId() != null) {
                        userRepository.findById(cd.getAssignedToUserId())
                                .ifPresent(u -> assignedToName.set(u.getFullName()));
                    }
                    keyMap.put(EfuelConstants.ASSIGNED_TO_USER_NAME, assignedToName.get());
                    keyMap.put(EfuelConstants.APPROVED_DATE, cd.getApprovedDate() != null
                            ? cd.getApprovedDate().atZone(ZoneId.systemDefault()).toLocalDateTime().format(formatter)
                            : "Not Approved");
                    keyMap.put(EfuelConstants.CREATED_DATE, cd.getCreatedDate() != null
                            ? cd.getCreatedDate().atZone(ZoneId.systemDefault()).toLocalDateTime().format(formatter)
                            : "null");
                    keyMap.put("creditReqType", cd.getCreditRequestType() != null
                            ? formatCreditRequestType(cd.getCreditRequestType().name())
                            : "Unknown Request Type");
                    keyMap.put(EfuelConstants.STATUS, cd.getStatus() != null ? cd.getStatus() : "Unknown Status");
                    return keyMap;
                }, LinkedHashMap::new, Collectors.mapping(CreditDetails::getId, Collectors.toList())))
                .entrySet().stream()
                // filter out empty groups
                .filter(entry -> entry.getValue() != null && !entry.getValue().isEmpty())
                .map(entry -> {
                    Map<String, Object> responseMap = new LinkedHashMap<>(entry.getKey());
                    responseMap.put(EfuelConstants.CREDIT_IDS, entry.getValue());
                    return responseMap;
                })
                .sorted(Comparator.comparing(map -> {
                    String createdDateStr = (String) map.get(EfuelConstants.CREATED_DATE);
                    try {
                        return LocalDateTime.parse(createdDateStr, formatter);
                    } catch (DateTimeParseException e) {
                        log.error("Invalid date format in map: {}", createdDateStr);
                        return LocalDateTime.MIN;
                    }
                }, Comparator.reverseOrder()))
                .collect(Collectors.toList());


        return finalList;
    }


    private String formatCreditRequestType(String value) {
        if (value == null || value.isEmpty()) {
            return "Unknown Request Type";
        }
        value = value.toLowerCase();
        if (value.contains("_")) {
            String[] parts = value.split("_");
            return Character.toUpperCase(parts[0].charAt(0)) + parts[0].substring(1) + " " +
                    Character.toUpperCase(parts[1].charAt(0)) + parts[1].substring(1);
        }
        return Character.toUpperCase(value.charAt(0)) + value.substring(1);
    }


//    private String formatCreditRequestType(String value) {
//        if (value == null || value.isEmpty()) {
//            return value;
//        }
//        value = value.toLowerCase();
//        if (value.contains("_")) {
//            String[] parts = value.split("_");
//            return Character.toUpperCase(parts[0].charAt(0)) + parts[0].substring(1) + " " +
//                    Character.toUpperCase(parts[1].charAt(0)) + parts[1].substring(1);
//        }
//        return Character.toUpperCase(value.charAt(0)) + value.substring(1);
//    }

    @Override
    @Transactional
    public List<Map<String, Object>> getCreditsAndAdvanceSalary(Integer petrolPumpId) {
        List<Map<String, Object>> responseList = new ArrayList<>();
//        List<CreditDetails> pendingCredits = creditRepository.findAllOrderByCreatedDateDesc(petrolPumpId)
//                .stream()
//                .filter(credit -> credit.getStatus() != null && EfuelConstants.PENDING.equalsIgnoreCase(credit.getStatus().trim()))
//                .toList();
        List<CreditDetails> pendingCredits = creditRepository.findAllCreditDetailsOrderByCreatedDateDescANDStatusPending(petrolPumpId);
        List<Map<String, Object>> creditDetails = pendingCredits.stream()
                .collect(Collectors.groupingBy(
                        credit -> Map.of(
                                EfuelConstants.CUSTOMER_NAME, credit.getCustomer().getName(),
                                EfuelConstants.PETROL_PUMP_ID,credit.getPetrolPumpId(),
                                EfuelConstants.CUSTOMER_ID, credit.getCustomer().getId(),
                                EfuelConstants.CREATED_BY, credit.getCreatedBy(),
                                EfuelConstants.CREATED_DATE, formatDate(credit.getCreatedDate()),
                                EfuelConstants.CREDIT_REQUEST_TYPE, credit.getCreditRequestType() != null ? credit.getCreditRequestType().name() : "Unknown"
                        ),
                        Collectors.mapping(CreditDetails::getId, Collectors.toList())
                ))
                .entrySet().stream()
                .map(entry -> {
                    Map<String, Object> creditMap = new LinkedHashMap<>(entry.getKey());
                    creditMap.put(EfuelConstants.CREDIT_IDS, entry.getValue());
                    return creditMap;
                })
                .toList();
//        List<AdvanceSalary> pendingSalaries = advanceSalaryRepository.findAll()
//                .stream()
//                .filter(salary -> salary.getStatus() != null && EfuelConstants.PENDING.equalsIgnoreCase(salary.getStatus().trim()))
//                .toList();
        List<AdvanceSalary> pendingSalaries = advanceSalaryRepository.findByPetrolPumpIdAndStatusPending(petrolPumpId);
        List<Map<String, Object>> advanceSalaries = pendingSalaries.stream()
                .map(salary -> {
                    Map<String, Object> salaryMap = new LinkedHashMap<>();
                    salaryMap.put(EfuelConstants.REQUESTED_BY_USER_ID, salary.getUser().getId());
                    salaryMap.put(EfuelConstants.REQUESTED_PURPOSE, salary.getPurpose());
                    salaryMap.put(EfuelConstants.PETROL_PUMP_ID,salary.getPetrolPumpId());
                    salaryMap.put(EfuelConstants.REQUESTED_ID, salary.getId());
                    salaryMap.put(EfuelConstants.REQUESTED_BY_USER, salary.getUser().getFullName());
                    salaryMap.put(EfuelConstants.REQUESTED_AMOUNT, salary.getRequestedAmount());
                    salaryMap.put(EfuelConstants.CREATED_DATE, formatDate(salary.getCreatedTime()));
                    return salaryMap;
                })
                .toList();
        responseList.addAll(creditDetails);
        responseList.addAll(advanceSalaries);
        responseList.sort((entry1, entry2) -> {
            String date1Str = (String) entry1.get(EfuelConstants.CREATED_DATE);
            String date2Str = (String) entry2.get(EfuelConstants.CREATED_DATE);

            if (date1Str == null) return 1;
            if (date2Str == null) return -1;

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
            LocalDateTime date1 = LocalDateTime.parse(date1Str, formatter);
            LocalDateTime date2 = LocalDateTime.parse(date2Str, formatter);

            return date2.compareTo(date1);
        });


        return responseList;
    }

    private String formatDate(LocalDateTime date) {
        if (date == null) return null;
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy HH:mm");
        return date
                .atZone(ZoneId.systemDefault())
                .toLocalDateTime()
                .format(formatter);
    }


    @Override
    public List<Map<String, Object>> getAdvanceSalary(Integer requestId) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(requestId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found for the requested ID: " + requestId));
        Map<String, Object> salaryDetails = new LinkedHashMap<>();
        salaryDetails.put(EfuelConstants.REQUESTED_BY, advanceSalary.getUser().getFullName());
        salaryDetails.put(EfuelConstants.REQUESTED_AMOUNT, advanceSalary.getRequestedAmount());
        salaryDetails.put(EfuelConstants.APPROVED_AMOUNT,advanceSalary.getApprovedAmount());
        salaryDetails.put(EfuelConstants.PURPOSE, advanceSalary.getPurpose());
        salaryDetails.put(EfuelConstants.PETROL_PUMP_ID,advanceSalary.getPetrolPumpId());
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");

        salaryDetails.put(
                EfuelConstants.REQUESTED_DATE,
                advanceSalary.getDate() != null ? advanceSalary.getDate().format(formatter) : null
        );
        return List.of(salaryDetails);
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
            advanceSalary.setStatus(EfuelConstants.APPROVED);
            advanceSalary.setApprovedAmount(approvedAmount);
        }
        else {
            advanceSalary.setStatus(EfuelConstants.REJECTED);
            advanceSalary.setRemarks(remarks != null ? remarks : "No remarks provided");
        }

        AdvanceSalary saveAdvanceSalary = advanceSalaryRepository.save(advanceSalary);
        User targetUser = saveAdvanceSalary.getUser();
        if (targetUser == null) {
            throw new IllegalStateException("The user who requested the advance salary does not exist.");
        }
        sendAdvanceSalaryResponseNotificationToUser(targetUser, advanceSalary,isApproved);
        Map<String, Object> response = new LinkedHashMap<>();
        response.put("message", isApproved ? "Advance salary approved successfully!" : "Advance salary rejected successfully!");
        return response;
    }

    public void sendAdvanceSalaryResponseNotificationToUser(User approver, AdvanceSalary advanceSalary,Boolean isApproved) {
        User requester = advanceSalary.getUser();
        String actionStatus=null;
        if(isApproved){
            actionStatus = "APPROVED";
        }
        else
            actionStatus = "REJECTED";
        if (requester.getDeviceId() == null) {
            log.warn("Requester has no device ID. Skipping push notification.");
            return;
        }

        NotificationDetails notificationDetails = new NotificationDetails();
        notificationDetails.setTitle("Advance Salary " + advanceSalary.getStatus());
        notificationDetails.setSubject("Your advance salary request has been " + advanceSalary.getStatus().toLowerCase());
        notificationDetails.setNotificationType("ADVANCE_SALARY_RESPONSE");
        notificationDetails.setStatus(advanceSalary.getStatus());
        notificationDetails.setPetrolPumpId(advanceSalary.getPetrolPumpId());
        notificationDetailsRepository.save(notificationDetails);

        NotificationRequestNew notification = new NotificationRequestNew();
        notification.setTitle("Advance Salary " + advanceSalary.getStatus());
        notification.setBody("Your request has been " + advanceSalary.getStatus().toLowerCase() + " by " + approver.getFullName());

        notification.setDeviceTokens(Collections.singletonList(requester.getDeviceId()));
        Map<String, String> dataMap = Map.of(
                "action","ADVANCE SALARY "+actionStatus,
                "status", advanceSalary.getStatus(),
                "approvedAmount",String.valueOf(advanceSalary.getApprovedAmount()),
                "requestId", String.valueOf(advanceSalary.getId()),
                "notificationId", String.valueOf(notificationDetails.getId()),
                "approvedBy", approver.getFullName()
        );
        notification.setData(dataMap);

        String result = PushNotificationService.sendNotificationToMultipleDevices(notification);
        log.info("Push Notification Sent to Requester: {}", result);
        UserNoticeMapping mapping = new UserNoticeMapping();
        mapping.setReceiverId(requester.getId());
        mapping.setSenderId(approver.getId());
        mapping.setNotificationId(notificationDetails.getId());
        mapping.setIsRead(false);
        userNoticeMappingRepository.save(mapping);

        log.info("Notification for advance salary response mapped to requester.");
    }


    @Override
    public void deleteAdvanceSalary(Integer advanceSalaryId) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(advanceSalaryId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found with ID: " + advanceSalaryId));
        if (!EfuelConstants.PENDING.equalsIgnoreCase(advanceSalary.getStatus())) {
            throw new IllegalStateException("Advance salary can only be deleted if it is in 'Pending' status.");
        }
        advanceSalary.setIsActive(false);
        advanceSalaryRepository.save(advanceSalary);
    }


    @Override
    public Map<String, Object> updateAdvanceSalary(Integer advanceSalaryId, AdvanceSalaryInput input) {
        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(advanceSalaryId)
                .orElseThrow(() -> new ResourceNotFoundException("No advance salary found with ID: " + advanceSalaryId));
        if (!EfuelConstants.PENDING.equalsIgnoreCase(advanceSalary.getStatus())) {
            throw new IllegalArgumentException("Advance salary can only be updated when the status is 'Pending'.");
        }
        if (input.getRequestedAmount() == null || input.getRequestedAmount() <= 0) {
            throw new IllegalArgumentException("Invalid requested amount. It must be greater than 0.");
        }
        if (input.getRequestedDate() != null) {
            advanceSalary.setDate(input.getRequestedDate());
        }
        if (input.getPetrolPumpId() != null) {
            advanceSalary.setPetrolPumpId(input.getPetrolPumpId());
        }
        if (input.getPurpose() != null && !input.getPurpose().trim().isEmpty()) {
            advanceSalary.setPurpose(input.getPurpose());
        }
        advanceSalary.setRequestedAmount(input.getRequestedAmount());
        advanceSalaryRepository.save(advanceSalary);
        return Collections.singletonMap(EfuelConstants.MESSAGE, "Updated successfully");
    }

    public String getRejectedRemarkByCreditIds(List<Integer> creditIds, Integer customerId) {
        if (creditIds == null || creditIds.isEmpty()) {
            throw new IllegalArgumentException("No credit IDs provided.");
        }
        List<CreditDetails> creditDetailsList = creditRepository.findAllById(creditIds).stream()
                .filter(cd -> EfuelConstants.REJECTED.equalsIgnoreCase(cd.getStatus())) // Filter for rejected status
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
            throw new IllegalArgumentException(EfuelConstants.ADVANCE_SALARY_ID_MANDATORY);
        }

        AdvanceSalary advanceSalary = advanceSalaryRepository.findById(advanceSalaryId)
                .orElseThrow(() -> new ResourceNotFoundException(EfuelConstants.ADVANCE_SALARY_NOT_FOUND + advanceSalaryId));

        if (!EfuelConstants.REJECTED.equalsIgnoreCase(advanceSalary.getStatus())) {
            throw new ResourceNotFoundException(EfuelConstants.ADVANCE_SALARY_NOT_REJECTED + advanceSalaryId);
        }

        String remarks = advanceSalary.getRemarks();
        if (remarks == null || remarks.trim().isEmpty()) {
            throw new ResourceNotFoundException("No rejected remarks found for advance salary ID: " + advanceSalaryId);
        }

        return remarks;
    }

    @Override
    public List<Map<String, Object>> getAllFuelDetails(Integer petrolPumpId) {
        List<FuelDetailsTable> fuelDetailsList = fuelDetailsTableRepository.findByPetrolPumpId(petrolPumpId);

        Map<String, FuelDetailsTable> uniqueFuelDetails = new LinkedHashMap<>();

        for (FuelDetailsTable fuel : fuelDetailsList) {
            String fuelType = fuel.getFuelType();

            if (!uniqueFuelDetails.containsKey(fuelType)) {
                uniqueFuelDetails.put(fuelType, fuel);
            }
        }

        List<Map<String, Object>> response = new ArrayList<>();
        for (FuelDetailsTable fuel : uniqueFuelDetails.values()) {
            Map<String, Object> fuelMap = new HashMap<>();
            fuelMap.put(EfuelConstants.FUEL_TYPE, fuel.getFuelType());
            fuelMap.put(EfuelConstants.QUANTITY, "1L");
            fuelMap.put(EfuelConstants.PRICE, fuel.getPrice());
            response.add(fuelMap);
        }

        return response;
    }

    @Override
    public List<Map<String, Object>> getAllProductDetails(Integer petrolPumpId) {
        Set<String> seenProducts = new HashSet<>();
        List<Map<String, Object>> response = new ArrayList<>();
        List<NonFuelProducts> commonProducts = nonFuelProductsRepository.findAll();
        for (NonFuelProducts product : commonProducts) {
            if (product.getPrice() != null && product.getPrice() != 0.0) {
                String uniqueKey = (product.getProductCategory() + "|" + product.getProductName() + "|" + product.getProductType()).toLowerCase();
                if (seenProducts.add(uniqueKey)) {
                    Map<String, Object> map = new HashMap<>();
                    map.put(EfuelConstants.PRODUCT_CATEGORY, product.getProductCategory());
                    map.put(EfuelConstants.PRODUCT_TYPE, product.getProductType());
                    map.put(EfuelConstants.PRODUCT_NAME, product.getProductName());
                    map.put(EfuelConstants.PRICE, product.getPrice());
                    response.add(map);
                }
            }
        }
        if (petrolPumpId != null && petrolPumpId > 0) {
            List<ProductsDetails> pumpProducts = productDetailsRepository.findByPetrolPumpId(petrolPumpId);
            for (ProductsDetails product : pumpProducts) {
                if (product.getPrice() != null && product.getPrice() != 0.0) {
                    String uniqueKey = (product.getProductCategory() + "|" + product.getProductName() + "|" + product.getProductType()).toLowerCase();
                    if (seenProducts.add(uniqueKey)) {
                        Map<String, Object> map = new HashMap<>();
                        map.put(EfuelConstants.PRODUCT_CATEGORY, product.getProductCategory());
                        map.put(EfuelConstants.PRODUCT_TYPE, product.getProductType());
                        map.put(EfuelConstants.PRODUCT_NAME, product.getProductName());
                        map.put(EfuelConstants.PRICE, product.getPrice());
                        response.add(map);
                    }
                }
            }
        }

        return response;
    }


    public Map<String, String> getProductsByCategory(String category, Integer petrolPumpId) {
        Map<String, String> response = new HashMap<>();

        if (category == null || category.isEmpty()) {
            throw new RuntimeException("Category is required for fetching products");
        }
        if (petrolPumpId == null) {
            throw new RuntimeException("Petrol Pump ID is required");
        }

        List<NonFuelProducts> commonProducts = nonFuelProductsRepository.findByProductCategoryIgnoreCase(category);

        System.err.println(commonProducts);

        List<ProductsDetails> pumpSpecificProducts = productsDetailsRepository
                .findByProductCategoryAndPetrolPumpId(category, petrolPumpId);

        System.err.println(pumpSpecificProducts);
        if (commonProducts.isEmpty() && pumpSpecificProducts.isEmpty()) {
            throw new RuntimeException(EfuelConstants.NO_PRODUCT_FOUND_FOR_THIS_CATEGORY + category);
        }
        Set<String> productNames = new LinkedHashSet<>();
        commonProducts.stream()
                .map(NonFuelProducts::getProductName)
                .filter(Objects::nonNull)
                .map(name -> name.split("#")[0].trim())  // Remove "#true" or similar
                .forEach(productNames::add);
        pumpSpecificProducts.stream()
                .map(ProductsDetails::getProductName)
                .filter(Objects::nonNull)
                .map(name -> name.split("#")[0].trim())  // Remove "#true" or similar
                .forEach(productNames::add);

        Set<String> productTypes = new LinkedHashSet<>();
        commonProducts.stream()
                .map(NonFuelProducts::getProductType)
                .filter(Objects::nonNull)
                .map(type -> type.split("#")[0].trim())
                .forEach(productTypes::add);
        pumpSpecificProducts.stream()
                .map(ProductsDetails::getProductType)
                .filter(Objects::nonNull)
                .map(type -> type.split("#")[0].trim())
                .forEach(productTypes::add);

        response.put(EfuelConstants.PRODUCT_NAME, String.join(", ", productNames));
        response.put(EfuelConstants.PRODUCT_TYPE, String.join(", ", productTypes));

        return response;
    }

    @Override
    public List<AdvanceSalaryResponse> getAdvanceSalaryList(Integer userId, Integer petrolPumpId) {
        if (userId != null && petrolPumpId == null) {
            List<AdvanceSalary> salaries = advanceSalaryRepository.findByUserId(userId);

            return salaries.stream()
                    .map(this::mapToAdvanceSalaryResponse)
                    .filter(response -> response.getStatus() != null)
                    .collect(Collectors.toList());
        } else if (petrolPumpId != null) {
            List<AdvanceSalary> salaries = advanceSalaryRepository.findByPetrolPumpId(petrolPumpId);

            return salaries.stream()
                    .map(this::mapToAdvanceSalaryResponse)
                    .filter(response -> response.getStatus() != null)
                    .collect(Collectors.toList());
        } else {
            throw new IllegalArgumentException("Either userId or petrolPumpId must be provided.");
        }

    }



    private AdvanceSalaryResponse mapToAdvanceSalaryResponse(AdvanceSalary advanceSalary) {
        return new AdvanceSalaryResponse(
                advanceSalary.getId(),
                advanceSalary.getUser().getFullName(),
                advanceSalary.getUser().getId(),
                advanceSalary.getPetrolPumpId(),
                advanceSalary.getRequestedAmount(),
                advanceSalary.getApprovedAmount(),
                advanceSalary.getDate(),
                advanceSalary.getPurpose(),
                advanceSalary.getStatus(),
                advanceSalary.getRemarks()
        );
    }



    @Override
    public Map<String, Object> getCreditForSaleCalculation(String date, Integer petrolPumpId) {
        try {

            if (date == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }


            DateTimeFormatter inputFormatter = DateTimeFormatter.ofPattern("dd/MM/yyyy");
            DateTimeFormatter outputFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
            LocalDate d = LocalDate.parse(date, inputFormatter);
            String formattedDate = d.format(outputFormatter);
            String dateFormat =date.replace("/","-");

            List<CreditPaymentResponse> creditPaymentResponses = paymentRepository.getApprovedPaymentsByDate(dateFormat, petrolPumpId);
            List<AdvanceSalary> advanceSalary = advanceSalaryRepository.findByCreatedDate(formattedDate,petrolPumpId);
            List<CreditGivenResponse> creditGivenResponses = creditRepository.findCreditGivenByPumpAndDate(petrolPumpId, formattedDate);
            for (CreditGivenResponse response : creditGivenResponses){
                System.out.println(response.getCustomerId());
                List<FuelCreditResponse>  fuelCreditResponses = creditRepository.getFuelCreditDetails(response.getCustomerId(), petrolPumpId, formattedDate);
                List<NonFuelCreditResponse> nonFuelCreditResponses = creditRepository.getNonFuelCreditDetails(response.getCustomerId(), petrolPumpId, formattedDate);
                response.setFUEL(fuelCreditResponses);
                response.setNon_Fuel(nonFuelCreditResponses);
                double totalFuelCreditAmount = fuelCreditResponses.stream()
                        .mapToDouble(FuelCreditResponse::getCreditAmount)
                        .sum();
                double totalNonFuelCreditAmount = nonFuelCreditResponses.stream()
                        .mapToDouble(NonFuelCreditResponse::getCreditAmount)
                        .sum();
                double totalCreditAmount = totalFuelCreditAmount + totalNonFuelCreditAmount;
                response.setAmount(totalCreditAmount);
            }
            List<AdvanceSalaryResponse> advanceSalaryResponses = new ArrayList<>();

            for (AdvanceSalary salary : advanceSalary){
                advanceSalaryResponses.add(new AdvanceSalaryResponse(salary.getUser().getFullName(), salary.getRequestedAmount()));
            }

            CreditCalculationResponse response = new CreditCalculationResponse(
                    creditPaymentResponses,
                    creditGivenResponses,
                    advanceSalaryResponses
            );

            return Map.of(EfuelConstants.MESSAGE, "All credit details", "data", response);


        } catch (Exception e) {
            log.error("error on getting credit for sales calculation: {}", e.getMessage());
            throw e;
        }
    }



    @Override
    public Map<String, Object> editCreditCustomer(String customerData, MultipartFile identityProof, MultipartFile bankCheque) {
        try {
            CustomerVehicleInput input = EfuelUtil.convertToJson(customerData, CustomerVehicleInput.class);
            if (input == null || input.getId() == null){
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }
            Customer customer = customerRepository.findById(input.getId()).orElseThrow(()-> new RuntimeException(EfuelConstants.CUSTOMER_NOT_FOUND));
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM-dd");
            Optional.ofNullable(input.getName()).ifPresent(customer::setName);
            Optional.ofNullable(input.getCompanyName()).ifPresent(customer::setCompanyName);
            Optional.ofNullable(input.getPhoneNumber()).ifPresent(customer::setPhoneNumber);
            Optional.ofNullable(input.getAddress()).ifPresent(customer::setAddress);
            Optional.ofNullable(input.getCreditLimitAmount()).ifPresent(customer::setLimitAmount);
            Optional.ofNullable(input.getDueAmount()).ifPresent(customer::setDueAmount);
            Optional.ofNullable(input.getCreditStartDate()).map(dateStr -> LocalDate.parse(dateStr, formatter)).ifPresent(customer::setStartDate);
            Optional.ofNullable(input.getCreditEndDate()).map(dateStr -> LocalDate.parse(dateStr, formatter)).ifPresent(customer::setEndDate);
            Optional.ofNullable(input.getRepaymentTerms()).ifPresent(customer::setRepaymentTerm);
            Optional.ofNullable(input.getInterestRate()).ifPresent(customer::setInterestRate);
            Optional.ofNullable(identityProof)
                    .filter(file -> !file.isEmpty())
                    .map(file -> {
                        try {
                            return uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
                        } catch (Exception e) {
                            throw new RuntimeException(e);
                        }
                    })
                    .ifPresent(customer::setIdentityProofFilename);

            Optional.ofNullable(bankCheque)
                    .filter(file -> !file.isEmpty())
                    .map(file -> {
                        try {
                            return uploadImageHelper.uploadImages(List.of(file)).getFileNames().get(0);
                        } catch (Exception e) {
                            throw new RuntimeException(e);
                        }
                    })
                    .ifPresent(customer::setBlankChequeFilename);

            Optional.ofNullable(input.getVehicles()).ifPresent(vehicleInputs -> {
                List<VehicleDetailsTable> existingVehicles = customer.getVehicleDetailsTables();
                Map<Integer, VehicleDetailsTable> existingMap = existingVehicles.stream()
                        .filter(v -> v.getId() != null)
                        .collect(Collectors.toMap(VehicleDetailsTable::getId, v -> v));
                List<VehicleDetailsTable> finalList = new ArrayList<>();

                for (VehicleInput vehicleInput : vehicleInputs) {
                    if (vehicleInput.getId() != null && existingMap.containsKey(vehicleInput.getId())) {
                        VehicleDetailsTable existing = existingMap.get(vehicleInput.getId());
                        existing.setVehicleNumber(vehicleInput.getVehicleNumber());
                        existing.setVehicleType(vehicleInput.getVehicleType());
                        existing.setFuelType(vehicleInput.getFuelType());
                        existing.setTankCapacity(vehicleInput.getTankCapacity());
                        finalList.add(existing);
                    } else {
                        VehicleDetailsTable newVehicle = new VehicleDetailsTable();
                        newVehicle.setVehicleNumber(vehicleInput.getVehicleNumber());
                        newVehicle.setVehicleType(vehicleInput.getVehicleType());
                        newVehicle.setFuelType(vehicleInput.getFuelType());
                        newVehicle.setTankCapacity(vehicleInput.getTankCapacity());
                        newVehicle.setPetrolPumpId(customer.getPetrolPumpId());
                        newVehicle.setCustomerId(customer.getId());
                        finalList.add(newVehicle);
                    }
                }
                existingVehicles.clear();
                existingVehicles.addAll(finalList);
            });



            customerRepository.save(customer);
            return Map.of(EfuelConstants.MESSAGE, "Customer updated successfully", EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
        } catch (Exception e) {
            log.error("Error on editing credit customer details: {}", e.getMessage());
            throw e;
        }
    }

    @Override
    public Map<String, Object> getGivenCredit(Integer customerId) {
        try {
            if (customerId == null) {
                throw new RuntimeException(EfuelConstants.NEED_ALL_DETAILS);
            }

            List<CreditDetails> allCredits = creditRepository.findByCustomerId(customerId);
            System.err.println(allCredits.size());

            DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MMMM-yyyy");

            Map<String, List<CreditDetails>> groupedByMonth =
                    allCredits.stream()
                            .collect(Collectors.groupingBy(
                                    credit -> credit.getCreatedDate().format(formatter)
                            ));


            List<CreditMonthResponse> result = new ArrayList<>();

            for (Map.Entry<String, List<CreditDetails>> entry : groupedByMonth.entrySet()) {
                CreditMonthResponse monthDto = new CreditMonthResponse();
                monthDto.setMonth(entry.getKey());

                List<CreditEntryResponse> creditResponse = new ArrayList<>();
                for (CreditDetails credit : entry.getValue()) {
                    CreditEntryResponse creditEntryResponse = new CreditEntryResponse();
                    creditEntryResponse.setCreditReqType(credit.getCreditRequestType().name());
                    creditEntryResponse.setCreatedBy(credit.getCreatedBy());
                    creditEntryResponse.setCreatedDate(credit.getCreatedDate());
                    creditEntryResponse.setTotalAmount(credit.getCreditAmount());

                    if (EfuelConstants.FUEL.equalsIgnoreCase(creditEntryResponse.getCreditReqType()) && credit.getVehicleDetails() != null) {
                        FuelCreditDetailResponse fuel = new FuelCreditDetailResponse();
                        fuel.setFuelType(credit.getVehicleDetails().getFuelType().name());
                        fuel.setFuelQuantity(credit.getVehicleDetails().getGivenLitres());
                        fuel.setAmount(credit.getVehicleDetails().getAmount());
                        creditEntryResponse.setFuelDetails(List.of(fuel));
                    }

                    if (EfuelConstants.NON_FUEL.equalsIgnoreCase(creditEntryResponse.getCreditReqType()) && credit.getProductDetails() != null) {
                        ProductDetailResponse product = new ProductDetailResponse();
                        product.setProductCategory(credit.getProductDetails().getProductCategory());
                        product.setProductName(credit.getProductDetails().getProductName());
                        product.setProductType(credit.getProductDetails().getProductType());
                        product.setGivenQuantity(credit.getProductDetails().getGivenQuantity());
                        product.setPrice(credit.getProductDetails().getPrice());
                        creditEntryResponse.setProductDetails(List.of(product));
                    }

                    creditResponse.add(creditEntryResponse);
                }

                monthDto.setCredits(creditResponse);
                result.add(monthDto);
            }

            return Map.of(EfuelConstants.MESSAGE, "Given credit data", "data", result, EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);

        } catch (Exception e) {
            log.error("Error on getting credit details: {}", e.getMessage(), e);
            throw e;
        }
    }


    public byte[] generateFuelAndNonFuelCreditExcel(Integer petrolPumpId, String startDate, String endDate) {
        if (petrolPumpId == null || petrolPumpId <= 0) {
            throw new IllegalArgumentException("Invalid petrol pump ID");
        }

        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("dd-MM-yyyy");
        LocalDateTime start;
        LocalDateTime end;

        try {
            start = LocalDate.parse(startDate, formatter).atStartOfDay();
            end = LocalDate.parse(endDate, formatter).atTime(23, 59, 59);
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("Dates must be in dd-MM-yyyy format");
        }

        List<CreditDetails> allCredits = creditRepository.findByPetrolPumpIdAndStatusAndCreatedDateBetween(
                petrolPumpId, EfuelConstants.APPROVED, Timestamp.valueOf(start), Timestamp.valueOf(end));



        List<CreditDetails> fuelCredits = allCredits.stream()
                .filter(c -> c.getCreditRequestType() == CreditRequestType.FUEL)
                .toList();

        List<CreditDetails> nonFuelCredits = allCredits.stream()
                .filter(c -> c.getCreditRequestType() == CreditRequestType.NON_FUEL)
                .toList();

        if (CollectionUtils.isEmpty(allCredits)) {
            throw new RuntimeException(EfuelConstants.NO_CREDIT_DATA_FOUND_FOR_THE_GIVEN_DATE_RANGE);
        }

        try (Workbook workbook = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet fuelSheet = workbook.createSheet("Fuel Credit");
            Row fuelHeader = fuelSheet.createRow(0);
            fuelHeader.createCell(0).setCellValue("Vehicle Number");
            fuelHeader.createCell(1).setCellValue("Driver Name");
            fuelHeader.createCell(2).setCellValue("Fuel Type");
            fuelHeader.createCell(3).setCellValue("Requested Litres");
            fuelHeader.createCell(4).setCellValue("Approved Litres");
            fuelHeader.createCell(5).setCellValue("Given Litres");
            fuelHeader.createCell(6).setCellValue("Amount");
            fuelHeader.createCell(7).setCellValue("Created Date");

            int rowIdx = 1;
            for (CreditDetails credit : fuelCredits) {
                VehicleDetails vehicle = credit.getVehicleDetails();
                if (vehicle == null) continue;

                Row row = fuelSheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(vehicle.getVehicleNumber());
                row.createCell(1).setCellValue(credit.getDriverName());
                row.createCell(2).setCellValue(vehicle.getFuelType() != null ? vehicle.getFuelType().toString() : "");
                row.createCell(3).setCellValue(vehicle.getRequestedLitres() != null ? vehicle.getRequestedLitres() : 0.0);
                row.createCell(4).setCellValue(vehicle.getApprovedLitres() != null ? vehicle.getApprovedLitres() : 0.0);
                row.createCell(5).setCellValue(vehicle.getGivenLitres() != null ? vehicle.getGivenLitres() : 0.0);
                row.createCell(6).setCellValue(vehicle.getAmount() != null ? vehicle.getAmount() : 0.0);
                row.createCell(7).setCellValue(
                        credit.getCreatedDate() != null ? formatter.format(credit.getCreatedDate().atZone(ZoneId.systemDefault()).toLocalDate()) : ""
                );
            }

            // Non-Fuel Credit Sheet
            Sheet nonFuelSheet = workbook.createSheet("Non-Fuel Credit");
            Row nonFuelHeader = nonFuelSheet.createRow(0);
            nonFuelHeader.createCell(0).setCellValue("Product Name");
            nonFuelHeader.createCell(1).setCellValue("Recipient Name");
            nonFuelHeader.createCell(2).setCellValue("Quantity");
            nonFuelHeader.createCell(3).setCellValue("Price");
            nonFuelHeader.createCell(4).setCellValue("Amount");
            nonFuelHeader.createCell(5).setCellValue("Created Date");

            rowIdx = 1;
            for (CreditDetails credit : nonFuelCredits) {
                ProductDetails product = credit.getProductDetails();
                if (product == null) continue;

                Row row = nonFuelSheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(product.getProductName());
                row.createCell(1).setCellValue(credit.getRecipientName());
                row.createCell(2).setCellValue(product.getGivenQuantity() != null ? product.getGivenQuantity() : 0.0);
                row.createCell(3).setCellValue(product.getPrice() != null ? product.getPrice() : 0.0);
                row.createCell(4).setCellValue(credit.getCreditAmount() != null ? credit.getCreditAmount() : 0.0);
                row.createCell(5).setCellValue(
                        credit.getCreatedDate() != null ? formatter.format(credit.getCreatedDate().atZone(ZoneId.systemDefault()).toLocalDate()) : ""
                );
            }

            workbook.write(out);
            return out.toByteArray();
        } catch (IOException e) {
            throw new RuntimeException("Failed to generate credit Excel report", e);
        }
    }

    @Override
    public List<AdvanceSalaryResponse> getApprovedAdvanceSalaryList(Integer userId, Integer petrolPumpId) {
        if (userId == null || petrolPumpId == null) {
            throw new IllegalArgumentException("Both userId and petrolPumpId must be provided.");
        }

        List<AdvanceSalary> approvedSalaries = advanceSalaryRepository
                .findByUserIdAndPetrolPumpIdAndStatus(userId, petrolPumpId, EfuelConstants.APPROVED);

        return approvedSalaries.stream()
                .map(this::mapToAdvanceSalaryResponse)
                .collect(Collectors.toList());
    }



}