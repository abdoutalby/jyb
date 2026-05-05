package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.Restaurant;
import com.thexbyte.jyb.entity.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
public interface RestaurantRepository extends JpaRepository<Restaurant, UUID> {

    // All paginated queries now JOIN FETCH owner to avoid LazyInitializationException
    @Query("SELECT r FROM Restaurant r JOIN FETCH r.owner WHERE r.isVerified = true")
    Page<Restaurant> findByIsVerifiedTrue(Pageable pageable);

    @Query("SELECT r FROM Restaurant r JOIN FETCH r.owner WHERE r.city = :city AND r.isVerified = true")
    Page<Restaurant> findByCityAndIsVerifiedTrue(@Param("city") String city, Pageable pageable);

    @Query("SELECT r FROM Restaurant r JOIN FETCH r.owner WHERE r.cuisineType = :cuisineType AND r.isVerified = true")
    Page<Restaurant> findByCuisineTypeAndIsVerifiedTrue(@Param("cuisineType") String cuisineType, Pageable pageable);

    @Query("SELECT r FROM Restaurant r JOIN FETCH r.owner WHERE r.city = :city AND r.cuisineType = :cuisineType AND r.isVerified = true")
    Page<Restaurant> findByCityAndCuisineTypeAndIsVerifiedTrue(@Param("city") String city, @Param("cuisineType") String cuisineType, Pageable pageable);

    // Existing single entity fetch with owner (already correct)
    @Query("SELECT r FROM Restaurant r JOIN FETCH r.owner WHERE r.id = :id")
    Optional<Restaurant> findByIdWithOwner(@Param("id") UUID id);

    // Helper methods (no lazy loading needed here)
    Optional<Restaurant> findByOwner(User owner);
    Page<Restaurant> findByOwner(User owner, Pageable pageable);
    boolean existsByOwner(User owner);
}