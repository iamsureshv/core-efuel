package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_non_Fuel_Stock")
@NoArgsConstructor
@AllArgsConstructor
@Getter
@Setter
public class PetrolPumpNonFuelStock {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "product_category")
    private  String productCategory;

    @Column(name = "product_type")
    private String productType;

}
