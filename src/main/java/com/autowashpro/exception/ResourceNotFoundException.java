package com.autowashpro.exception;

import lombok.Getter;

/**
 * Exception thrown when a requested resource cannot be found.
 * <p>
 * Produces a message in the format:
 * {@code "{resourceName} not found with {fieldName} : '{fieldValue}'"}
 * </p>
 */
@Getter
public class ResourceNotFoundException extends RuntimeException {

    private final String resourceName;
    private final String fieldName;
    private final Object fieldValue;

    /**
     * Constructs a new {@code ResourceNotFoundException}.
     *
     * @param resourceName the name of the resource (e.g. "User", "Booking")
     * @param fieldName    the field used for the lookup (e.g. "id", "email")
     * @param fieldValue   the value that was searched for
     */
    public ResourceNotFoundException(String resourceName, String fieldName, Object fieldValue) {
        super(String.format("%s not found with %s : '%s'", resourceName, fieldName, fieldValue));
        this.resourceName = resourceName;
        this.fieldName = fieldName;
        this.fieldValue = fieldValue;
    }

}
