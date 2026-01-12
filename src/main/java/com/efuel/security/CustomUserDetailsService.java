package com.efuel.security;

import java.util.List;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import com.efuel.model.User;
import com.efuel.repository.UserRepository;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

	private final UserRepository userRepository;

	@Override
	public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
		String normalizedUsername = (username != null && username.contains("@"))
				? username.toLowerCase()
				: username;
		User user = userRepository.findByEmailIdIgnoreCaseOrMobile(normalizedUsername, normalizedUsername)
				.filter(u -> u.getStatus().equalsIgnoreCase("active"))
				.orElseThrow(() -> new UsernameNotFoundException("Active user not found"));

		return new org.springframework.security.core.userdetails.User(
				user.getEmailId() != null ? user.getEmailId().toLowerCase() : user.getMobile(),
				user.getPassword(),
				List.of(new SimpleGrantedAuthority(user.getRole().getRoleName().name())));
	}




}
