package com.efuel;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.security.servlet.UserDetailsServiceAutoConfiguration;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.time.LocalDateTime;

@SpringBootApplication(exclude = {UserDetailsServiceAutoConfiguration.class })
//@EnableAutoConfiguration(exclude={DataSourceAutoConfiguration.class})
public class SpringBootEfuelApp {

	public static void main(String[] args) {
		SpringApplication.run(SpringBootEfuelApp.class, args);
		System.out.println("Started EFUEL application!!!");
		System.out.println(LocalDateTime.now().withNano(0).withSecond(0));
		System.out.println(LocalDateTime.now().getDayOfWeek());

//		String filePath = "C://Efuel_Postman//debug.txt";
//
//		try (BufferedReader reader = new BufferedReader(new FileReader(filePath))) {
//			String line;
//			while ((line = reader.readLine()) != null) {
//				System.out.println(line);
//			}
//		} catch (IOException e) {
//			e.printStackTrace();
//		}
	}
}