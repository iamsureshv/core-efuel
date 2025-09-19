package com.efuel.input;

import lombok.Getter;
import lombok.Setter;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.util.List;

@Getter
@Setter
public class DailySalesInput {
    private Integer userId;
    private Integer id;
    private String date;
    private String  fuelType;
   private Integer petrolPumpId;

   private List<DipInput> dipDetails;

    private List<FuelStockInput> stockDetails;

    private List<NozzleReadingInput> meterReading;

    private List<SalesInput> sales;

    private MultipartFile dailySalesReportImage;
}
