package com.efuel.input;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonIgnoreProperties(ignoreUnknown = true)
public class CustomerVehicleInput {

    private Integer id;
    private String name;
    private String companyName;
    private String phoneNumber;
    private String address;
    private Integer petrolPumpId;
    private MultipartFile identityProofFile;
    private MultipartFile blankChequeFile;
    private String status;
    private List<VehicleInput> vehicles;
    private Double creditLimitAmount;
    private Double dueAmount;
    private String repaymentTerms;
    private Double interestRate;
    private String creditStartDate;
    private String creditEndDate;
}
