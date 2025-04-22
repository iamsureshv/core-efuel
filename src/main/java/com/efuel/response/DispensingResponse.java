package com.efuel.response;

import lombok.*;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class DispensingResponse {

    private String unitSerialNo;
    private List<NozzleResponse> nozzles;

    @Getter
    @Setter
    @AllArgsConstructor
    @NoArgsConstructor
    @Builder
    public static class NozzleResponse {
        private Integer id;
        private Integer nozzleNumber;
        private String fuelType;
        private Double openingNozzle;
        private Double closingNozzle;
        private Double saleVolume;

    }
}

