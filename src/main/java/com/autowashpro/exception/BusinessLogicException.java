package com.autowashpro.exception;

/**
 * Exception thrown when a business-logic rule is violated.
 * <p>
 * Mapped to HTTP 409 Conflict by the global exception handler.
 * </p>
 */
public class BusinessLogicException extends RuntimeException {

    /**
     * Constructs a new {@code BusinessLogicException} with the specified detail message.
     *
     * @param message a description of the business-rule violation
     */
    public BusinessLogicException(String message) {
        super(message);
    }

}
