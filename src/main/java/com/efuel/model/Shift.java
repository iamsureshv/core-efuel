package com.efuel.model;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "shift")
@AllArgsConstructor
@NoArgsConstructor
@Getter
@Setter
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

    @Column(name = "start_filename")
    private String startFileName;

    @Column(name = "end_filename")
    private String endFileName;

    @OneToOne(cascade = CascadeType.ALL)
    @JoinColumn(name = "location_id", referencedColumnName = "id")
    private Location location;

    @OneToMany(mappedBy = "shift", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<Leaves> leaves = new ArrayList<>();;

}
