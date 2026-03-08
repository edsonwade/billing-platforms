package code.with.vanilson.billing.shared.infrastructure.security;

import lombok.Getter;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

@Getter
public class AuthenticatedUser implements UserDetails {

    private final UUID userId;
    private final String email;
    private final String role;
    private final UUID organizationId;

    public AuthenticatedUser(UUID userId, String email, String role, UUID organizationId) {
        this.userId = userId;
        this.email = email;
        this.role = role;
        this.organizationId = organizationId;
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority("ROLE_" + role));
    }

    @Override public String getPassword() { return null; }
    @Override public String getUsername() { return email; }
    @Override public boolean isAccountNonExpired() { return true; }
    @Override public boolean isAccountNonLocked() { return true; }
    @Override public boolean isCredentialsNonExpired() { return true; }
    @Override public boolean isEnabled() { return true; }

    public boolean isSuperAdmin() { return "SUPER_ADMIN".equals(role); }
    public boolean isOrgAdmin() { return "ORG_ADMIN".equals(role) || isSuperAdmin(); }
}
