package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class MultipleImageResponse {
    private String status;   // Add status field
    private String message;
    private List<String> fileNames;

    // Constructor to initialize with status, message, and file names
    public MultipleImageResponse(String status, List<String> fileNames) {
        this.status = status;
        this.fileNames = fileNames;
        this.message = status.equals("SUCCESS") ? "Images uploaded successfully" : "Image upload failed";
    }
}
