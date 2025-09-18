package com.efuel.input;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.web.multipart.MultipartFile;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
//@JsonIgnoreProperties(ignoreUnknown = true)
public class CreditCompleteInput {
    private Integer creditId;
    private Integer productId;
    private Integer vehicleId;
    private Double givenQuantity;
    private Double givenLitres;
    private MultipartFile driverPhoto;
    private MultipartFile receiptPhoto;
    private Double totalAmount;
    private Double requestedQuantity;
    private Double requestedLitres;
}