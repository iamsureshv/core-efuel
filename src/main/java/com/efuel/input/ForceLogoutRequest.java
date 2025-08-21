package com.efuel.input;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ForceLogoutRequest {
    private Integer userId;
    private String deviceId;
}
