package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfileResponse {

    private Integer userId;
    private String fullName;
    private String mobileNo;
    private String companyEmail;
    private String role;
    private String base64Image;
    private String NotificationType;

}
