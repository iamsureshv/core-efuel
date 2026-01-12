package com.efuel.response;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PendingFuelApprovalResponse {

    private Integer id;

    private String fuelType;

    private Double oldPrice;

    private Double price;

    private Integer petrolPumpId;

    private String status;

    private String remark;

    private String createdBy;

    private String date;
}
