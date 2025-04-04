package com.efuel.exceptions;

import java.util.HashMap;

public class EfuelException extends RuntimeException {

    private static final long serialVersionUID = 5716681206288518465L;

    private HashMap<String, String> errorMap;

    // Constructor for single error message
    public EfuelException(String message) {
        super(message);
    }

    // Constructor for multiple errors using errorMap
    public EfuelException(String message, HashMap<String, String> errorMap) {
        super(message);
        this.errorMap = errorMap;
    }

    // Getter for errorMap
    public HashMap<String, String> getErrorMap() {
        return errorMap;
    }

    // Setter for errorMap
    public void setErrorMap(HashMap<String, String> errorMap) {
        this.errorMap = errorMap;
    }

    // Static method to create an exception with a single error message
    public static EfuelException create(String errorKey, String errorMessage) {
        HashMap<String, String> errorMap = new HashMap<>();
        errorMap.put(errorKey, errorMessage);
        return new EfuelException("Validation Error", errorMap);
    }

    // Static method to create an exception with multiple errors
    public static EfuelException create(HashMap<String, String> errorMap) {
        return new EfuelException("Validation Errors", errorMap);
    }

    // Method to dynamically add an error to the existing errorMap
    public void addError(String errorKey, String errorMessage) {
        if (this.errorMap == null) {
            this.errorMap = new HashMap<>();
        }
        this.errorMap.put(errorKey, errorMessage);
    }
}
