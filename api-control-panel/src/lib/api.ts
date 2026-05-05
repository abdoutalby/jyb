import { apiRequest, pageableQuery, type PageQuery } from "./api-client";
import type {
  AuthResponse, LoginRequest, RegisterCustomerRequest, RegisterDriverRequest,
  RegisterRestaurantOwnerRequest, UserDTO, RestaurantDTO, CreateRestaurantRequest,
  MenuCategoryDTO, MenuItemDTO, CreateMenuItemRequest, CategoryDTO, CreateCategoryRequest,
  OrderDTO, UpdateOrderStatusRequest, OrderStatus, UserRole, AddressDTO, ReviewDTO,
  DriverProfileDTO, Page,
} from "./api-types";

// ============ Auth ============
export const authApi = {
  login: (body: LoginRequest) =>
    apiRequest<AuthResponse>("/api/auth/login", { method: "POST", body, skipAuth: true }),
  registerCustomer: (body: RegisterCustomerRequest) =>
    apiRequest<AuthResponse>("/api/auth/register-customer", { method: "POST", body, skipAuth: true }),
  registerOwner: (body: RegisterRestaurantOwnerRequest) =>
    apiRequest<AuthResponse>("/api/auth/register-restaurant-owner", { method: "POST", body, skipAuth: true }),
  registerDriver: (body: RegisterDriverRequest) =>
    apiRequest<AuthResponse>("/api/auth/register-driver", { method: "POST", body, skipAuth: true }),
  logout: (refreshToken: string) =>
    apiRequest<void>("/api/auth/logout", { method: "POST", body: { refreshToken } }),
  me: () => apiRequest<UserDTO>("/api/auth/me"),
};

// ============ Admin ============
export const adminApi = {
  stats: () => apiRequest<Record<string, number>>("/api/admin/stats"),
  listUsers: (params: PageQuery & { role?: UserRole } = {}) =>
    apiRequest<Page<UserDTO>>("/api/admin/users", {
      query: { role: params.role, ...pageableQuery(params) },
    }),
  listRestaurants: (params: PageQuery = {}) =>
    apiRequest<Page<RestaurantDTO>>("/api/admin/restaurants", { query: pageableQuery(params) }),
  listOrders: (params: PageQuery & { status?: OrderStatus } = {}) =>
    apiRequest<Page<OrderDTO>>("/api/admin/orders", {
      query: { status: params.status, ...pageableQuery(params) },
    }),
  suspendUser: (id: string) =>
    apiRequest<UserDTO>(`/api/admin/users/${id}/suspend`, { method: "PUT" }),
  activateUser: (id: string) =>
    apiRequest<UserDTO>(`/api/admin/users/${id}/activate`, { method: "PUT" }),
  verifyRestaurant: (id: string) =>
    apiRequest<RestaurantDTO>(`/api/admin/restaurants/${id}/verify`, { method: "PUT" }),
  assignDriver: (orderId: string, driverId: string) =>
    apiRequest<OrderDTO>(`/api/admin/orders/${orderId}/assign-driver`, {
      method: "PUT", query: { driverId },
    }),
};

// ============ Restaurants ============
export const restaurantsApi = {
  browse: (params: PageQuery & { city?: string; cuisineType?: string } = {}) =>
    apiRequest<Page<RestaurantDTO>>("/api/restaurants", {
      query: { city: params.city, cuisineType: params.cuisineType, ...pageableQuery(params) },
    }),
  get: (id: string) => apiRequest<RestaurantDTO>(`/api/restaurants/${id}`),
  create: (body: CreateRestaurantRequest) =>
    apiRequest<RestaurantDTO>("/api/restaurants", { method: "POST", body }),
  update: (id: string, body: CreateRestaurantRequest) =>
    apiRequest<RestaurantDTO>(`/api/restaurants/${id}`, { method: "PUT", body }),
toggleOpen: (id: string, isOpen: boolean) =>
  apiRequest<RestaurantDTO>(`/api/restaurants/${id}/open-status?isOpen=${isOpen}`, { 
    method: "PATCH"
  }),
  uploadLogo: (id: string, file: File) => {
    const fd = new FormData(); fd.append("file", file);
    return apiRequest<RestaurantDTO>(`/api/restaurants/${id}/logo`, { method: "POST", formData: fd });
  },
  uploadCover: (id: string, file: File) => {
    const fd = new FormData(); fd.append("file", file);
    return apiRequest<RestaurantDTO>(`/api/restaurants/${id}/cover-image`, { method: "POST", formData: fd });
  },
};

