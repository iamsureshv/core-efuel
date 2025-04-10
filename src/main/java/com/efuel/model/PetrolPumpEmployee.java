package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "petrol_pump_employee")
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PetrolPumpEmployee {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;
    @Column(name = "employee_id")
    private Integer employeeId;
}
