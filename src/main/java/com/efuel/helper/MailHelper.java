package com.efuel.helper;

import com.efuel.constants.EfuelConstants;
import com.efuel.model.User;
import com.efuel.repository.UserRepository;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.MailException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.Random;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Service
@RequiredArgsConstructor
public class MailHelper {


    @Value("${mail.template.reset-password-otp}")
    private String otpHtmlTemplate;

    private final JavaMailSender mailSender;

    private final UserRepository userRepository;

    @Value("${spring.mail.username}")
    private String fromEmail;
    private static final String EMAIL_REGEX = "^[a-zA-Z0-9_+&-]+(?:\\.[a-zA-Z0-9_+&-]+)*@(?:[a-zA-Z0-9-]+\\.)+[a-zA-Z]{2,7}$";
    private static final Pattern pattern = Pattern.compile(EMAIL_REGEX);

    public static boolean isValidEmail(String email) {
        if (email == null) {
            return false;
        }
        Matcher matcher = pattern.matcher(email);
        return matcher.matches();
    }

    public static Integer getSixDigitRandomNumber() {
        Random random = new Random();
        Integer randomNumber = 1000 + random.nextInt(9000); // Generates a random 4-digit number
        return randomNumber;
    }

//    @Async
//    public Boolean sendEmailForOtp(String toEmail, String subject, String body) {
//        if (isValidEmail(toEmail)) {
//            try {
//                SimpleMailMessage message = new SimpleMailMessage();
//                message.setFrom(fromEmail);
//                message.setTo(toEmail);
//                message.setText(body);
//                message.setSubject(subject);
//                mailSender.send(message);
//                System.err.println("mail send");
//                return true;
//            } catch (Exception e) {
//                return false;
//            }
//        } else {
//            return false;
//        }
//    }

    @Async
    public Boolean sendEmailForOtp(String toEmail, String name, String otp, String subject) {
        if (isValidEmail(toEmail)) {
            try {
                MimeMessage mimeMessage = mailSender.createMimeMessage();
                MimeMessageHelper helper = new MimeMessageHelper(mimeMessage, true, "UTF-8");
                helper.setFrom(fromEmail);
                helper.setTo(toEmail);
                helper.setSubject(subject);

                String body = otpHtmlTemplate
                        .replace("{name}", name)
                        .replace("{otp}", otp);

                helper.setText(body, true); // Enable HTML
                mailSender.send(mimeMessage);
                return true;
            } catch (Exception e) {
                e.printStackTrace();
                return false;
            }
        } else {
            return false;
        }
    }


    @Async
    public void sendEmail(String toEmail, String body, String subject) {
        if (isValidEmail(toEmail)){
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom(fromEmail);
            message.setTo(toEmail);
            message.setSubject(subject);
            message.setText(body);

            // Send the email asynchronously
            mailSender.send(message);
        }

    }
}
