package com.efuel.response;

import com.efuel.input.CreditApproveInput;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditApprovalResponse {
    private Integer customerId;
    private Integer creditId;
    private List<CreditApproveInput> approvals;
    private String remarks;
}