// ============ Menu ============
export const menuApi = {
  getMenu: (restaurantId: string) =>
    apiRequest<MenuCategoryDTO[]>(`/api/restaurants/${restaurantId}/menu`),
  createCategory: (body: CreateCategoryRequest) =>
    apiRequest<CategoryDTO>("/api/restaurants/menu/categories", { method: "POST", body }),
  deleteCategory: (categoryId: number) =>
    apiRequest<void>(`/api/restaurants/menu/categories/${categoryId}`, { method: "DELETE" }),
  createItem: (body: CreateMenuItemRequest) =>
    apiRequest<MenuItemDTO>("/api/restaurants/menu/items", { method: "POST", body }),
  updateItem: (itemId: string, body: CreateMenuItemRequest) =>
    apiRequest<MenuItemDTO>(`/api/restaurants/menu/items/${itemId}`, { method: "PUT", body }),
  deleteItem: (itemId: string) =>
    apiRequest<void>(`/api/restaurants/menu/items/${itemId}`, { method: "DELETE" }),
  toggleAvailability: (itemId: string) =>
    apiRequest<MenuItemDTO>(`/api/restaurants/menu/items/${itemId}/availability`, { method: "PATCH" }),
  uploadItemImage: (itemId: string, file: File) => {
    const fd = new FormData(); fd.append("file", file);
    return apiRequest<MenuItemDTO>(`/api/restaurants/menu/items/${itemId}/image`, { method: "POST", formData: fd });
  },
};

// ============ Orders ============
export const ordersApi = {
  place: (body: unknown) => apiRequest<OrderDTO>("/api/orders", { method: "POST", body }),
  get: (id: string) => apiRequest<OrderDTO>(`/api/orders/${id}`),
  cancel: (id: string) => apiRequest<void>(`/api/orders/${id}`, { method: "DELETE" }),
  updateStatus: (id: string, body: UpdateOrderStatusRequest) =>
    apiRequest<OrderDTO>(`/api/orders/${id}/status`, { method: "PATCH", body }),
  myOrders: (p: PageQuery = {}) =>
    apiRequest<Page<OrderDTO>>("/api/orders/my", { query: pageableQuery(p) }),
  restaurantOrders: (restaurantId: string, p: PageQuery = {}) =>
    apiRequest<Page<OrderDTO>>(`/api/orders/restaurant/${restaurantId}`, { query: pageableQuery(p) }),
  available: () => apiRequest<OrderDTO[]>("/api/orders/available"),
};

// ============ Customer addresses ============
export const customerApi = {
  addresses: () => apiRequest<AddressDTO[]>("/api/customer/addresses"),
  addAddress: (body: Omit<AddressDTO, "id" | "isDefault">) =>
    apiRequest<AddressDTO>("/api/customer/addresses", { method: "POST", body }),
  setDefault: (id: string) =>
    apiRequest<AddressDTO>(`/api/customer/addresses/${id}/default`, { method: "PATCH" }),
  deleteAddress: (id: string) =>
    apiRequest<void>(`/api/customer/addresses/${id}`, { method: "DELETE" }),
};

// ============ Driver ============
export const driverApi = {
  profile: () => apiRequest<DriverProfileDTO>("/api/driver/profile"),
  myOrders: () => apiRequest<OrderDTO[]>("/api/driver/orders"),
  available: () => apiRequest<OrderDTO[]>("/api/driver/orders/available"),
  toggleAvailability: () =>
    apiRequest<DriverProfileDTO>("/api/driver/availability", { method: "PATCH" }),
  updateLocation: (latitude: number, longitude: number) =>
    apiRequest<DriverProfileDTO>("/api/driver/location", {
      method: "PATCH", query: { latitude, longitude },
    }),
};

// ============ Reviews ============
export const reviewsApi = {
  submit: (body: { rating: number; comment?: string; restaurantId?: string; driverId?: string; orderId: string }) =>
    apiRequest<ReviewDTO>("/api/reviews", { method: "POST", body }),
  myReviews: (p: PageQuery = {}) =>
    apiRequest<Page<ReviewDTO>>("/api/reviews/my", { query: pageableQuery(p) }),
  restaurantReviews: (restaurantId: string, p: PageQuery = {}) =>
    apiRequest<Page<ReviewDTO>>(`/api/reviews/restaurant/${restaurantId}`, { query: pageableQuery(p) }),
  driverReviews: (driverId: string, p: PageQuery = {}) =>
    apiRequest<Page<ReviewDTO>>(`/api/reviews/driver/${driverId}`, { query: pageableQuery(p) }),
};
