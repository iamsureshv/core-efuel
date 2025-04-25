package com.efuel.input;

import com.efuel.model.PetrolPump;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class ExcelRowData {
	public String userName;
	public String password;
	public String roleName;
	public String companyName;
	public String petrolPumpName;
	public String address;
	public String mobile;
	public String pumpKey;
	public PetrolPump pump;
}
