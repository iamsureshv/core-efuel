package com.efuel.model;

import jakarta.persistence.Column;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;

public class CompetitorFuelVolume {


    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "month")
    private String month;
    @Column(name = "fuel")
    private String fuel;
    @Column(name = "total_purchase_volume")
    private String totalPurchaseVolume;


}
