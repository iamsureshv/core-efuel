package com.efuel.input;

import lombok.*;

import java.util.Map;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class NotificationInput {
    private String title;
    private String body;
    private Map<String, String> data;
}
