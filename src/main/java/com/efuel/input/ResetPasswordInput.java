package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ResetPasswordInput {

    private String emailId;

    private Integer userId;

    private String mobileNumber;

    private String newPassword;

    private String confirmNewPassword;
}
