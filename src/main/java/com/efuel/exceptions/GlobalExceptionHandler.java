package com.efuel.exceptions;

import com.efuel.constants.EfuelConstants;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

import java.util.Map;

@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<String> handleMaxSizeException(MaxUploadSizeExceededException ex) {
        return ResponseEntity.badRequest().body("File size exceeds the maximum limit!");
    }

    @ExceptionHandler(DashboardException.class)
    public ResponseEntity<?> handleDashboardException(DashboardException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(EfuelConstants.MESSAGE,"Dashboard Error: " + ex.getMessage()));
    }

    @ExceptionHandler(Exception.class)
    public ResponseEntity<?> handleGenericException(Exception ex) {
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(Map.of(EfuelConstants.MESSAGE,"Dashboard Error: " + ex.getMessage()));
    }
}
