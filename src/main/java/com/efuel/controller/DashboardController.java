package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.response.CreditAndPaymentResponse;
import com.efuel.response.FuelSalesAndPurchaseResponse;
import com.efuel.response.NonFuelSalesAndPurchaseResponse;
import com.efuel.service.DashboardService;
import com.efuel.serviceimpl.DashboardServiceNew;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Collections;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequiredArgsConstructor
@RequestMapping("efuel/dashboard")
@Slf4j
public class DashboardController {

    private final DashboardService dashboardService;

    @GetMapping("/salesandpurchasefuel")
    public ResponseEntity<?> getFuelSalesAndPurchaseDashboard(
            @RequestParam Integer petrolPumpId,
            @RequestParam(required = false) String fuelType,
            @RequestParam(required = false) String month,
            @RequestParam(required = false) String year
    ) {
        FuelSalesAndPurchaseResponse response = dashboardService.getFuelSalesAndPurchase(
                petrolPumpId, fuelType, month, year);
        return ResponseEntity.ok(response);
    }



    @GetMapping("/salesandpurchasenonfuel")
    public ResponseEntity<?> getNonFuelSalesAndPurchaseDashboard(
            @RequestParam Integer petrolPumpId,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String month,
            @RequestParam(required = false) String year
    ) {
        NonFuelSalesAndPurchaseResponse response =
                dashboardService.getNonFuelSalesAndPurchase(petrolPumpId, productType, month, year);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/creditandpayment")
    public ResponseEntity<?> getCreditAndPaymentDashboard(@RequestParam Integer petrolPumpId,
                                                          @RequestParam(required = false) String month) {
        CreditAndPaymentResponse creditAndPaymentResponse = dashboardService.getCreditAndPayment(petrolPumpId, month);
        return ResponseEntity.ok(creditAndPaymentResponse);
    }


    @GetMapping("/profitlossdashboard")
    public ResponseEntity<?> getProfitLossDashboard(@RequestParam Integer petrolPumpId, @RequestParam(required = false) String year, @RequestParam(required = false) String month) {
        try {
            Map<String, Object> response = dashboardService.getLastSixMonthsProfitLossData(petrolPumpId, year, month);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @Autowired
    private DashboardServiceNew dashboardServiceNew;

    /**
     * API to get Non-Fuel Sales & Purchases summary
     * Example:
     *  GET /efuel/dashboard/salesandpurchasenonfuel?petrolPumpId=53&year=2025&month=September&productCategory=all&productType=all&productName=all
     */
    @GetMapping("/salesandpurchasenonfuelNew")
    public ResponseEntity<?> getNonFuelSalesAndPurchase(
            @RequestParam Integer petrolPumpId,
            @RequestParam int year,
            @RequestParam(defaultValue = "all") String month,
            @RequestParam(defaultValue = "all") String productCategory,
            @RequestParam(defaultValue = "all") String productType,
            @RequestParam(defaultValue = "all") String productName
    ) {
        NonFuelSalesAndPurchaseResponse response = dashboardServiceNew.getNonFuelSalesAndPurchase(
                petrolPumpId, year, month, productCategory, productType, productName
        );
        return ResponseEntity.ok(Map.of(EfuelConstants.MESSAGE,"DashBoard data fetched successfully for Non fuel.",EfuelConstants.NON_FUEL_DASHBOARD,response));
    }

}
