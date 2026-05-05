package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface UserRepository extends JpaRepository<User, UUID> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
    Page<User> findByRole(com.thexbyte.jyb.entity.Role role, Pageable pageable);
    Page<User> findByStatus(com.thexbyte.jyb.entity.UserStatus status, Pageable pageable);
}
