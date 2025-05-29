package com.efuel.service;

import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.response.*;
import lombok.Setter;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.util.List;

@Service
public interface ExpenseService {
    void saveDGFuelling(DGFuelingInput dgFuellingInput, MultipartFile receiptImage, MultipartFile fillingVideo);

    List<MonthlyDGFuelingResponse> getAllDGFuelings(Integer petrolPumpId);

    void saveOtherExpenses(AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception;

    List<MonthlyOtherExpenseResponse> getOtherExpenseList(Integer petrolPumpId);

    MediaExpenseResponse getMediaExpense(Integer expenseId, Integer petrolPumpId) throws Exception;

    void deleteExpenseById(Integer expenseId);

    void updateDGFuelling(Integer expenseId, DGFuelingInput dgFuellingInput, MultipartFile receiptImage, MultipartFile fillingVideo) throws Exception;

    ExpenseDetailsResponse getExpenseDetails(Integer expenseId, Integer petrolPumpId);

    void updateOtherExpenses(Integer expenseId, AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage) throws Exception;


    byte[] exportExpenseDetailsToExcel(Integer petrolPumpId, String startDate, String endDate);

    public byte[] exportExpenseDetailsToPdf(Integer petrolPumpId, String startDate, String endDate);
}
