package com.efuel.input;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class FuelPurchaseInput {
    private Integer purchaseId;
    private String invoicePdf;
    private String vendorName;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy")
    private String invoiceDate;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy")
    private String deliveryDate;
    private String invoiceNo;
    private Double invoiceAmount;
    private Double roundOff;
    private Integer petrolPumpId;
    private List<FuelTypeInput> fuelTypes;
}
