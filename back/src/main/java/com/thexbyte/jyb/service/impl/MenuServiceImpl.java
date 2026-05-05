package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.request.CreateCategoryRequest;
import com.thexbyte.jyb.dto.request.CreateMenuItemRequest;
import com.thexbyte.jyb.dto.response.CategoryDTO;
import com.thexbyte.jyb.dto.response.MenuCategoryDTO;
import com.thexbyte.jyb.dto.response.MenuItemDTO;
import com.thexbyte.jyb.entity.Category;
import com.thexbyte.jyb.entity.MenuItem;
import com.thexbyte.jyb.entity.Restaurant;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.exception.UnauthorizedActionException;
import com.thexbyte.jyb.repository.CategoryRepository;
import com.thexbyte.jyb.repository.MenuItemRepository;
import com.thexbyte.jyb.repository.RestaurantRepository;
import com.thexbyte.jyb.service.CloudinaryService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class MenuServiceImpl {

    private final RestaurantRepository restaurantRepository;
    private final CategoryRepository categoryRepository;
    private final MenuItemRepository menuItemRepository;
    private final CloudinaryService cloudinaryService;

    @Transactional(readOnly = true)
    public List<MenuCategoryDTO> getMenu(UUID restaurantId) {
        Restaurant restaurant = restaurantRepository.findById(restaurantId)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));

        return categoryRepository.findByRestaurantAndIsActiveTrueOrderByDisplayOrderAsc(restaurant)
                .stream()
                .map(cat -> {
                    List<MenuItemDTO> items = menuItemRepository.findByCategoryAndIsAvailableTrue(cat)
                            .stream().map(MenuItemDTO::fromMenuItem).collect(Collectors.toList());
                    return MenuCategoryDTO.builder()
                            .categoryId(cat.getId())
                            .categoryName(cat.getName())
                            .categoryDescription(cat.getDescription())
                            .displayOrder(cat.getDisplayOrder())
                            .items(items)
                            .build();
                })
                .collect(Collectors.toList());
    }

    @Transactional
    public CategoryDTO createCategory(User owner, CreateCategoryRequest request) {
        Restaurant restaurant = getOwnerRestaurant(request.getRestaurantId(), owner);
        Category category = Category.builder()
                .restaurant(restaurant)
                .name(request.getName())
                .description(request.getDescription())
                .displayOrder(request.getDisplayOrder() != null ? request.getDisplayOrder() : 0)
                .build();
        return CategoryDTO.fromCategory(categoryRepository.save(category));
    }

    @Transactional
    public void deleteCategory(Long categoryId, User owner) {
        Category category = categoryRepository.findById(categoryId)
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
        verifyOwnerOfRestaurant(category.getRestaurant(), owner);
        categoryRepository.delete(category);
    }

    @Transactional
    public MenuItemDTO createMenuItem(User owner, CreateMenuItemRequest request) {
        Category category = categoryRepository.findById(request.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Category not found"));
        verifyOwnerOfRestaurant(category.getRestaurant(), owner);

        MenuItem item = MenuItem.builder()
                .category(category)
                .restaurant(category.getRestaurant())
                .name(request.getName())
                .description(request.getDescription())
                .price(request.getPrice())
                .preparationTimeMinutes(request.getPreparationTimeMinutes())
                .build();
        return MenuItemDTO.fromMenuItem(menuItemRepository.save(item));
    }

    @Transactional
    public MenuItemDTO updateMenuItem(UUID itemId, User owner, CreateMenuItemRequest request) {
        MenuItem item = menuItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Menu item not found"));
        verifyOwnerOfRestaurant(item.getRestaurant(), owner);

        item.setName(request.getName());
        item.setDescription(request.getDescription());
        item.setPrice(request.getPrice());
        item.setPreparationTimeMinutes(request.getPreparationTimeMinutes());
        return MenuItemDTO.fromMenuItem(menuItemRepository.save(item));
    }

    @Transactional
    public MenuItemDTO setItemAvailability(UUID itemId, User owner, boolean available) {
        MenuItem item = menuItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Menu item not found"));
        verifyOwnerOfRestaurant(item.getRestaurant(), owner);
        item.setIsAvailable(available);
        return MenuItemDTO.fromMenuItem(menuItemRepository.save(item));
    }

    @Transactional
    public MenuItemDTO uploadItemImage(UUID itemId, User owner, MultipartFile file) {
        MenuItem item = menuItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Menu item not found"));
        verifyOwnerOfRestaurant(item.getRestaurant(), owner);
        String url = cloudinaryService.uploadFile(file, "jyb/menu-items");
        item.setImageUrl(url);
        return MenuItemDTO.fromMenuItem(menuItemRepository.save(item));
    }

    @Transactional
    public void deleteMenuItem(UUID itemId, User owner) {
        MenuItem item = menuItemRepository.findById(itemId)
                .orElseThrow(() -> new ResourceNotFoundException("Menu item not found"));
        verifyOwnerOfRestaurant(item.getRestaurant(), owner);
        menuItemRepository.delete(item);
    }

    private Restaurant getOwnerRestaurant(UUID restaurantId, User owner) {
        Restaurant restaurant = restaurantRepository.findById(restaurantId)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));
        verifyOwnerOfRestaurant(restaurant, owner);
        return restaurant;
    }

    private void verifyOwnerOfRestaurant(Restaurant restaurant, User owner) {
        if (!restaurant.getOwner().getId().equals(owner.getId())) {
            throw new UnauthorizedActionException("You do not own this restaurant.");
        }
    }
}
