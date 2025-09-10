package com.efuel.response;

import java.time.LocalDate;

public interface AttendanceDetailsExcelProjection {

    String getFullName();

    String getDesignation();

    LocalDate getAttendanceDate();

    String getAttendanceStatus();

}
