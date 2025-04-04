//package com.efuel.security;
//
//import java.nio.charset.StandardCharsets;
//import java.util.Date;
//
//import org.apache.commons.codec.binary.Base64;
//import org.json.JSONException;
//import org.json.JSONObject;
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.beans.factory.annotation.Value;
//import org.springframework.security.core.Authentication;
//import org.springframework.stereotype.Component;
//import org.springframework.util.StringUtils;
//
//import com.efuel.exceptions.NoAccessException;
//import com.efuel.model.CustomUserBean;
//import com.efuel.model.User;
//import com.efuel.model.UserToken;
//import com.efuel.repository.UserRepository;
//import com.efuel.repository.UserTokenRepository;
//
//import io.jsonwebtoken.Claims;
//import io.jsonwebtoken.ExpiredJwtException;
//import io.jsonwebtoken.Jws;
//import io.jsonwebtoken.Jwts;
//import io.jsonwebtoken.MalformedJwtException;
//import io.jsonwebtoken.SignatureAlgorithm;
//import io.jsonwebtoken.SignatureException;
//import io.jsonwebtoken.UnsupportedJwtException;
//import jakarta.servlet.http.HttpServletRequest;
//
//@Component
//public class JwtTokenUtil {
//	@Value("${jwttoken.secret}")
//	private String jwtTokenSecret;
//	@Value("${jwttoken.expiration}")
//	private long jwtTokenExpiration;
//	@Autowired
//	SecurityConfig config;
//	@Autowired
//	private UserRepository userRepository;
//	@Autowired
//	private UserTokenRepository tokenRepository;
//
//	public String generateJwtToken(Authentication authentication) {
//		CustomUserBean userPrincipal = (CustomUserBean) authentication.getPrincipal();
//		return Jwts.builder().setSubject(userPrincipal.getEmail()).setIssuedAt(new Date(System.currentTimeMillis()))
//				.setExpiration(new Date(System.currentTimeMillis() + jwtTokenExpiration))
//				.signWith(SignatureAlgorithm.HS512, jwtTokenSecret).compact();
//	}
//
//	public boolean validateJwtToken(String token) throws NoAccessException {
//		try {
//			validateTokenExpiry(token);
//			Jwts.parser().setSigningKey(jwtTokenSecret).parseClaimsJws(token);
//			return true;
//		} catch (UnsupportedJwtException exp) {
//			System.out.println("claimsJws argument does not represent Claims JWS" + exp.getMessage());
//		} catch (MalformedJwtException exp) {
//			System.out.println("claimsJws string is not a valid JWS" + exp.getMessage());
//		} catch (SignatureException exp) {
//			System.out.println("claimsJws JWS signature validation failed" + exp.getMessage());
//		} catch (ExpiredJwtException exp) {
//			System.out.println("Claims has an expiration time before the method is invoked" + exp.getMessage());
//		} catch (IllegalArgumentException exp) {
//			System.out.println("claimsJws string is null or empty or only whitespace" + exp.getMessage());
//		}
//		return false;
//	}
//
//	public String getUserNameFromJwtToken(String token) {
//		Claims claims = Jwts.parser().setSigningKey(jwtTokenSecret).parseClaimsJws(token).getBody();
//		return  claims.getSubject();
//
//	}
//
//	public String generateToken(String userNama) {
//		return Jwts.builder().setSubject(userNama).setIssuedAt(new Date())
//				.setExpiration(new Date(System.currentTimeMillis() + jwtTokenExpiration))
//				.signWith(SignatureAlgorithm.HS256, jwtTokenSecret).compact();
//	}
//
//	public boolean isTokenExpired(String token) {
//		try {
//			Jws<Claims> parsedJwt = Jwts.parser().setSigningKey(jwtTokenSecret).parseClaimsJws(token);
//			Claims claims = parsedJwt.getBody();
//			return claims.getExpiration().before(new Date());
//		} catch (Exception e) {
//			e.printStackTrace();
//		}
//		return false;
//	}
//
//	public void validateTokenExpiry(String token) throws NoAccessException {
//
//		String messageStatusValue = "Unauthorized";
//		if (token == null) {
//			throw new NoAccessException(messageStatusValue, "No/Empty token provided");
//		}
//		if (isTokenExpired(token) || (token != null )) {
//			throw new NoAccessException(messageStatusValue, "Session expired please login");
//		}
//	}
//
//	public String extractTokenFromRequest(HttpServletRequest request) {
//		String authorizationHeader = request.getHeader("Authorization");
//		if (StringUtils.hasText(authorizationHeader) && authorizationHeader.startsWith("Bearer ")) {
//			return authorizationHeader.substring(7);
//		}
//		return null;
//	}
//
//	public void isBlackListed(String token) throws NoAccessException, JSONException {
//
//		if (token == null) {
//			throw new NoAccessException("Unauthorized access!", "You are not authorized to view this information.");
//		} else {
//			String email = getUserEmailFromToken(token);
//			User user = userRepository.findByEmailId(email);
//			UserToken userToken = tokenRepository.findByUserId(user.getId());
//			String exactToken = token.replace("Bearer ", "");
//
//			if (!userToken.getToken().equalsIgnoreCase(exactToken)) {
//				throw new NoAccessException("Session Expired!", "Session expired please login");
//			}
//		}
//	}
//
//	public String getUserEmailFromToken(String token) throws JSONException {
//		String[] splitToken = token.split("\\.");
//		String encodedToken = splitToken[1];
//		Base64 url = new Base64(true);
//		String jwtBody = new String(url.decode(encodedToken), StandardCharsets.UTF_8);
//		JSONObject json = new JSONObject(jwtBody);
//		return json.getString("sub");
//	}
//}
