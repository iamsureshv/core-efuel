package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DispensingUnitResponse {

    private Integer id;

    private String unitSerialNo;

    private String dispensingUnitImage;

    private String  dispensingUnitImageName;

    private List<NozzleResponse> nozzleResponses;

}
