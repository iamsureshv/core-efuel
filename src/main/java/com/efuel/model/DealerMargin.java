package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "dealer_margin")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class DealerMargin {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "fuel_type")
    private String fuelType;
    @Column(name = "number")
    private Double number;
}
