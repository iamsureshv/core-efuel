package com.efuel.response;

import com.efuel.model.FuelApproval;
import com.efuel.model.Leaves;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CombinedPendingRequestsResponse {
    private List<PendingLeaveResponse> pendingLeaves;
    private List<PendingFuelApprovalResponse> pendingFuelApprovals;
}
