package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;
import java.util.List;

@Entity
@Table(name = "credit_amount")
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class CreditAmount {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "customer_id")
    private  Integer customerId;

    @Column(name = "completed_date")
    private LocalDateTime completedDate;

    @Column(name = "credit_given_amount", nullable = false)
    private Double totalCreditGivenAmount;

    @Column(name = "status")
    private String status;

    private String creditDate;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_date", updatable = false)
    private LocalDateTime createdDate;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_date")
    private LocalDateTime updatedDate;

    @OneToMany(cascade = CascadeType.ALL)
    @BatchSize(size = 1000)
    private List<DipLog> dipLogs;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", insertable = false, updatable = false)
    @BatchSize(size = 1000)
    private Customer customer;

    @PrePersist
    protected void onCreate() {
        this.createdDate = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        this.updatedDate = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedDate = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }
}

