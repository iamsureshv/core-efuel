package com.efuel;

import org.springframework.boot.SpringApplication;
//import org.springframework.boot.autoconfigure.EnableAutoConfiguration;
import org.springframework.boot.autoconfigure.SpringBootApplication;
//import org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration;
import org.springframework.boot.autoconfigure.security.servlet.UserDetailsServiceAutoConfiguration;

import java.time.LocalDateTime;

@SpringBootApplication(exclude = {UserDetailsServiceAutoConfiguration.class })
//@EnableAutoConfiguration(exclude={DataSourceAutoConfiguration.class})
public class SpringBootEfuelApp {

	public static void main(String[] args) {
		SpringApplication.run(SpringBootEfuelApp.class, args);
		System.out.println("Started EFUEL application!!!");
		System.out.println(LocalDateTime.now());
		System.out.println(LocalDateTime.now().getDayOfWeek());
	}
}