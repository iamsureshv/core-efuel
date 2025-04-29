package com.efuel.service;

import com.efuel.input.AddOtherExpensesInput;
import com.efuel.input.DGFuelingInput;
import com.efuel.response.DGFuelingResponse;
import com.efuel.response.MediaExpenseResponse;
import com.efuel.response.MonthlyDGFuelingResponse;
import com.efuel.response.MonthlyOtherExpenseResponse;
import lombok.Setter;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@Service
public interface ExpenseService {
    void saveDGFuelling(DGFuelingInput dgFuellingInput, MultipartFile receiptImage, MultipartFile fillingVideo);

    List<MonthlyDGFuelingResponse> getAllDGFuelings();

    void saveOtherExpenses(AddOtherExpensesInput otherExpensesInput, List<MultipartFile> billImage);

    List<MonthlyOtherExpenseResponse> getOtherExpenseList();

    MediaExpenseResponse getMediaExpense(Integer expenseId, Integer petrolPumpId);
}
