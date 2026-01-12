package com.efuel.response;

import com.efuel.model.User;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class UserPetrolPumpIdResponse {
    private User user;
    private String petrolPumpName;
    private Integer petrolPumpId;
    private String subscriptionEndDate;
}
