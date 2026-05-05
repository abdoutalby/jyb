package com.thexbyte.jyb.exception;

import lombok.Getter;

@Getter
public class UnauthorizedActionException extends RuntimeException {
    public UnauthorizedActionException(String message) {
        super(message);
    }
}
