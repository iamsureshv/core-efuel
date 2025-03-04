package com.efuel.service;


import com.efuel.input.CreditApproveInput;
import com.efuel.input.FuelTypeCreditInput;
import com.efuel.input.NonFuelTypeInput;
import com.efuel.response.CreditApprovalResponse;
import com.efuel.response.FuelTypeCreditResponse;
import com.efuel.response.NonFuelTypeResponse;

import java.util.List;

public interface CreditService {

    String initiateCreditForFuel(FuelTypeCreditInput request);

    String initiateCreditForNonFuel(NonFuelTypeInput request);

    FuelTypeCreditResponse getCreditDetailsForFuel(Integer userId, Integer creditId);

    NonFuelTypeResponse getCreditDetailsForNonFuel(Integer userId, Integer creditId);

    CreditApprovalResponse approveCredit(Integer customerId, Integer creditId, List<CreditApproveInput> approvals, String remarks, boolean approve, Integer approverId);
}
