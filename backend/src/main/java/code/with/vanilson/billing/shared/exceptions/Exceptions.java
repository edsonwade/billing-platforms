package code.with.vanilson.billing.shared.exceptions;

import org.springframework.http.HttpStatus;

// ═══════════════════════════════════════════════════════════════════
// AUTH EXCEPTIONS
// ═══════════════════════════════════════════════════════════════════

class AuthenticationException extends DomainException {
    public AuthenticationException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.UNAUTHORIZED);
    }
}

class AuthorizationException extends DomainException {
    public AuthorizationException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.FORBIDDEN);
    }
}

// ═══════════════════════════════════════════════════════════════════
// RESOURCE EXCEPTIONS
// ═══════════════════════════════════════════════════════════════════

class ResourceNotFoundException extends DomainException {
    public ResourceNotFoundException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.NOT_FOUND);
    }
}

class ResourceAlreadyExistsException extends DomainException {
    public ResourceAlreadyExistsException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.CONFLICT);
    }
}

// ═══════════════════════════════════════════════════════════════════
// VALIDATION EXCEPTIONS
// ═══════════════════════════════════════════════════════════════════

class ValidationException extends DomainException {
    public ValidationException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.UNPROCESSABLE_ENTITY);
    }
}

class BusinessRuleException extends DomainException {
    public BusinessRuleException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.BAD_REQUEST);
    }
}

// ═══════════════════════════════════════════════════════════════════
// BILLING EXCEPTIONS
// ═══════════════════════════════════════════════════════════════════

class PaymentException extends DomainException {
    public PaymentException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.PAYMENT_REQUIRED);
    }
    public PaymentException(String errorCode, String message, Throwable cause) {
        super(errorCode, message, HttpStatus.PAYMENT_REQUIRED, cause);
    }
}

class SubscriptionException extends DomainException {
    public SubscriptionException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.BAD_REQUEST);
    }
}

class PlanLimitExceededException extends DomainException {
    public PlanLimitExceededException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.PAYMENT_REQUIRED);
    }
}

// ═══════════════════════════════════════════════════════════════════
// EXTERNAL SERVICE EXCEPTIONS
// ═══════════════════════════════════════════════════════════════════

class ExternalServiceException extends DomainException {
    public ExternalServiceException(String errorCode, String message, Throwable cause) {
        super(errorCode, message, HttpStatus.SERVICE_UNAVAILABLE, cause);
    }
}

class RateLimitException extends DomainException {
    public RateLimitException(String errorCode, String message) {
        super(errorCode, message, HttpStatus.TOO_MANY_REQUESTS);
    }
}
