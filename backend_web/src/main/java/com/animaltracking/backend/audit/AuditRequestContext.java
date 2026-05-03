package com.animaltracking.backend.audit;

/**
 * Per-request holder for the authenticated user id and the client IP address.
 *
 * Populated by {@link AuditSessionFilter} at the start of each HTTP request,
 * consumed by {@link TransactionalAuditPreambleAspect} which writes the values
 * onto the JDBC connection's MySQL session variables (@audit_user_id, @audit_ip)
 * before any @Transactional service method runs.
 *
 * Cleared in the filter's finally-block to avoid leaking values across thread
 * reuse in the servlet container's worker pool.
 */
public final class AuditRequestContext {

    private static final ThreadLocal<Long> userId = new ThreadLocal<>();
    private static final ThreadLocal<String> ipAddress = new ThreadLocal<>();

    private AuditRequestContext() {}

    public static void setUserId(Long id) { userId.set(id); }
    public static Long getUserId() { return userId.get(); }

    public static void setIpAddress(String ip) { ipAddress.set(ip); }
    public static String getIpAddress() { return ipAddress.get(); }

    public static void clear() {
        userId.remove();
        ipAddress.remove();
    }
}
