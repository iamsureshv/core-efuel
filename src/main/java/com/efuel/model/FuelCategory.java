package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

@Entity(name = "fuel_category")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FuelCategory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "category")
    private String category;
}
