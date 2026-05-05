package com.thexbyte.jyb.controller;

import com.thexbyte.jyb.dto.ApiResponse;
import com.thexbyte.jyb.dto.request.CreateCategoryRequest;
import com.thexbyte.jyb.dto.request.CreateMenuItemRequest;
import com.thexbyte.jyb.dto.response.CategoryDTO;
import com.thexbyte.jyb.dto.response.MenuCategoryDTO;
import com.thexbyte.jyb.dto.response.MenuItemDTO;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.service.impl.MenuServiceImpl;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/restaurants")
@RequiredArgsConstructor
@Tag(name = "Menu", description = "Manage restaurant menu categories and items")
public class MenuController {

    private final MenuServiceImpl menuService;

    @GetMapping("/{restaurantId}/menu")
    @Operation(summary = "Get full menu (public)", description = "Returns all active categories with available items.")
    public ResponseEntity<ApiResponse<List<MenuCategoryDTO>>> getMenu(
            @PathVariable UUID restaurantId, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success(menuService.getMenu(restaurantId), req.getRequestURI()));
    }

    @PostMapping("/menu/categories")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Create menu category")
    public ResponseEntity<ApiResponse<CategoryDTO>> createCategory(
            @Valid @RequestBody CreateCategoryRequest request,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Category created", menuService.createCategory(owner, request), req.getRequestURI()));
    }

    @DeleteMapping("/menu/categories/{categoryId}")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Delete menu category")
    public ResponseEntity<ApiResponse<Void>> deleteCategory(
            @PathVariable Long categoryId,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        menuService.deleteCategory(categoryId, owner);
        return ResponseEntity.ok(ApiResponse.success("Category deleted", req.getRequestURI()));
    }

    @PostMapping("/menu/items")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Create menu item")
    public ResponseEntity<ApiResponse<MenuItemDTO>> createMenuItem(
            @Valid @RequestBody CreateMenuItemRequest request,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Menu item created", menuService.createMenuItem(owner, request), req.getRequestURI()));
    }

    @PutMapping("/menu/items/{itemId}")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Update menu item")
    public ResponseEntity<ApiResponse<MenuItemDTO>> updateMenuItem(
            @PathVariable UUID itemId,
            @Valid @RequestBody CreateMenuItemRequest request,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Menu item updated", menuService.updateMenuItem(itemId, owner, request), req.getRequestURI()));
    }

    @DeleteMapping("/menu/items/{itemId}")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Delete menu item")
    public ResponseEntity<ApiResponse<Void>> deleteMenuItem(
            @PathVariable UUID itemId,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        menuService.deleteMenuItem(itemId, owner);
        return ResponseEntity.ok(ApiResponse.success("Menu item deleted", req.getRequestURI()));
    }

    @PatchMapping("/menu/items/{itemId}/availability")
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Toggle menu item availability")
    public ResponseEntity<ApiResponse<MenuItemDTO>> setAvailability(
            @PathVariable UUID itemId,
            @RequestParam boolean available,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Availability updated", menuService.setItemAvailability(itemId, owner, available), req.getRequestURI()));
    }

    @PostMapping(value = "/menu/items/{itemId}/image", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @SecurityRequirement(name = "bearerAuth")
    @Operation(summary = "Upload menu item image")
    public ResponseEntity<ApiResponse<MenuItemDTO>> uploadItemImage(
            @PathVariable UUID itemId,
            @RequestParam("file") MultipartFile file,
            @AuthenticationPrincipal User owner, HttpServletRequest req) {
        return ResponseEntity.ok(ApiResponse.success("Image uploaded", menuService.uploadItemImage(itemId, owner, file), req.getRequestURI()));
    }
}
