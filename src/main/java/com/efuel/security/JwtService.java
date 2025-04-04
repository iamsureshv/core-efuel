//package com.efuel.security;
//
//import io.jsonwebtoken.Claims;
//import io.jsonwebtoken.Jwts;
//import io.jsonwebtoken.SignatureAlgorithm;
//import io.jsonwebtoken.io.Decoders;
//import io.jsonwebtoken.security.Keys;
//
//import java.security.Key;
//import java.util.Date;
//import java.util.HashMap;
//import java.util.List;
//import java.util.Map;
//import java.util.function.Function;
//
//import org.springframework.beans.factory.annotation.Value;
//import org.springframework.security.core.userdetails.UserDetails;
//import org.springframework.stereotype.Service;
//
//import com.efuel.model.User;
//
//@Service
//public class JwtService {
//	@Value("${security.jwt.secret-key}")
//	private String secretKey;
//
//	@Value("${security.jwt.expiration-time}")
//	private long jwtExpiration;
//
//	public String extractUsername(String token) {
//		return extractClaim(token, Claims::getSubject);
//	}
//
//	public <T> T extractClaim(String token, Function<Claims, T> claimsResolver) {
//		final Claims claims = extractAllClaims(token);
//		return claimsResolver.apply(claims);
//	}
//
//	public String generateToken(UserDetails userDetails, User userData, List<String> roleNames) {
//		return generateTokenWithDetails(new HashMap<>(), userDetails, userData, roleNames);
//	}
//
//	public String generateTokenWithDetails(Map<String, Object> extraClaims, UserDetails userDetails, User userData,
//			List<String> roleNames) {
//		return buildToken(extraClaims, userDetails, jwtExpiration, userData, roleNames);
//	}
//
//	public long getExpirationTime() {
//		return jwtExpiration;
//	}
//
//	private String buildToken(Map<String, Object> extraClaims, UserDetails userDetails, long expiration, User userData,
//			List<String> roleNames) {
//		return Jwts.builder().setClaims(extraClaims).setSubject(userData.getEmailId())
//				.setAudience(String.join(",", roleNames)).setIssuer(userData.getEmailId())
//				.setIssuedAt(new Date(System.currentTimeMillis()))
//				.setExpiration(new Date(System.currentTimeMillis() + expiration))
//				.signWith(getSignInKey(), SignatureAlgorithm.HS256).compact();
//	}
//
//	public boolean isTokenValid(String token, UserDetails userDetails) {
//		final String username = extractUsername(token);
//		return (username.equals(userDetails.getUsername())) && !isTokenExpired(token);
//	}
//
//	public boolean isTokenExpired(String token) {
//		return extractExpiration(token).before(new Date());
//	}
//
//	private Date extractExpiration(String token) {
//		return extractClaim(token, Claims::getExpiration);
//	}
//
//	private Claims extractAllClaims(String token) {
//		return Jwts.parserBuilder().setSigningKey(getSignInKey()).build().parseClaimsJws(token).getBody();
//	}
//
//	private Key getSignInKey() {
//		byte[] keyBytes = Decoders.BASE64.decode(secretKey);
//		return Keys.hmacShaKeyFor(keyBytes);
//	}
//
//}