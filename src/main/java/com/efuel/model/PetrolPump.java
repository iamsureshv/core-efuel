package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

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

    @Column(name = "mobile")
    private String mobile;

    @Column(name = "company_email")
    private String companyEmail;

    @Column(name = "user_id")
    private Integer userId;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_time", updatable = false)
    private LocalDateTime createdTime;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @PrePersist
    protected void onCreate() {
        this.createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }
    @PreUpdate
    protected void onUpdate() {
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @ManyToOne
    @JoinColumn(name = "user_id", referencedColumnName = "id", insertable = false, updatable = false)
    private User user;
}