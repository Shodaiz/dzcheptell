package com.animaltracking.backend.audit;

import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.annotation.Order;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Runs as the very first statement of every {@code @Transactional} method to
 * push the current request's user id and IP address onto the underlying
 * MySQL session via {@code SET @audit_user_id := ?, @audit_ip := ?}.
 *
 * The audit triggers (see {@code database/audit_triggers/}) read these
 * session variables when they insert into {@code audit_logs}, so this aspect
 * is the bridge between Spring's request-scoped context and the DB triggers.
 *
 * Why an AOP advice instead of a Filter: HikariCP opens connections lazily
 * inside the transactional boundary, NOT at the filter level — setting
 * session variables on a connection grabbed in the filter wouldn't apply to
 * the connection the service actually uses. Wrapping {@code @Transactional}
 * guarantees we run on the real transactional connection.
 *
 * Disabled when {@code audit.use-db-triggers=false} (Phase A → listener does
 * the work; this aspect would still run harmlessly, but skipping the SET
 * avoids one extra round-trip per transaction during the dual-write phase).
 */
@Aspect
@Component
@Order(0)
public class TransactionalAuditPreambleAspect {

    private final JdbcTemplate jdbc;
    private final boolean enabled;

    public TransactionalAuditPreambleAspect(
            JdbcTemplate jdbc,
            @Value("${audit.use-db-triggers:false}") boolean enabled) {
        this.jdbc = jdbc;
        this.enabled = enabled;
    }

    @Around("@annotation(org.springframework.transaction.annotation.Transactional) "
          + "|| @within(org.springframework.transaction.annotation.Transactional)")
    public Object setAuditVars(ProceedingJoinPoint pjp) throws Throwable {
        if (enabled) {
            Long userId = AuditRequestContext.getUserId();
            String ip = AuditRequestContext.getIpAddress();
            if (ip == null || ip.isBlank()) ip = "SYSTEM";
            jdbc.update("SET @audit_user_id := ?, @audit_ip := ?", userId, ip);
        }
        return pjp.proceed();
    }
}
