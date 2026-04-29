package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;

import java.time.LocalDateTime;

@Entity
@Table(name = "nozzle_reading")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
@Builder
@ToString
@BatchSize(size = 1000)
public class NozzleReading extends BaseModel {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "nozzle_id")
    private Integer nozzleId;

    @Column(name = "opening_reading")
    private Double openingReading;
    @Column(name = "closing_reading")
    private Double closingReading;

    @Column(name = "date")
    private String date;

    @Column(name = "sale_amount")
    private Double saleAmount;

    @Column(name = "cumulative_volume")
    private Double cumulativeVolume;

    @Column(name = "sale_volume")
    private Double saleVolume;

    @Column(name = "fuel_Sale_id")
    private Integer fuelSaleId;
    
    @Column(name = "sales_calculation_id")
    private Integer salesCalculationId;


    @ManyToOne
    @BatchSize(size = 1000)
    @JoinColumn(name = "nozzle_id", insertable = false, nullable = false, updatable = false, referencedColumnName = "id")
    private Nozzle nozzle;


}
