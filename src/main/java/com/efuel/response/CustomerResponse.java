package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CustomerResponse {
    private Integer id;
    private String customerName;
    private String companyName;
    private LocalDate createdDate;
    private String createdBy;
    private String createdByEmailId;
    private String creditReqType;
}
