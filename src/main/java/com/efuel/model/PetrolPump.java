package com.efuel.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "petrol_pump")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
@Builder
public class PetrolPump {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "petrol_pump_name")
    private String petrolPumpName;

    @Column(name = "omc")
    private String OMC;

    @Column(name = "address")
    private  String address;

    @Column(name = "state")
    private String state;

    @Column(name = "city")
    private String city;

    @Column(name = "zip_code")
    private String zipCode;

    @Column(name = "company_email")
    private String companyEmail;

    @Column(name = "user_id")
    private Integer userId;

    @ManyToOne
    @JoinColumn(name = "user_id", referencedColumnName = "id", insertable = false, updatable = false)
    private User user;
}
