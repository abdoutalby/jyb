package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.DeliveryDriverProfile;
import com.thexbyte.jyb.entity.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface DeliveryDriverProfileRepository extends JpaRepository<DeliveryDriverProfile, UUID> {
    Optional<DeliveryDriverProfile> findByUser(User user);
    List<DeliveryDriverProfile> findByIsAvailableTrue();
    Page<DeliveryDriverProfile> findByZone(String zone, Pageable pageable);
}
