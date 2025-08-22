package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.BatchSize;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Set;

@Entity
@Table(name = "purchase_details")
@Data
@NoArgsConstructor
@AllArgsConstructor
@BatchSize(size = 1000)
public class PurchaseDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "invoice_pdf")
    private String invoicePdf;

    @Column(name = "purchase_request_type")
    private String purchaseRequestType;

    @Column(name = "vendor_name")
    private String vendorName;


    @Column(name = "invoice_date")
    private String invoiceDate;

    @Column(name = "delivery_date")
    private String deliveryDate;

    @Column(name = "invoice_no", unique = true)
    private String invoiceNo;

    @Column(name = "gross_amount")
    private Double grossAmount;

    @Column(name = "schema_discount")
    private Double schemaDiscount;

    @Column(name = "total_amount")
    private Double totalAmount;

    @Column(name = "taxable_amount")
    private Double taxableAmount;

    @Column(name = "cgst")
    private Double cgst;

    @Column(name = "sgst")
    private Double sgst;

    @Column(name = "net_total")
    private Double netTotal;

    @Column(name = "round_off")
    private Double roundOff;

    @Column(name = "invoice_amount")
    private Double invoiceAmount;

    @ManyToOne
    @BatchSize(size = 1000)
    @JoinColumn(name = "petrol_pump_id", referencedColumnName = "id")
    private PetrolPump petrolPump;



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

    @OneToMany(mappedBy = "purchaseDetails", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @BatchSize(size = 10)
    private Set<PurchaseProduct> productDetails;

    @OneToMany(mappedBy = "purchaseDetails", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @BatchSize(size = 10)
    private Set<PurchaseFuelType> fuelDetails;


}
