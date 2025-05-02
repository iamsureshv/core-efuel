package com.efuel.response;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ProductInfoDTO {
	private String productType;
	private String productName;
	private Double uomQty;
	private Double total;
}
