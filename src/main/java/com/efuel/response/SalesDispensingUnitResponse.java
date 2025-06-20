package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@JsonInclude(JsonInclude.Include.NON_NULL)
public class SalesDispensingUnitResponse {
    private List<DispensingUnitSalesDetailResponse> dispensingUnitSalesDetailResponses;
    private List<ClosingVolumeResponse> closingVolumeResponses;

}
