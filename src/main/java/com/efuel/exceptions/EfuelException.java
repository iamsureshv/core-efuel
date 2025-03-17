package com.efuel.exceptions;

import java.util.HashMap;

public class EfuelException extends RuntimeException{

    private static final long serialVersionUID = 5716681206288518465L;

    private HashMap<String, String> errorMap;

    public EfuelException(String message) {
        super(message);
    }

    public EfuelException(String message, HashMap<String, String> errorMap) {
        super(message);
        this.errorMap = errorMap;
    }

    public HashMap<String, String> getErrorMap() {
        return errorMap;
    }

    public void setErrorMap(HashMap<String, String> map) {
        this.errorMap = map;
    }

    // Method to handle the exception and update error map
    public void handleException(String errorType, String errorMessage) {
        if (this.errorMap == null) {
            this.errorMap = new HashMap<>();
        }
        this.errorMap.put(errorType, errorMessage);
    }
}
