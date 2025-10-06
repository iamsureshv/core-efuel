package com.efuel.response;


import com.efuel.model.CreditRequestType;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.time.LocalDateTime;
import java.util.Date;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(exclude ={"createdDate","approvedDate"} )
public class ApprovedResponse {

	private String customerName;
	private Integer customerId;
	private Integer petrolPumpId;
	private String approvedBy;
	private String status;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	private LocalDateTime createdDate;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm")
	private LocalDateTime approvedDate;

	private CreditRequestType creditRequestType;


}
