//package com.efuel.helper;
//
//import org.springframework.beans.factory.annotation.Value;
//import org.springframework.stereotype.Component;
//import org.springframework.web.client.RestTemplate;
//import java.util.Map;
//
//@Component
//public class SmsSenderHelper {
//
//    @Value("${sms.2factor.apikey}")
//    private String apiKey;
//
//    private final RestTemplate restTemplate = new RestTemplate();
//
//    public String sendOtp(String mobileNumber) {
//        String url = "https://2factor.in/API/V1/" + apiKey + "/SMS/" + mobileNumber + "/AUTOGEN";
//
//        try {
//            Map<String, Object> response = restTemplate.getForObject(url, Map.class);
//            if (response != null && "Success".equalsIgnoreCase((String) response.get("Status"))) {
//                return (String) response.get("Details"); // OTP session ID
//            } else {
//                throw new RuntimeException("Failed to send OTP: " + response);
//            }
//        } catch (Exception e) {
//            throw new RuntimeException("Error while sending OTP: " + e.getMessage());
//        }
//    }
//}
