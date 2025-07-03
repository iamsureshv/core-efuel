package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "non_fuel_products")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@ToString
public class NonFuelProducts {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "product_category")
    private String productCategory;
    @Column(name = "product_name")
    private String productName;
    @Column(name = "product_type")
    private String productType;
    @Column(name = "price")
    private Double price;
}
