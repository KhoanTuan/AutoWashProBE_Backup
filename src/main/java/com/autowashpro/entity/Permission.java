package com.autowashpro.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

/**
 * Represents a granular permission that can be assigned to roles.
 * Each permission has a unique code (e.g., "BOOKING_CREATE", "REPORT_VIEW")
 * used for authorization checks throughout the system.
 */
@Entity
@Table(name = "permission")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Permission {

    @Id
    @Column(name = "permission_id")
    private Integer permissionId;

    @Column(name = "permission_code", unique = true, nullable = false, length = 50)
    private String permissionCode;

    @OneToMany(mappedBy = "permission")
    @Builder.Default
    private List<RolePermission> rolePermissions = new ArrayList<>();
}
