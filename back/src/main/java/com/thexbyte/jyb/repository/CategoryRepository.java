package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.Category;
import com.thexbyte.jyb.entity.Restaurant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CategoryRepository extends JpaRepository<Category, Long> {
    List<Category> findByRestaurantAndIsActiveTrueOrderByDisplayOrderAsc(Restaurant restaurant);
    List<Category> findByRestaurantOrderByDisplayOrderAsc(Restaurant restaurant);
}
