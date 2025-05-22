package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "admin_approvals")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AdminApprovals {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY )
    private Integer id;

    @Column(name = "approve_mandatory")
    private String approveMandatory;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "is_active")
    private Boolean isActive;


}
