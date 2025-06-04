package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NotificationResponse {
    private Integer notificationId;
    private String title;
    private String subject;
    private String status;
    private Boolean isRead;
    private String createdTime;
}
