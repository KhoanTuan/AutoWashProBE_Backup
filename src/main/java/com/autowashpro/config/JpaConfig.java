package com.autowashpro.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;

/**
 * JPA configuration for the AutoWash Pro application.
 * <p>
 * Enables Spring Data JPA repositories and specifies the base package
 * to scan for repository interfaces.
 * </p>
 */
@Configuration
@EnableJpaRepositories(basePackages = "com.autowashpro.repository")
public class JpaConfig {

}
