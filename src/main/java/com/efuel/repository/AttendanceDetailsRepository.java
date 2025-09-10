package com.efuel.repository;

import com.efuel.model.AttendanceDetails;
import com.efuel.model.User;
import com.efuel.response.AttendanceDetailsExcelProjection;
import com.efuel.response.AttendanceDetailsExcelResponse;
import com.efuel.response.AttendanceDetailsResponse;
import jakarta.transaction.Transactional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface AttendanceDetailsRepository extends JpaRepository<AttendanceDetails,Integer> {
    Optional<AttendanceDetails> findByUserAndStartDate(User user, LocalDateTime shiftStartTime);

    @Query("SELECT ad FROM AttendanceDetails ad WHERE ad.user.id = :userId ORDER BY ad.startDate DESC")
    List<AttendanceDetails> findByUserId(@Param("userId") Integer userId);

    List<AttendanceDetails> findByUserIdAndStatusAndStartDateBetween(Integer userId, String status, LocalDateTime startDate, LocalDateTime endDate);

    List<AttendanceDetails> findByUserIdAndStartDateBetween(Integer userId, LocalDateTime startDate, LocalDateTime endDate);

    List<AttendanceDetails> findByUserIdAndStatus(Integer userId, String status);

    @Query("SELECT ad FROM AttendanceDetails ad WHERE ad.user.id = :userId AND ad.startDate <= :startLocalDateTime AND (ad.endDate >= :endLocalDateTime OR ad.endDate IS NULL)")
    List<AttendanceDetails> findByUserIdAndDate(@Param("userId") Integer userId, @Param("startLocalDateTime") LocalDateTime startLocalDateTime, @Param("endLocalDateTime") LocalDateTime endLocalDateTime);

    AttendanceDetails findByUserIdAndEndDate(Integer id, LocalDateTime startTime);

    @Modifying
    @Transactional
    void deleteByLeaveId(Integer leaveId);

    Optional<Object> findByLeaveId(Integer leaveId);


    @Query("SELECT new com.efuel.response.AttendanceDetailsExcelResponse(" +
            "a.id, " +
            "a.status, " +
            "a.startDate, " +
            "a.endDate, " +
            "a.date, " +
            "a.user.fullName, " +
            "a.user.designation) " +
            "FROM AttendanceDetails a " +
            "WHERE a.user.id = :userId " +
            "AND a.date BETWEEN :fromDate AND :toDate")
    List<AttendanceDetailsExcelResponse> findByUserIdAndStartDateAndToDate(
            @Param("userId") Integer userId,
            @Param("fromDate") String fromDate,
            @Param("toDate") String toDate);



//    @Query("""
//        SELECT new com.efuel.response.AttendanceDetailsExcelResponse(
//            a.id,
//            CASE
//                WHEN a.status = 'Ongoing' THEN 'InShift'
//                WHEN a.id IS NOT NULL THEN 'OffShift'
//                ELSE 'OffShift'
//            END,
//            a.startDate,
//            a.endDate,
//            COALESCE(a.date, :fromDate),
//            u.fullName,
//            u.designation
//        )
//        FROM PetrolPumpEmployee pe
//        JOIN User u ON u.id = pe.employeeId
//        LEFT JOIN AttendanceDetails a ON a.user.id = u.id AND a.date BETWEEN :fromDate AND :toDate
//        WHERE pe.petrolPumpId = :petrolPumpId
//       """)
//    List<AttendanceDetailsExcelResponse> findByPetrolPumpIdAndStartDateAndToDate(@Param("petrolPumpId") Integer petrolPumpId,
//                                                                                 @Param("fromDate") String fromDate,
//                                                                                 @Param("toDate") String toDate);


//    @Query("""
//        SELECT new com.efuel.response.AttendanceDetailsExcelResponse(
//            a.id,
//            CASE
//                WHEN a.status = 'Ongoing' THEN 'InShift'
//                WHEN a.id IS NOT NULL THEN 'OffShift'
//                ELSE 'OffShift'
//            END,
//            a.startDate,
//            a.endDate,
//            a.date,
//            u.fullName,
//            u.designation
//        )
//        FROM PetrolPumpEmployee pe
//        JOIN User u ON u.id = pe.employeeId
//        LEFT JOIN AttendanceDetails a
//            ON a.user.id = u.id
//           AND a.createdTime BETWEEN :fromDateTime AND :toDateTime
//        WHERE pe.petrolPumpId = :petrolPumpId
//        ORDER BY a.createdTime ASC
//    """)
//    @Query("""
//        SELECT new com.efuel.response.AttendanceDetailsExcelResponse(
//            a.id,
//            CASE
//                WHEN a.status = 'Ongoing' OR a.status = 'Present' THEN 'Present'
//                WHEN a.status = 'Leave' THEN 'On Leave'
//            END,
//            a.startDate,
//            a.endDate,
//            FUNCTION('to_char', a.createdTime, 'DD-MM-YYYY'),
//            Case
//                WHEN a.status = 'Ongoing' OR a.status = 'Present' OR a.status = 'Leave' THEN u.fullName
//            END,
//            Case
//                WHEN a.status = 'Ongoing' OR a.status = 'Present' OR a.status = 'Leave' THEN u.designation
//            END
//        )
//        FROM PetrolPumpEmployee pe
//        JOIN User u ON u.id = pe.employeeId
//        LEFT JOIN AttendanceDetails a
//            ON a.user.id = u.id
//           AND a.createdTime BETWEEN :fromDateTime AND :toDateTime
//           And a.status IN ('Ongoing', 'Present', 'Leave')
//        WHERE pe.petrolPumpId = :petrolPumpId
//        ORDER BY a.createdTime ASC
//    """)

    @Query(value = """
            WITH date_series AS (
                SELECT generate_series(
                           TO_DATE(:fromDateTime, 'DD-MM-YYYY'),
                           TO_DATE(:toDateTime, 'DD-MM-YYYY'),
                           interval '1 day'
                       )::date AS att_date
            )
            SELECT
               u.full_name AS fullName,
               u.designation AS designation,
               d.att_date AS attendanceDate,
                CASE
                    WHEN ad.status IN ('Ongoing','Present') THEN 'Present'
                    WHEN ad.status = 'Leave' THEN 'On Leave'
                    ELSE 'Absent'
                END AS attendanceStatus
            FROM petrol_pump_employee ppe
            JOIN users_detail u
                ON u.id = ppe.employee_id and u.role_id in (1, 2)
            CROSS JOIN date_series d
            LEFT JOIN attendance_details ad
                ON ad.user_id = u.id
               AND ad.created_time::date = d.att_date
               AND ad.status IN ('Ongoing','Present','Leave')
            WHERE ppe.petrol_pump_id = :petrolPumpId
            ORDER BY u.id, d.att_date
            """, nativeQuery = true)
    List<AttendanceDetailsExcelProjection> findByPetrolPumpIdAndStartDateAndToDate(
            @Param("petrolPumpId") Integer petrolPumpId,
            @Param("fromDateTime") String fromDateTime,
            @Param("toDateTime") String toDateTime
    );


}