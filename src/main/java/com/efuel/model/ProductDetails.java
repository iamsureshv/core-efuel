package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "products")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@BatchSize(size = 1000)
public class ProductDetails {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "product_category")
    private String productCategory;

    @Column(name = "product_type")
    private  String productType;

    @Column(name = "price")
    private Double price;

    @Column(name = "uom_quantity")
    private Double uomQuantity;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "product_name")
    private String productName;

    @Column(name = "approved_quantity")
    private Double approvedQuantity;

    @Column(name = "given_quantity")
    private  Double givenQuantity;

    @Column(name = "sold_date")
    private String soldDate;

}
