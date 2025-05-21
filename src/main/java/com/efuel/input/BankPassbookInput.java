package com.efuel.input;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import javax.annotation.security.DenyAll;

@Getter
@Setter
@AllArgsConstructor
@NoArgsConstructor
public class BankPassbookInput {

    private String bankPassbookBase64;
}
