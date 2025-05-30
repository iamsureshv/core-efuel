package com.efuel.security;

import com.efuel.input.NotificationInput;
import lombok.Setter;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public interface PushNotificationService {
    public void sendPushNotificationToMultipleDevices(NotificationInput input,
                                                      List<String> deviceIdList);
}
