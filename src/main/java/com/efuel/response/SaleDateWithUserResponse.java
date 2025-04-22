package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class SaleDateWithUserResponse {
    private String saleDate;
    private String fullName;
}