package com.efuel.response;

import lombok.*;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class UserResponseDTO {
    private Integer petrolPumpId;   // from petrol_pump_employee
    private Integer userId;         // u.id
    private String userName;        // u.user_name
    private String roleName;        // r.role_name
    private Integer roleId;         // u.role_id
    private String image;
    private String deviceId;
}
