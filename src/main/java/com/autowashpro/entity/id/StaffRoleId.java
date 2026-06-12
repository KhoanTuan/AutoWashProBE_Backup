package com.autowashpro.entity.id;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.AllArgsConstructor;
import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.io.Serializable;

/**
 * Composite primary key for the staff_role join table,
 * linking a staff member to a role.
 */
@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode
public class StaffRoleId implements Serializable {

    private static final long serialVersionUID = 1L;

    @Column(name = "staff_id")
    private Long staffId;

    @Column(name = "role_id")
    private Integer roleId;
}
