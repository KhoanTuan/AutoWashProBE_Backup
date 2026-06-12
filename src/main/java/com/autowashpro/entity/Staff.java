package com.autowashpro.entity;

import com.autowashpro.entity.enums.StaffStatus;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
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
 * Represents a staff member who can log in and operate the AutoWash Pro system.
 * Each staff member has credentials, a status, and can be assigned one or more roles.
 */
@Entity
@Table(name = "staff")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Staff {

    @Id
    @Column(name = "staff_id")
    private Long staffId;

    @Column(name = "username", unique = true, nullable = false, length = 50)
    private String username;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    @Column(name = "full_name", nullable = false, length = 100)
    private String fullName;

    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    @Builder.Default
    private StaffStatus status = StaffStatus.ACTIVE;

    @OneToMany(mappedBy = "staff")
    @Builder.Default
    private List<StaffRole> staffRoles = new ArrayList<>();

    @OneToMany(mappedBy = "cashier")
    @Builder.Default
    private List<Booking> cashierBookings = new ArrayList<>();

    @OneToMany(mappedBy = "technician")
    @Builder.Default
    private List<TaskChecklist> taskChecklists = new ArrayList<>();

    @OneToMany(mappedBy = "cashier")
    @Builder.Default
    private List<ShiftClosure> shiftClosures = new ArrayList<>();
}
