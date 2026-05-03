package com.animaltracking.backend.audit;

import com.animaltracking.backend.service.impl.UserDetailsImpl;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.annotation.Order;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

/**
 * Populates {@link AuditRequestContext} for each HTTP request so the AOP
 * preamble aspect can issue {@code SET @audit_user_id := …, @audit_ip := …}
 * on the transactional connection.
 *
 * Runs after Spring Security so {@code SecurityContextHolder} is populated.
 * Replaces the IPv4/IPv6 normalization that used to live in the deleted
 * {@code AuditInterceptor}.
 */
@Component
@Order(100)
public class AuditSessionFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        try {
            populateContext(request);
            chain.doFilter(request, response);
        } finally {
            AuditRequestContext.clear();
        }
    }

    private void populateContext(HttpServletRequest request) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof UserDetailsImpl udi) {
            AuditRequestContext.setUserId(udi.getId());
        }
        AuditRequestContext.setIpAddress(resolveIp(request));
    }

    private String resolveIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip != null && !ip.isEmpty()) {
            ip = ip.split(",")[0].trim();
        } else {
            ip = request.getRemoteAddr();
        }
        if ("0:0:0:0:0:0:0:1".equals(ip) || "::1".equals(ip)) {
            ip = "127.0.0.1";
        }
        return ip;
    }
}
