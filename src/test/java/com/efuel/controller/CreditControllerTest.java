//package com.efuel.controller;
//
//import com.efuel.constants.EfuelConstants;
//import com.efuel.input.CreditApproveInput;
//import com.efuel.input.FuelTypeCreditInput;
//import com.efuel.input.NonFuelTypeInput;
//import com.efuel.input.ProductInput;
//import com.efuel.response.CreditApprovalResponse;
//import com.efuel.security.CustomUserDetailsService;
//import com.efuel.security.JwtFilter;
//import com.efuel.security.JwtUtil;
//import com.efuel.security.SecurityConfig;
//import com.efuel.service.CreditService;
//import com.fasterxml.jackson.databind.ObjectMapper;
//import org.junit.jupiter.api.BeforeEach;
//import org.junit.jupiter.api.Test;
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
//import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
//import org.springframework.boot.test.mock.mockito.MockBean;
//import org.springframework.context.annotation.Import;
//import org.springframework.http.MediaType;
//import org.springframework.test.web.servlet.MockMvc;
//
//import java.util.ArrayList;
//import java.util.HashMap;
//import java.util.List;
//import java.util.Map;
//
//import static org.mockito.Mockito.*;
//import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
//import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
//import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
//
//@WebMvcTest(CreditController.class)
//@AutoConfigureMockMvc(addFilters = false)
//@Import(SecurityConfig.class)
//class CreditControllerTest {
//
//    @Autowired
//    private MockMvc mockMvc;
//
//    @MockBean
//    private JwtUtil jwtUtil;
//
//    @MockBean
//    private JwtFilter jwtFilter;
//
//    @MockBean
//    private CustomUserDetailsService customUserDetailsService;
//
//
//    @MockBean
//    private CreditService creditService;
//
//    private  ObjectMapper objectMapper;
//
//    @BeforeEach
//    void setup() {
//        objectMapper = new ObjectMapper();
//    }
//
//    @Test
//    void testInitiateCreditForFuel_Success() throws Exception {
//        FuelTypeCreditInput input = new FuelTypeCreditInput();
//        input.setFuelType("Petrol");
//        input.setFillType("Full");
//        input.setPrice(100.0);
//        input.setRequestedLiters(10.0);
//        input.setRecipientName("Manager");
//        input.setCreditId(1);
//        input.setDriverFullName("Ravi Kumar");
//        input.setVehicleNumber("KA01AB1234");
//        input.setCreatedBy("attendant1");
//        input.setPetrolPumpId(2);
//        input.setCustomerId(1001);
//        input.setCreatedByEmailId("attendant1@example.com");
//        input.setTotalAmount(1000.0);
//
//        List<FuelTypeCreditInput> mockRequest = List.of(input);
//
//        when(creditService.initiateCreditForFuel(any())).thenReturn(EfuelConstants.CREDIT_SUCCESSFULL);
//
//        mockMvc.perform(post("/efuel/fuelcredit")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(mockRequest)))
//                .andDo(result -> System.out.println(result.getResponse().getContentAsString()))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$.message").value(EfuelConstants.CREDIT_SUCCESSFULL));
//
//    }
//
//    @Test
//    void testInitiateCreditForNonFuel_Success() throws Exception {
//        ProductInput product = new ProductInput();
//        product.setProductCategory("Lube");
//        product.setProductName("Oil Can");
//        product.setProductType("Engine Oil");
//        product.setUomQuantity(2.0);
//        product.setPrice(500.0);
//
//        NonFuelTypeInput input = new NonFuelTypeInput();
//        input.setDriverFullName("John Doe");
//        input.setVehicleNumber("KA01AB1234");
//        input.setCreatedBy("attendant");
//        input.setCreatedByEmailId("attendant@example.com");
//        input.setCustomerId(1);
//        input.setPetrolPumpId(10);
//        input.setTotalAmount(1000.0);
//        input.setProducts(List.of(product));
//
//        when(creditService.initiateCreditForNonFuel(any()))
//                .thenReturn(EfuelConstants.CREDIT_SUCCESSFULL);
//
//        mockMvc.perform(post("/efuel/nonfuelcredit")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(List.of(input))))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$.message").value(EfuelConstants.CREDIT_SUCCESSFULL));
//    }
//
//    @Test
//    void testGetCreditDetails_Fuel_Success() throws Exception {
//        Map<String, Object> responseMap = new HashMap<>();
//        responseMap.put(EfuelConstants.CUSTOMER_NAME, "ABC Pvt Ltd");
//        responseMap.put(EfuelConstants.CUSTOMER_ID, 1);
//        responseMap.put(EfuelConstants.CREATED_BY, "attendant1");
//        responseMap.put(EfuelConstants.CREATED_BY_EMAILID, "attendant1@example.com");
//        responseMap.put(EfuelConstants.PETROL_PUMP_ID, 1);
//        responseMap.put(EfuelConstants.CREATED_DATE, "17-06-2025 10:30");
//
//        List<Map<String, Object>> vehicleDetails = new ArrayList<>();
//        Map<String, Object> vehicleMap = new HashMap<>();
//        vehicleMap.put(EfuelConstants.VEHICLE_ID, 101);
//        vehicleMap.put(EfuelConstants.FUEL_TYPE, "Petrol");
//        vehicleMap.put(EfuelConstants.FILL_TYPE, "FULL");
//        vehicleMap.put(EfuelConstants.CREDIT_ID, 5001);
//        vehicleMap.put(EfuelConstants.PETROL_PUMP_ID, 1);
//        vehicleMap.put(EfuelConstants.PRICE, 100.0);
//        vehicleMap.put(EfuelConstants.REQUESTED_LITRES, 10.0);
//        vehicleMap.put(EfuelConstants.DRIVER_NAME, "Ravi");
//        vehicleMap.put(EfuelConstants.VEHICLE_NUMBER, "KA01AB1234");
//        vehicleDetails.add(vehicleMap);
//
//        responseMap.put(EfuelConstants.VEHICLE_DETAILS, vehicleDetails);
//
//        when(creditService.getCreditDetailsByUserOrCustomer(any(), any(), any(), any(), any(), any()))
//                .thenReturn(List.of(responseMap));
//
//        mockMvc.perform(get("/efuel/getcreditdetails")
//                        .param("customerId", "1")
//                        .param("creditReqType", "FUEL")
//                        .param("createdDate", "17-06-2025 10:30"))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$[0]." + EfuelConstants.CUSTOMER_ID).value(1))
//                .andExpect(jsonPath("$[0]." + EfuelConstants.VEHICLE_DETAILS + "[0]." + EfuelConstants.FUEL_TYPE).value("Petrol"));
//    }
//
//    @Test
//    void testGetCreditDetails_NonFuel_Success() throws Exception {
//        Map<String, Object> responseMap = new HashMap<>();
//        responseMap.put(EfuelConstants.CUSTOMER_NAME, "XYZ Corp");
//        responseMap.put(EfuelConstants.CUSTOMER_ID, 2002);
//        responseMap.put(EfuelConstants.CREATED_BY, "attendant2");
//        responseMap.put(EfuelConstants.CREATED_BY_EMAILID, "attendant2@example.com");
//        responseMap.put(EfuelConstants.PETROL_PUMP_ID, 2);
//        responseMap.put(EfuelConstants.CREATED_DATE, "17-06-2025 10:30");
//        responseMap.put(EfuelConstants.DRIVER_NAME, "John");
//        responseMap.put(EfuelConstants.VEHICLE_NUMBER, "KA02CD5678");
//
//        List<Map<String, Object>> productDetails = new ArrayList<>();
//        Map<String, Object> productMap = new HashMap<>();
//        productMap.put(EfuelConstants.PRODUCT_CATEGORY, "Lube");
//        productMap.put(EfuelConstants.PRODUCT_NAME, "Oil Can");
//        productMap.put(EfuelConstants.PRODUCT_TYPE, "Engine Oil");
//        productMap.put(EfuelConstants.PRICE, 500.0);
//        productMap.put(EfuelConstants.PETROL_PUMP_ID, 2);
//        productMap.put(EfuelConstants.PRODUCT_ID, 1001);
//        productMap.put(EfuelConstants.CREDIT_ID, 7001);
//        productMap.put(EfuelConstants.REQUESTED_QUANTITY, 2.0);
//        productDetails.add(productMap);
//
//        responseMap.put(EfuelConstants.PRODUCT_DETAILS, productDetails);
//
//        when(creditService.getCreditDetailsByUserOrCustomer(any(), any(), any(), any(), any(), any()))
//                .thenReturn(List.of(responseMap));
//
//        mockMvc.perform(get("/efuel/getcreditdetails")
//                        .param("customerId", "2002")
//                        .param("creditReqType", "NON_FUEL")
//                        .param("createdDate", "17-06-2025 10:30"))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$[0]." + EfuelConstants.CUSTOMER_ID).value(2002))
//                .andExpect(jsonPath("$[0]." + EfuelConstants.PRODUCT_DETAILS + "[0]." + EfuelConstants.PRODUCT_CATEGORY).value("Lube"));
//    }
//
//    @Test
//    void testGetCreditDetails_MissingCustomerId_ShouldReturnBadRequest() throws Exception {
//        when(creditService.getCreditDetailsByUserOrCustomer(any(), isNull(), any(), any(), any(), any()))
//                .thenThrow(new IllegalArgumentException(EfuelConstants.MANDATORY_FIELD));
//
//        mockMvc.perform(get("/efuel/getcreditdetails")
//                        .param("creditReqType", "FUEL"))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.error").value(EfuelConstants.MANDATORY_FIELD));
//    }
//
//    @Test
//    void testApproveCredit_Success_Approved() throws Exception {
//        List<CreditApproveInput> inputList = new ArrayList<>();
//        CreditApproveInput input = new CreditApproveInput();
//        input.setCreditId(5001);
//        input.setApproveLitres(10.0);
//        inputList.add(input);
//        CreditApprovalResponse dummyResponse = new CreditApprovalResponse();
//        dummyResponse.setApprovals(inputList);
//        dummyResponse.setRemarks("Looks good");
//        when(creditService.approveCredit(
//                eq(1), eq(inputList), eq("Looks good"), eq(true), eq(1)))
//                .thenReturn(dummyResponse);
//
//        mockMvc.perform(put("/efuel/creditapprove")
//                        .param("customerId", "1")
//                        .param("remarks", "Looks good")
//                        .param("approve", "true")
//                        .param("approverId", "3001")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(inputList)))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$." + EfuelConstants.MESSAGE).value(EfuelConstants.CREDIT_APPROVED));
//    }
//
//
//    @Test
//    void testApproveCredit_Success_Rejected() throws Exception {
//        List<CreditApproveInput> inputList = new ArrayList<>();
//        CreditApproveInput input = new CreditApproveInput();
//        input.setCreditId(5);
//        input.setApproveQuantity(2.0);
//        inputList.add(input);
//
//        CreditApprovalResponse dummyResponse = new CreditApprovalResponse();
//        dummyResponse.setApprovals(inputList);
//        dummyResponse.setRemarks("Looks good");
//
//        when(creditService.approveCredit(
//                eq(2001), eq(inputList), eq("Invalid document"), eq(false), eq(3002)
//        )).thenReturn(dummyResponse);
//        mockMvc.perform(put("/efuel/creditapprove")
//                        .param("customerId", "2")
//                        .param("remarks", "Invalid document")
//                        .param("approve", "false")
//                        .param("approverId", "1")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(inputList)))
//                .andExpect(status().isOk())
//                .andExpect(jsonPath("$." + EfuelConstants.MESSAGE).value(EfuelConstants.CREDIT_REJECTED));
//    }
//
//    @Test
//    void testApproveCredit_RejectionWithoutRemarks_ShouldReturnBadRequest() throws Exception {
//        List<CreditApproveInput> inputList = new ArrayList<>();
//        CreditApproveInput input = new CreditApproveInput();
//        input.setCreditId(5002);
//        input.setApproveQuantity(5.2);
//        inputList.add(input);
//
//
//        when(creditService.approveCredit(
//                eq(1002), eq(inputList), eq(null), eq(false), eq(3003)))
//                .thenThrow(new RuntimeException("Remarks are mandatory for rejection."));
//
//        mockMvc.perform(put("/efuel/creditapprove")
//                        .param("customerId", "1002")
//                        .param("approve", "false")
//                        .param("approverId", "3003")
//                        .contentType(MediaType.APPLICATION_JSON)
//                        .content(objectMapper.writeValueAsString(inputList)))
//                .andExpect(status().isBadRequest())
//                .andExpect(jsonPath("$.message").value("Remarks are mandatory for rejection."));
//    }
//
//
//
//}
