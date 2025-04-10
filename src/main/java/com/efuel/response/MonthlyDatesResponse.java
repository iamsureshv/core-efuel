package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
public class MonthlyDatesResponse {
    private String month;
    private List<DateResponse> date_list;
}
