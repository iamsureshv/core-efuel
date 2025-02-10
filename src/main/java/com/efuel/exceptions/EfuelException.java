package com.efuel.exceptions;

import java.util.HashMap;

public class EfuelException extends RuntimeException{

    private static final long serialVersionUID = 5716681206288518465L;

    private HashMap<String, String> errorMap;
    public EfuelException(String message)
    {
        super(message);
    }

    public HashMap<String, String> getErrorMap() {
        return errorMap;
    }

    public void setErrorMap(HashMap<String, String> map) {
        this.errorMap = map;
    }
}