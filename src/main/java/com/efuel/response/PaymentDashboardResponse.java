package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PaymentDashboardResponse {
    private String creditCustomerName;
    private Double paymentAmount;
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd/MM/yyyy")
    private String createdDate;

    public void setCreatedDate(String dateStr) {
        if (dateStr != null && !dateStr.isBlank()) {
            try {
                // Parse from "dd-MM-yyyy HH:mm"
                LocalDate parsedDate = LocalDate.parse(dateStr.split(" ")[0], DateTimeFormatter.ofPattern("dd-MM-yyyy"));
                this.createdDate = parsedDate.format(DateTimeFormatter.ofPattern("dd/MM/yyyy")); // store as dd/MM/yyyy
            } catch (Exception e) {
                this.createdDate = dateStr;
            }
        } else {
            this.createdDate = null;
        }
    }
}
