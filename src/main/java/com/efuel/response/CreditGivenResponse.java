package com.efuel.response;

import com.efuel.model.FuelSale;
import com.efuel.model.NonFuelSale;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditGivenResponse {

    private Integer customerId;
    private String name;
    private Double amount;
    private List<FuelCreditResponse> FUEL;
    private List<NonFuelCreditResponse> Non_Fuel;


    public CreditGivenResponse(Integer customerId, String name, Double amount) {
        this.customerId = customerId;
        this.name = name;
        this.amount = amount;
    }
}
