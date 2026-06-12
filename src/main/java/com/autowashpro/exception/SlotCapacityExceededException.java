package com.autowashpro.exception;

/**
 * Exception thrown when a booking cannot be placed because the
 * requested wash slot has reached its maximum capacity.
 * <p>
 * Mapped to HTTP 409 Conflict by the global exception handler.
 * </p>
 */
public class SlotCapacityExceededException extends RuntimeException {

    /**
     * Constructs a new {@code SlotCapacityExceededException} with the specified detail message.
     *
     * @param message a description of the capacity violation
     */
    public SlotCapacityExceededException(String message) {
        super(message);
    }

}
