package com.efuel.controller;

import com.efuel.constants.EfuelConstants;
import com.efuel.input.CompetitorInput;
import com.efuel.input.FuelPurchaseVolumeInput;
import com.efuel.service.CompetitorService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Collections;
import java.util.List;
import java.util.Map;

@Slf4j
@RestController
@RequestMapping("efuel/competitor")
@RequiredArgsConstructor
public class CompetitorController {

    private final CompetitorService competitorService;


    /*
       This api for add CompetitorDetails  details of a petrol pump
   */
    @PostMapping("/addcompetitor")
    public ResponseEntity<?> addCompetitorDetails(@RequestBody CompetitorInput competitorInput){
        try {
            Map<String, Object> response = competitorService.addCompetitor(competitorInput);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

    /*
         This api for get Competitor names details of a petrol pump
    */
    @GetMapping("/getcompetitornames")
    public ResponseEntity<?> getCompetitorNames(@RequestParam Integer petrolPumpId){
        try {
            Map<String, Object> response = competitorService.getAllCompetitor(petrolPumpId);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
         This api for get Competitor performance details of a petrol pump
    */
    @GetMapping("/getcompetitorperformance")
    public ResponseEntity<?> getCompetitorPerformance(@RequestParam Integer petrolPumpId, @RequestParam String primaryCompetitorName, @RequestParam String secondaryCompetitorName){
        try {
            Map<String, Object> response = competitorService.getPerformance(petrolPumpId, primaryCompetitorName, secondaryCompetitorName);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
         This api for get Competitor fuel purchase volume details of a petrol pump
    */
    @GetMapping("/getcompetitorfuelpurchasevolume")
    public ResponseEntity<?> getCompetitorFuelPurchaseVolume(@RequestParam Integer petrolPumpId, @RequestParam String competitorName, @RequestParam String monthYear){
        try {
            Map<String, Object> response = competitorService.getCompetitorFuelPurchaseVolume(petrolPumpId, competitorName, monthYear);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }



    /*
         This api for delete Competitor details of a petrol pump
    */
    @DeleteMapping("/removecompetitor")
    public ResponseEntity<?> removeCompetitor(@RequestBody List<String> competitorName){
        try {
            Map<String, Object> response = competitorService.removeCompetitor(competitorName);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }


    /*
       This api for edit CompetitorDetails  details of a petrol pump
   */
    @PutMapping("/editcompetitor")
    public ResponseEntity<?> editCompetitorDetails(@RequestBody List<FuelPurchaseVolumeInput> fuelPurchaseVolumeInputs){
        try {
            Map<String, Object> response = competitorService.editCompetitor(fuelPurchaseVolumeInputs);
            return ResponseEntity.ok(response);
        }catch (RuntimeException e){
            log.info(e.getMessage());
            if (e.getMessage().equalsIgnoreCase(EfuelConstants.NEED_ALL_DETAILS)){
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
            else {
                return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Collections.singletonMap(EfuelConstants.MESSAGE, e.getMessage()));
            }
        }
    }

}
