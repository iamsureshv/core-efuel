package com.efuel.input;

import java.io.Serial;
import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
public class NonFuelSaleDto implements Serializable {
	@Serial
	private static final long serialVersionUID = 1L;

	private String productCategory;

	private String productType;

	private String productName;

	private String paymentType;

	private Double total;

	private String soldDate;

	private Double quantity;

	public NonFuelSaleDto(String productCategory, String productType, String productName, String paymentType,
			Double total, String soldDate, Double quantity) {
		this.productCategory = productCategory;
		this.productType = productType;
		this.productName = productName;
		this.paymentType = paymentType;
		this.total = total;
		this.soldDate = soldDate;
		this.quantity = quantity;
	}

}
