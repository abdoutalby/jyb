package com.thexbyte.jyb.exception;

import com.thexbyte.jyb.dto.ErrorCode;
import com.thexbyte.jyb.dto.ErrorResponse;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.JwtException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.ConstraintViolation;
import jakarta.validation.ConstraintViolationException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.DisabledException;
import org.springframework.security.authentication.LockedException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

    // ==================== VALIDATION ERRORS (400) ====================

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<ErrorResponse> handleValidationExceptions(
            MethodArgumentNotValidException ex, HttpServletRequest request) {

        List<String> details = ex.getBindingResult().getAllErrors().stream()
                .map(error -> {
                    if (error instanceof FieldError fieldError) {
                        return String.format("%s: %s", fieldError.getField(), fieldError.getDefaultMessage());
                    }
                    return error.getDefaultMessage();
                })
                .collect(Collectors.toList());

        String path = request.getRequestURI();
        log.warn("[VALIDATION_ERROR] Path: {} - Errors: {}", path, details);
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(ErrorResponse.validationError(details, path));
    }

    @ExceptionHandler(ConstraintViolationException.class)
    public ResponseEntity<ErrorResponse> handleConstraintViolation(
            ConstraintViolationException ex, HttpServletRequest request) {

        List<String> details = ex.getConstraintViolations().stream()
                .map(ConstraintViolation::getMessage)
                .collect(Collectors.toList());
        String path = request.getRequestURI();
        log.warn("[CONSTRAINT_VIOLATION] Path: {} - Errors: {}", path, details);
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(ErrorResponse.error("Validation failed", ErrorCode.VALIDATION_ERROR.getCode(), details, path));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<ErrorResponse> handleIllegalArgument(IllegalArgumentException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[INVALID_INPUT] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(ErrorResponse.error(ex.getMessage(), ErrorCode.INVALID_INPUT.getCode(), path));
    }

    @ExceptionHandler(BadRequestException.class)
    public ResponseEntity<ErrorResponse> handleBadRequest(BadRequestException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[BAD_REQUEST] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(ErrorResponse.error(ex.getMessage(), ex.getErrorCode().getCode(), path));
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    public ResponseEntity<ErrorResponse> handleDataIntegrityViolation(
            DataIntegrityViolationException ex, HttpServletRequest request) {

        String path = request.getRequestURI();
        String message = ex.getMessage();
        String userMessage = "Data integrity error: A required field is missing or invalid";

        if (message != null) {
            if (message.contains("email")) {
                userMessage = "Email already registered. Please use a different email.";
            } else if (message.contains("refresh_tokens")) {
                userMessage = "Session error. Please try logging in again.";
            }
        }

        log.warn("[DATA_INTEGRITY_VIOLATION] Path: {} - Error: {}", path, message);
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(ErrorResponse.error(userMessage, ErrorCode.VALIDATION_ERROR.getCode(), path));
    }

    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<ErrorResponse> handleHttpMessageNotReadable(
            HttpMessageNotReadableException ex, HttpServletRequest request) {

        String path = request.getRequestURI();
        log.warn("[INVALID_INPUT] Path: {} - JSON Parse Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                .body(ErrorResponse.error("Invalid request format. Please check your JSON syntax.",
                        ErrorCode.INVALID_INPUT.getCode(), path));
    }

    // ==================== AUTHENTICATION ERRORS (401) ====================

    @ExceptionHandler(BadCredentialsException.class)
    public ResponseEntity<ErrorResponse> handleBadCredentials(BadCredentialsException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[INVALID_CREDENTIALS] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ErrorResponse.error("Invalid email or password. Please try again.",
                        ErrorCode.INVALID_CREDENTIALS.getCode(), path));
    }

    @ExceptionHandler(DisabledException.class)
    public ResponseEntity<ErrorResponse> handleDisabledAccount(DisabledException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[ACCOUNT_DISABLED] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ErrorResponse.error("Your account is suspended. Please contact support.",
                        ErrorCode.ACCOUNT_DISABLED.getCode(), path));
    }

    @ExceptionHandler(LockedException.class)
    public ResponseEntity<ErrorResponse> handleLockedAccount(LockedException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[ACCOUNT_LOCKED] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ErrorResponse.error("Your account is locked. Please contact support.",
                        ErrorCode.ACCOUNT_LOCKED.getCode(), path));
    }

    @ExceptionHandler(ExpiredJwtException.class)
    public ResponseEntity<ErrorResponse> handleExpiredJwt(ExpiredJwtException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[TOKEN_EXPIRED] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ErrorResponse.error("Your session has expired. Please log in again.",
                        ErrorCode.TOKEN_EXPIRED.getCode(), path));
    }

    @ExceptionHandler(JwtException.class)
    public ResponseEntity<ErrorResponse> handleInvalidJwt(JwtException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[TOKEN_INVALID] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ErrorResponse.error("Invalid authentication token. Please log in again.",
                        ErrorCode.TOKEN_INVALID.getCode(), path));
    }

    @ExceptionHandler(AuthenticationException.class)
    public ResponseEntity<ErrorResponse> handleAuthenticationException(
            AuthenticationException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[AUTH_ERROR] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ErrorResponse.error(ex.getMessage(), ErrorCode.AUTH_ERROR.getCode(), path));
    }

    // ==================== AUTHORIZATION ERRORS (403) ====================

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<ErrorResponse> handleAccessDenied(AccessDeniedException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[ACCESS_DENIED] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(ErrorResponse.error("You are not allowed to perform this action.",
                        ErrorCode.ACCESS_DENIED.getCode(), path));
    }

    @ExceptionHandler(UnauthorizedActionException.class)
    public ResponseEntity<ErrorResponse> handleUnauthorizedAction(
            UnauthorizedActionException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[UNAUTHORIZED_ACTION] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.FORBIDDEN)
                .body(ErrorResponse.error(ex.getMessage(), ErrorCode.UNAUTHORIZED_ACTION.getCode(), path));
    }

    // ==================== RESOURCE NOT FOUND (404) ====================

    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleResourceNotFound(
            ResourceNotFoundException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[RESOURCE_NOT_FOUND] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
                .body(ErrorResponse.error(ex.getMessage(), ex.getErrorCode().getCode(), path));
    }

    // ==================== CONFLICT ERRORS (409) ====================

    @ExceptionHandler(DuplicateEmailException.class)
    public ResponseEntity<ErrorResponse> handleDuplicateEmail(DuplicateEmailException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[DUPLICATE_EMAIL] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.CONFLICT)
                .body(ErrorResponse.error(ex.getMessage(), ErrorCode.DUPLICATE_EMAIL.getCode(), path));
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<ErrorResponse> handleIllegalState(IllegalStateException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.warn("[INVALID_STATE] Path: {} - Error: {}", path, ex.getMessage());
        return ResponseEntity.status(HttpStatus.CONFLICT)
                .body(ErrorResponse.error(ex.getMessage(), ErrorCode.INVALID_STATE.getCode(), path));
    }

    // ==================== BUSINESS EXCEPTIONS ====================

    @ExceptionHandler(BusinessException.class)
    public ResponseEntity<ErrorResponse> handleBusinessException(BusinessException ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        ErrorCode errorCode = ex.getErrorCode();
        HttpStatus status = determineHttpStatus(errorCode);
        log.warn("[{}] Path: {} - Status: {} - Error: {}", errorCode.getCode(), path, status.value(), ex.getMessage());
        return ResponseEntity.status(status)
                .body(ErrorResponse.error(ex.getMessage(), errorCode.getCode(), path));
    }

    // ==================== SERVER ERRORS (500) ====================

    @ExceptionHandler(Exception.class)
    public ResponseEntity<ErrorResponse> handleAllExceptions(Exception ex, HttpServletRequest request) {
        String path = request.getRequestURI();
        log.error("[INTERNAL_ERROR] Path: {} - Error: {}", path, ex.getMessage(), ex);
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                .body(ErrorResponse.error("Something went wrong, please try again later",
                        ErrorCode.INTERNAL_ERROR.getCode(), path));
    }

    // ==================== HELPER ====================

    private HttpStatus determineHttpStatus(ErrorCode errorCode) {
        return switch (errorCode) {
            case VALIDATION_ERROR, INVALID_INPUT, MISSING_REQUIRED_FIELD -> HttpStatus.BAD_REQUEST;
            case AUTH_ERROR, INVALID_CREDENTIALS, TOKEN_EXPIRED, TOKEN_INVALID,
                 ACCOUNT_DISABLED, ACCOUNT_LOCKED -> HttpStatus.UNAUTHORIZED;
            case ACCESS_DENIED, UNAUTHORIZED_ACTION -> HttpStatus.FORBIDDEN;
            case RESOURCE_NOT_FOUND, USER_NOT_FOUND, RESTAURANT_NOT_FOUND, MENU_ITEM_NOT_FOUND,
                 CATEGORY_NOT_FOUND, ORDER_NOT_FOUND, ADDRESS_NOT_FOUND, DRIVER_NOT_FOUND -> HttpStatus.NOT_FOUND;
            case CONFLICT, DUPLICATE_EMAIL, DUPLICATE_RESOURCE, ALREADY_EXISTS, INVALID_STATE,
                 INVALID_ORDER_STATUS, ORDER_ALREADY_REVIEWED -> HttpStatus.CONFLICT;
            default -> HttpStatus.INTERNAL_SERVER_ERROR;
        };
    }
}
