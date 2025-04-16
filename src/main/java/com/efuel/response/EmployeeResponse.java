package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class EmployeeResponse {

    private Integer id;

    private String emailId;

    private String fullName;

    private String mobile;

    private String companyName;

    private String address;

    private String profilePicture;

    private String gender;

    private String status;

    private String role;

}
