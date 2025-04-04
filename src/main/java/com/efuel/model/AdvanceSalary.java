package com.efuel.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;

@Entity
@Table(name = "advanced_salary")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class AdvanceSalary {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "requested_date")
    private Date date;

    @Column(name = "purpose")
    private String purpose;

    @Column(name = "requested_amount", nullable = true)
    private Double requestedAmount;

    @ManyToOne
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "status")
    private String status;

    @Column(name = "remarks")
    private String remarks;
}
