package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "petrol_pump_product_type")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class PetrolPumpProductType {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "products")
    private String products;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

}
