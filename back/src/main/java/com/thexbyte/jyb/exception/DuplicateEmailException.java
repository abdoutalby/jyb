package com.thexbyte.jyb.exception;

import com.thexbyte.jyb.dto.ErrorCode;
import lombok.Getter;

@Getter
public class DuplicateEmailException extends RuntimeException {
    public DuplicateEmailException(String message) {
        super(message);
    }
}
