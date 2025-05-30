package com.efuel.serviceimpl;

import com.efuel.input.NotificationInput;
import com.efuel.security.PushNotificationService;
import com.google.api.client.util.Value;
import com.google.firebase.messaging.BatchResponse;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.MulticastMessage;
import lombok.extern.slf4j.Slf4j;
import org.junit.platform.commons.logging.Logger;
import org.junit.platform.commons.logging.LoggerFactory;

import javax.management.Notification;
import java.util.List;
import java.util.Map;

@Slf4j
public class PushNotificationServiceImpl implements PushNotificationService {

    @Value("${app.firebase-configuration-file}")
    private String fireBaseConfigPath;

    @Override
    public void sendPushNotificationToMultipleDevices(NotificationInput input, List<String> deviceIdList) {

//        try {
//            Notification notification = Notification.builder().setTitle(input.getTitle()).setBody(input.getBody()).build();
//
//            Map<String, String> data = input.getData();
//            MulticastMessage.Builder messageBuilder = MulticastMessage.builder().setNotification(notification)
//                    .addAllTokens(deviceIdList);
//
//            MulticastMessage message = messageBuilder.build();
//            BatchResponse response = FirebaseMessaging.getInstance().sendMulticast(message);
//
//            log.info("Push notification sent to {} devices", deviceIdList.size());
//        } catch (Exception e) {
//            log.error("Error sending push notification: {}", e.getMessage(), e);
//        }
    }
//

}
