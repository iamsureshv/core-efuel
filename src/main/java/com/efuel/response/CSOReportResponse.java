package com.efuel.response;

import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class CSOReportResponse {
     private String fromDate;
     private String  toDate;
     private String serialNumber;
     private List<CSODetailResponse> csoDetailResponse;

}
