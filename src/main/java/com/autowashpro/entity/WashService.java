package com.autowashpro.entity;

import com.autowashpro.entity.enums.ServiceItemType;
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

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * Represents a wash service offered by AutoWash Pro.
 * <p>
 * The class is named {@code WashService} (rather than {@code Service})
 * to avoid collision with Spring's {@code @Service} stereotype annotation.
 * It maps to the database table {@code service}.
 * </p>
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "service")
public class WashService {

    @Id
    @Column(name = "service_id")
    private Integer serviceId;

    @Column(name = "service_name", nullable = false, length = 100)
    private String serviceName;

    @Enumerated(EnumType.STRING)
    @Column(name = "item_type", nullable = false, length = 20)
    private ServiceItemType itemType;

    @Column(name = "base_price", nullable = false, precision = 12, scale = 2)
    private BigDecimal basePrice;

    // ── Relationships ────────────────────────────────────────────────

    @OneToMany(mappedBy = "washService")
    @Builder.Default
    private List<ServiceVariant> serviceVariants = new ArrayList<>();
}
