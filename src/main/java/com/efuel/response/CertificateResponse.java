package com.efuel.response;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CertificateResponse {

    private Integer id;

    private String certificateName;

    private String expireDate;

    private List<ImageDetailsResponse> imageDetails;


}
