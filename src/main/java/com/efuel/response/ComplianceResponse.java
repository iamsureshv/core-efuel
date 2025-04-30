package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class ComplianceResponse {
    private Integer id;
    private String date;
    private List<ImageDto> dailySalesReport;
    private List<ImageDto> densityRegister;
    private ImageDto toiletMaintannce;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ImageDto {
        private String fileName;
        private String image;
    }
}

