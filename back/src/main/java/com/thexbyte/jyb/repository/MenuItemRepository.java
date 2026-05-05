package com.thexbyte.jyb.repository;

import com.thexbyte.jyb.entity.Category;
import com.thexbyte.jyb.entity.MenuItem;
import com.thexbyte.jyb.entity.Restaurant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface MenuItemRepository extends JpaRepository<MenuItem, UUID> {
    List<MenuItem> findByCategoryAndIsAvailableTrue(Category category);
    List<MenuItem> findByCategory(Category category);
    List<MenuItem> findByRestaurantAndIsAvailableTrue(Restaurant restaurant);
    List<MenuItem> findByRestaurant(Restaurant restaurant);
}
