package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "product_details_table")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@ToString
public class ProductsDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "product_category")
    private String productCategory;

    @Column(name = "product_type")
    private String productType;

    @Column(name = "product_name")
    private String productName;

    @Column(name = "qty")
    private String quantity;

    @Column(name = "price")
    private Double price;

    @Column(name = "price_per_unit")
    private Double pricePerUnit;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;
}
