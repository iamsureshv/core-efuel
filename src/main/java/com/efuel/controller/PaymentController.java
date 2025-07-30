package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.PaymentInput;
import com.efuel.service.PaymentService;
import com.efuel.service.TransactionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.Map;

@RestController
@RequestMapping("efuel/payment")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;
    private final TransactionService transactionService;

    @PostMapping("/confirmpaymennt")
    public ResponseEntity<?> confirmPayment(@RequestBody PaymentInput paymentInput){
        try {
            Map<String, Object> response =  paymentService.confirmPayment(paymentInput);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @PutMapping("/updatePayment")
    public ResponseEntity<?> updatePayment(@RequestParam Integer paymentId, @RequestBody PaymentInput paymentInput) {
        try {
            Map<String, Object> response = paymentService.updatePayment(paymentId, paymentInput);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }


    @GetMapping("/getAllTransactiontype")
    public ResponseEntity<?> getAllTransactionType(@RequestParam Integer petrolPumpId){
        try {
            Map<String, Object> response =  transactionService.getAllTransactionTypeAcceptByPetrolPump(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    @GetMapping("/getallrecivedpayment")
    public ResponseEntity<?> getAllReceivedPayment(@RequestParam Integer petrolPumpId, @RequestParam Integer customerId){
        try {
            Map<String, Object> response =  paymentService.getAllPaymentReceived(petrolPumpId, customerId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @DeleteMapping("/deletePayment")
    public ResponseEntity<?> deletePayment(@RequestParam Integer paymentId) {
        try {
            Map<String, Object> response = paymentService.deletePayment(paymentId);
            return ResponseEntity.ok(response);
        } catch (RuntimeException e) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
        }
    }

    @GetMapping("/getallpendingcreditpayment")
    public ResponseEntity<?> getAllPendingCreditPayment(@RequestParam Integer petrolPumpId){
        try {
            Map<String, Object> response =  paymentService.getAllPendingCreditPaymentDetails(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    @PostMapping("/approveorrejectpayment")
    public ResponseEntity<?> approveOrRejectConfirmPayment(@RequestParam Integer paymentId, @RequestParam String status, @RequestParam(required = false) String remark){
        try {
            Map<String, Object> response =  paymentService.approvedOrRejectCreditPayment(paymentId, status, remark);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.PAYMENT_NOT_FOUND)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            } else if (e.getMessage().equalsIgnoreCase(EfuelConstants.PLEASE_PROVIDE_REMARK)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }else if (e.getMessage().equalsIgnoreCase(EfuelConstants.PLEASE_PROVIDE_VALID_ACTION)) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


}
