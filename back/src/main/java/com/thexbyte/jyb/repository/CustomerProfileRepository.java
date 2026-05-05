package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.CustomerProfile;
import com.thexbyte.jyb.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface CustomerProfileRepository extends JpaRepository<CustomerProfile, UUID> {
    Optional<CustomerProfile> findByUser(User user);
}
