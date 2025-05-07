package com.efuel.response;

import jakarta.persistence.Column;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
public class AuditResponse {

    private Integer id;
    private String date;
    private String auditDocName;
    private String auditRemark;
    private String base64Image;

}
