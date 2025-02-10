package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.AddUserInput;
import com.efuel.model.User;
import com.efuel.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.HashMap;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("efuel/user")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    Map<String, Object> response = new HashMap<>();
    /*
   This API works in the case of adding the details of user
    */
    @PostMapping("/create")
    public ResponseEntity<?> createUser(@RequestBody AddUserInput request) {
        try {
            User user = userService.createUser(request);
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_SUCCESS);
            response.put(EfuelConstants.MESSAGE, "User created successfully with ID: " + user.getId());
            return ResponseEntity.ok(response);
        } catch (IllegalArgumentException e) {
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
            response.put(EfuelConstants.MESSAGE, e.getMessage());
            return ResponseEntity.status(400).body(response);
        } catch (Exception e) {
            log.error("Error creating user", e);
            response.put(EfuelConstants.STATUS, EfuelConstants.STATUS_ERROR);
            response.put(EfuelConstants.MESSAGE, "Error creating user: " + e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

}
