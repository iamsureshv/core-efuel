package com.efuel.response;


import com.efuel.model.CreditRequestType;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.*;

import java.util.Date;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(exclude = "createdDate")
public class ApprovedResponse {

	private String customerName;
	private Integer customerId;
	private Integer petrolPumpId;
	private String approvedBy;
	private String status;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm", timezone = "Asia/Kolkata")
	private Date createdDate;

	@JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "dd-MM-yyyy HH:mm", timezone = "Asia/Kolkata")
	private Date approvedDate;

	private CreditRequestType creditRequestType;

	public ApprovedResponse(String customerName,
							Integer customerId,
							Integer petrolPumpId,
							String approvedBy,
							String status,
							java.sql.Timestamp createdDate,
							java.sql.Timestamp approvedDate,
							com.efuel.model.CreditRequestType creditRequestType) {
		this.customerName = customerName;
		this.customerId = customerId;
		this.petrolPumpId = petrolPumpId;
		this.approvedBy = approvedBy;
		this.status = status;
		this.createdDate = createdDate;
		this.approvedDate = approvedDate;
		this.creditRequestType = creditRequestType;

	}


}
