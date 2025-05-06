package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "cso_report")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CSOReport {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "from_date")
    private String fromDate;

    @Column(name = "to_date")
    private String toDate;

    @Column(name = "serial_no")
    private String serialNo;

    @Column(name = "fuel_type")
    private  String fuelType;

    @Column(name = "shortage")
    private Double shortage;


}
