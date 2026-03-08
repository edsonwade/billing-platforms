package code.with.vanilson.billing.shared.exceptions;

/**
 * Centralized error code constants.
 * All messages are defined in messages.properties - never hardcode messages here.
 */
public final class ErrorCodes {

    private ErrorCodes() {}

    // ─── AUTH ────────────────────────────────────────────────────────────────
    public static final String AUTH_INVALID_CREDENTIALS     = "auth.invalid_credentials";
    public static final String AUTH_TOKEN_EXPIRED           = "auth.token_expired";
    public static final String AUTH_TOKEN_INVALID           = "auth.token_invalid";
    public static final String AUTH_ACCOUNT_LOCKED          = "auth.account_locked";
    public static final String AUTH_EMAIL_NOT_VERIFIED      = "auth.email_not_verified";
    public static final String AUTH_REFRESH_TOKEN_INVALID   = "auth.refresh_token_invalid";
    public static final String AUTH_UNAUTHORIZED            = "auth.unauthorized";
    public static final String AUTH_FORBIDDEN               = "auth.forbidden";
    public static final String AUTH_PASSWORD_RESET_INVALID  = "auth.password_reset_invalid";
    public static final String AUTH_EMAIL_ALREADY_EXISTS    = "auth.email_already_exists";

    // ─── USER ────────────────────────────────────────────────────────────────
    public static final String USER_NOT_FOUND               = "user.not_found";
    public static final String USER_ALREADY_EXISTS          = "user.already_exists";
    public static final String USER_SUSPENDED               = "user.suspended";
    public static final String USER_DELETED                 = "user.deleted";

    // ─── ORGANIZATION ────────────────────────────────────────────────────────
    public static final String ORG_NOT_FOUND                = "organization.not_found";
    public static final String ORG_SLUG_TAKEN               = "organization.slug_taken";
    public static final String ORG_SUSPENDED                = "organization.suspended";
    public static final String ORG_MEMBER_NOT_FOUND         = "organization.member_not_found";
    public static final String ORG_MEMBER_ALREADY_EXISTS    = "organization.member_already_exists";
    public static final String ORG_MAX_MEMBERS_EXCEEDED     = "organization.max_members_exceeded";
    public static final String ORG_MAX_PROJECTS_EXCEEDED    = "organization.max_projects_exceeded";

    // ─── TEAM ────────────────────────────────────────────────────────────────
    public static final String TEAM_NOT_FOUND               = "team.not_found";
    public static final String TEAM_NAME_TAKEN              = "team.name_taken";

    // ─── PROJECT ─────────────────────────────────────────────────────────────
    public static final String PROJECT_NOT_FOUND            = "project.not_found";
    public static final String PROJECT_DELETED              = "project.deleted";

    // ─── TASK ────────────────────────────────────────────────────────────────
    public static final String TASK_NOT_FOUND               = "task.not_found";
    public static final String TASK_DELETED                 = "task.deleted";
    public static final String TASK_INVALID_STATUS          = "task.invalid_status_transition";

    // ─── COMMENT ─────────────────────────────────────────────────────────────
    public static final String COMMENT_NOT_FOUND            = "comment.not_found";
    public static final String COMMENT_NOT_AUTHOR           = "comment.not_author";

    // ─── BILLING ─────────────────────────────────────────────────────────────
    public static final String PLAN_NOT_FOUND               = "billing.plan_not_found";
    public static final String SUBSCRIPTION_NOT_FOUND       = "billing.subscription_not_found";
    public static final String SUBSCRIPTION_ALREADY_ACTIVE  = "billing.subscription_already_active";
    public static final String PAYMENT_NOT_FOUND            = "billing.payment_not_found";
    public static final String PAYMENT_FAILED               = "billing.payment_failed";
    public static final String STRIPE_ERROR                 = "billing.stripe_error";
    public static final String INVOICE_NOT_FOUND            = "billing.invoice_not_found";
    public static final String PLAN_LIMIT_MEMBERS           = "billing.plan_limit_members";
    public static final String PLAN_LIMIT_PROJECTS          = "billing.plan_limit_projects";
    public static final String PLAN_LIMIT_STORAGE           = "billing.plan_limit_storage";

    // ─── NOTIFICATIONS ───────────────────────────────────────────────────────
    public static final String NOTIFICATION_NOT_FOUND       = "notification.not_found";

    // ─── FILE STORAGE ────────────────────────────────────────────────────────
    public static final String FILE_UPLOAD_FAILED           = "storage.upload_failed";
    public static final String FILE_NOT_FOUND               = "storage.file_not_found";
    public static final String FILE_TOO_LARGE               = "storage.file_too_large";
    public static final String FILE_TYPE_NOT_ALLOWED        = "storage.file_type_not_allowed";

    // ─── EXTERNAL SERVICES ───────────────────────────────────────────────────
    public static final String EMAIL_SEND_FAILED            = "email.send_failed";
    public static final String RATE_LIMIT_EXCEEDED          = "rate_limit.exceeded";
    public static final String WEBHOOK_INVALID_SIGNATURE    = "webhook.invalid_signature";
}
