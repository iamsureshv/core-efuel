package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelSaleApprovalResponse {

    private Integer id;

    private Integer userId;

    private String customerAttendantName;

    private String approvedBy;

    private String approvedDate;

    private String createdDate;

    private String status;
}

