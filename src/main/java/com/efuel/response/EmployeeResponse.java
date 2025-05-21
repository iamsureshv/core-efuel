package com.efuel.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;
import org.mockito.internal.matchers.NotNull;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
@JsonInclude(JsonInclude.Include.NON_NULL)
public class EmployeeResponse {

    private Integer id;

    private String fullName;

    private String profilePicture;

    private String designation;

    private String primaryContact;

    private String secondaryContact;

    private String bloodGroup;

    private String dateOfJoining;

    private String base64Image;

    private String shiftStatus;

    private PanResponse panResponse;

    private AadharResponse aadharResponse;

    private PoliceVerificationResponse policeVerificationResponse;

    private BankPassbookResponse bankPassbookResponse;

}
