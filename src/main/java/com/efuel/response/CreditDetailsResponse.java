package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditDetailsResponse extends CreditResponse {
    private String customerName;
    private Integer creditId;
    private String createdBy;
    private LocalDateTime createdDate;
    private Double amount;
    private String driverFullName;
    private String vehicleNumber;
    private String creditType;
    @JsonInclude(JsonInclude.Include.NON_EMPTY)
    private List<VehicleDetailResponse> vehicleDetails = new ArrayList<>();
    @JsonInclude(JsonInclude.Include.NON_EMPTY)
    private List<ProductDetailResponse> productDetails = new ArrayList<>();
}
