package com.efuel.service;

import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.response.*;
import lombok.Setter;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.util.List;
import java.util.Map;

@Service
public interface ExpenseService {


    void saveDGFuelling(DGFuelingInput dgFuellingInput, MultipartFile receiptImage);

    List<MonthlyDGFuelingResponse> getAllDGFuelings(Integer petrolPumpId);

    void saveOtherExpenses(AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception;

    List<MonthlyOtherExpenseResponse> getOtherExpenseList(Integer petrolPumpId);

    MediaExpenseResponse getMediaExpense(Integer expenseId, Integer petrolPumpId) throws Exception;

    Map<String, Object> deleteExpenseById(Integer expenseId, Integer roleId);

    void updateDGFuelling(Integer expenseId, DGFuelingInput dgFuellingInput, MultipartFile receiptImage) throws Exception;

    ExpenseDetailsResponse getExpenseDetails(Integer expenseId, Integer petrolPumpId);

    void updateOtherExpenses(Integer expenseId, AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception;

    byte[] exportExpenseDetailsToExcel(Integer petrolPumpId, String startDate, String endDate);

    byte[] exportExpenseDetailsToPdf(Integer petrolPumpId, String startDate, String endDate);

    Map<String, Object> getAllPendingExpenseDetails(Integer petrolPumpId);

    Map<String, Object> approveOrRejectExpenseDetails(Integer expenseId, String action,Integer approverId, String rejectionReason) throws Exception;

    String excelUploadExpense(MultipartFile file, Integer petrolPumpId);
}
