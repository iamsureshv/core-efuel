package com.efuel.model;

import jakarta.persistence.Column;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;

public class CompetitorFuelVolume {


    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

}
