package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class NonFuelSaleInput {

	private Long id;

	private String productCategory;

	private String productType;

	private String productName;

	private Double uomQty; // Unit of Measurement or Quantity

	private String paymentType;

	private Double total;

	private Integer userId;

	private Integer petrolPumpId;

	private String soldDate;

	private Double quantity;
}
