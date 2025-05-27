package com.efuel.model;

import com.efuel.util.EfuelUtil;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "profit_loss_expense")
@Builder
@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ProfitLossExpense {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;
    @Column(name = "expense_type")
    private String expenseType;
    @Column(name = "expense_amount")
    private Double expenseAmount;
    @Column(name = "profit_loss_id")
    private Integer profitLossId;
    @Column(name = "created_time")
    private LocalDateTime createdTime;
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

    @PrePersist
    protected void onCreate() {
        createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }
}
