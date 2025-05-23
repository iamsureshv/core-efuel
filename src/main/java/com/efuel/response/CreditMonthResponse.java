package com.efuel.response;

import lombok.Data;

import java.util.List;

@Data
public class CreditMonthResponse {
    private String month;
    private List<CreditEntryResponse> credits;
}
