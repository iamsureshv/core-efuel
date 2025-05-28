package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.response.CreditAndPaymentResponse;
import com.efuel.response.FuelSalesAndPurchaseResponse;
import com.efuel.response.NonFuelSalesAndPurchaseResponse;
import com.efuel.service.DashboardService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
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
            @RequestParam(required = false) String month
    ) {
        FuelSalesAndPurchaseResponse response = dashboardService.getFuelSalesAndPurchase(petrolPumpId, fuelType, month);
        return ResponseEntity.ok(response);
    }


    @GetMapping("/salesandpurchasenonfuel")
    public ResponseEntity<?> getNonFuelSalesAndPurchaseDashboard(
            @RequestParam Integer petrolPumpId,
            @RequestParam(required = false) String productType,
            @RequestParam(required = false) String month
    ) {
        NonFuelSalesAndPurchaseResponse response = dashboardService.getNonFuelSalesAndPurchase(petrolPumpId, productType, month);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/creditandpayment")
    public ResponseEntity<?> getCreditAndPaymentDashboard(@RequestParam Integer petrolPumpId, @RequestParam String action) {
        if (!"payment".equalsIgnoreCase(action) && !"credit".equalsIgnoreCase(action)) {
            Map<String, String> error = new HashMap<>();
            error.put("error", "Invalid action type. Use 'payment' or 'credit'.");
            return ResponseEntity.badRequest().body(error);
        }

        CreditAndPaymentResponse creditAndPaymentResponse = dashboardService.getCreditAndPayment(petrolPumpId, action);
        return ResponseEntity.ok(creditAndPaymentResponse);
    }

    @GetMapping("/profitlossdashboard")
    public ResponseEntity<?> getProfitLossDashboard(@RequestParam Integer petrolPumpId) {
        try {
            Map<String, Object> response = dashboardService.getLastSixMonthsProfitLossData(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


}
