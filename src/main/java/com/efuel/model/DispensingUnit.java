package com.efuel.model;

import com.efuel.util.EfuelUtil;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "dispensing_unit")
@AllArgsConstructor
@NoArgsConstructor
@Builder
@Getter
@Setter
public class DispensingUnit {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "unit_image", columnDefinition = "TEXT")
    private String dispensingUnitImage;

    @Column(name = "unit_sno")
    private String unitSerialNo;

    @Column(name = "tank_number")
    private Integer tankNumber;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "created_time", updatable = false)
    private LocalDateTime createdTime;

    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    @Column(name = "updated_time")
    private LocalDateTime updatedTime;

//    @OneToMany( mappedBy = "dispensingUnit", cascade = CascadeType.ALL)
//    @JsonIgnore
//    private List<Nozzle> nozzle;

    @PrePersist
    protected void onCreate() {
        this.createdTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

    @PreUpdate
    protected void onUpdate() {
        this.updatedTime = EfuelUtil.changeCurrentTimeToLocalDateTimeFromGmtToIST();
    }

}
