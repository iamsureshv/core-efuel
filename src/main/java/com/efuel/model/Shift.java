package com.efuel.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.BatchSize;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "shift_details")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
//@ToString
public class Shift {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "shift_start_time")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    private LocalDateTime  shiftStartTime;

    @Column(name = "shift_end_time")
    @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
    private  LocalDateTime shiftEndTime;

    @Column(name = "status")
    private String status;

    @Column(name = "month")
    private String month;

    @Column(name = "shift_start_selfie")
    private String shiftStartSelfie;

    @Column(name = "shift_end_selfie")
    private String shiftEndSelfie;

    @Column(name = "petrol_pump_id")
    private Integer petrolPumpId;

    @Column(name = "shiftDate")
    private String shiftDate;

    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "location_id", referencedColumnName = "id")
    private Location location;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    @BatchSize(size = 1000)
    private User user;

}
