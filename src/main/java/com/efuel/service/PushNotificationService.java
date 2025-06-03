package com.efuel.service;

import com.efuel.input.NotificationInput;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public interface PushNotificationService {
    public void sendPushNotificationToMultipleDevices(NotificationInput input,
                                                      List<String> deviceIdList);

}
