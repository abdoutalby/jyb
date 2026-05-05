package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.request.CreateRestaurantRequest;
import com.thexbyte.jyb.dto.response.RestaurantDTO;
import com.thexbyte.jyb.entity.Restaurant;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.exception.BadRequestException;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.exception.UnauthorizedActionException;
import com.thexbyte.jyb.repository.RestaurantRepository;
import com.thexbyte.jyb.service.CloudinaryService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.util.UUID;

@Service
@RequiredArgsConstructor
public class RestaurantServiceImpl {

    private final RestaurantRepository restaurantRepository;
    private final CloudinaryService cloudinaryService;

    @Transactional
    public RestaurantDTO createRestaurant(User owner, CreateRestaurantRequest request) {
        if (restaurantRepository.existsByOwner(owner)) {
            throw new BadRequestException("You already have a registered restaurant. Contact admin to add more.");
        }
        Restaurant restaurant = Restaurant.builder()
                .owner(owner)
                .name(request.getName())
                .description(request.getDescription())
                .cuisineType(request.getCuisineType())
                .address(request.getAddress())
                .city(request.getCity())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .openingHours(request.getOpeningHours())
                .build();
        return RestaurantDTO.fromRestaurant(restaurantRepository.save(restaurant));
    }

    @Transactional(readOnly = true)
    public RestaurantDTO getRestaurant(UUID id) {
        // Use JOIN FETCH to load owner eagerly
        Restaurant restaurant = restaurantRepository.findByIdWithOwner(id)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));
        return RestaurantDTO.fromRestaurant(restaurant);
    }

    @Transactional(readOnly = true)
    public Page<RestaurantDTO> listVerifiedRestaurants(String city, String cuisineType, Pageable pageable) {
        // Keep session open while mapping to DTO (avoids LazyInitializationException)
        if (city != null && cuisineType != null) {
            return restaurantRepository.findByCityAndCuisineTypeAndIsVerifiedTrue(city, cuisineType, pageable)
                    .map(RestaurantDTO::fromRestaurant);
        } else if (city != null) {
            return restaurantRepository.findByCityAndIsVerifiedTrue(city, pageable)
                    .map(RestaurantDTO::fromRestaurant);
        } else if (cuisineType != null) {
            return restaurantRepository.findByCuisineTypeAndIsVerifiedTrue(cuisineType, pageable)
                    .map(RestaurantDTO::fromRestaurant);
        } else {
            return restaurantRepository.findByIsVerifiedTrue(pageable)
                    .map(RestaurantDTO::fromRestaurant);
        }
    }

    @Transactional
    public RestaurantDTO updateRestaurant(UUID id, User owner, CreateRestaurantRequest request) {
        Restaurant restaurant = getOwnerRestaurant(id, owner);
        restaurant.setName(request.getName());
        restaurant.setDescription(request.getDescription());
        restaurant.setCuisineType(request.getCuisineType());
        restaurant.setAddress(request.getAddress());
        restaurant.setCity(request.getCity());
        restaurant.setLatitude(request.getLatitude());
        restaurant.setLongitude(request.getLongitude());
        restaurant.setOpeningHours(request.getOpeningHours());
        return RestaurantDTO.fromRestaurant(restaurantRepository.save(restaurant));
    }

    @Transactional
    public RestaurantDTO setOpenStatus(UUID id, User owner, boolean isOpen) {
        Restaurant restaurant = getOwnerRestaurant(id, owner);
        restaurant.setIsOpen(isOpen);
        return RestaurantDTO.fromRestaurant(restaurantRepository.save(restaurant));
    }

    @Transactional
    public RestaurantDTO uploadLogo(UUID id, User owner, MultipartFile file) {
        Restaurant restaurant = getOwnerRestaurant(id, owner);
        String url = cloudinaryService.uploadFile(file, "jyb/restaurants/logos");
        restaurant.setLogoUrl(url);
        return RestaurantDTO.fromRestaurant(restaurantRepository.save(restaurant));
    }

    @Transactional
    public RestaurantDTO uploadCoverImage(UUID id, User owner, MultipartFile file) {
        Restaurant restaurant = getOwnerRestaurant(id, owner);
        String url = cloudinaryService.uploadFile(file, "jyb/restaurants/covers");
        restaurant.setCoverImageUrl(url);
        return RestaurantDTO.fromRestaurant(restaurantRepository.save(restaurant));
    }

    // Helper: verify ownership using join-fetched entity to avoid lazy proxy issues
    private Restaurant getOwnerRestaurant(UUID id, User owner) {
        Restaurant restaurant = restaurantRepository.findByIdWithOwner(id)
                .orElseThrow(() -> new ResourceNotFoundException("Restaurant not found"));
        if (!restaurant.getOwner().getId().equals(owner.getId())) {
            throw new UnauthorizedActionException("You do not own this restaurant.");
        }
        return restaurant;
    }
}