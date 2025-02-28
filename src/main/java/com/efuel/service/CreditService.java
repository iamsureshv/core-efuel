package com.efuel.service;


import com.efuel.input.FuelTypeCreditInput;
import com.efuel.input.NonFuelTypeInput;

public interface CreditService {

    String initiateCreditForFuel(FuelTypeCreditInput request);

    String initiateCreditForNonFuel(NonFuelTypeInput request);
}
