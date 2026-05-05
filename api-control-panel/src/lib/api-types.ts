// Types generated from JYB OpenAPI spec
export type UserRole = "SUPER_ADMIN" | "ADMIN" | "RESTAURANT_OWNER" | "DELIVERY_DRIVER" | "CUSTOMER";
export type UserStatus = "ACTIVE" | "INACTIVE" | "SUSPENDED";
export type OrderStatus = "PENDING" | "CONFIRMED" | "PREPARING" | "READY" | "PICKED_UP" | "DELIVERED" | "CANCELLED";
export type VehicleType = "BIKE" | "MOTORCYCLE" | "CAR";

export interface ApiResponse<T> {
  success?: boolean;
  message?: string;
  data?: T;
  errorCode?: string;
  timestamp?: string;
}

export interface Page<T> {
  content: T[];
  totalElements: number;
  totalPages: number;
  number: number;
  size: number;
  first: boolean;
  last: boolean;
  numberOfElements: number;
  empty: boolean;
}

export interface AuthResponse {
  accessToken: string;
  refreshToken: string;
  userId: string;
  role: UserRole;
  status: UserStatus;
  message?: string;
}

export interface UserDTO {
  id: string;
  email: string;
  fullName: string;
  phoneNumber: string;
  role: UserRole;
  status: UserStatus;
  createdAt: string;
  lastLoginAt?: string;
}

export interface RestaurantDTO {
  id: string;
  ownerEmail?: string;
  name: string;
  description?: string;
  logoUrl?: string;
  coverImageUrl?: string;
  cuisineType?: string;
  address: string;
  city: string;
  latitude?: number;
  longitude?: number;
  openingHours?: string;
  isOpen: boolean;
  isVerified: boolean;
  averageRating?: number;
  totalReviews?: number;
  createdAt: string;
}

export interface CreateRestaurantRequest {
  name: string;
  description?: string;
  cuisineType?: string;
  address: string;
  city: string;
  latitude?: number;
  longitude?: number;
  openingHours?: string;
}

export interface MenuItemDTO {
  id: string;
  categoryId: number;
  categoryName?: string;
  name: string;
  description?: string;
  price: number;
  imageUrl?: string;
  isAvailable: boolean;
  preparationTimeMinutes?: number;
}

export interface CreateMenuItemRequest {
  categoryId: number;
  name: string;
  description?: string;
  price: number;
  preparationTimeMinutes?: number;
}

export interface CategoryDTO {
  id: number;
  name: string;
  description?: string;
  displayOrder?: number;
  isActive?: boolean;
}

export interface CreateCategoryRequest {
  restaurantId: string;
  name: string;
  description?: string;
  displayOrder?: number;
}

export interface MenuCategoryDTO {
  categoryId: number;
  categoryName: string;
  categoryDescription?: string;
  displayOrder?: number;
  items: MenuItemDTO[];
}

export interface OrderItemDTO {
  id: number;
  itemName: string;
  quantity: number;
  unitPrice: number;
  lineTotal: number;
  specialRequests?: string;
}

export interface OrderDTO {
  id: string;
  customerId: string;
  customerName?: string;
  restaurantId: string;
  restaurantName?: string;
  driverId?: string;
  driverName?: string;
  status: OrderStatus;
  deliveryStreet?: string;
  deliveryCity?: string;
  deliveryPostalCode?: string;
  subtotal: number;
  deliveryFee: number;
  total: number;
  isPaid: boolean;
  specialInstructions?: string;
  estimatedDeliveryAt?: string;
  deliveredAt?: string;
  createdAt: string;
  updatedAt: string;
  items: OrderItemDTO[];
}

export interface UpdateOrderStatusRequest {
  status: OrderStatus;
}

export interface AddressDTO {
  id: string;
  label?: string;
  street: string;
  city: string;
  postalCode?: string;
  latitude?: number;
  longitude?: number;
  isDefault: boolean;
}

export interface ReviewDTO {
  id: string;
  rating: number;
  comment?: string;
  createdAt: string;
  customerName?: string;
  restaurantId?: string;
  driverId?: string;
}

export interface DriverProfileDTO {
  userId: string;
  fullName: string;
  vehicleType: VehicleType;
  licenseNumber?: string;
  zone?: string;
  isAvailable: boolean;
  currentLatitude?: number;
  currentLongitude?: number;
  averageRating?: number;
  totalDeliveries?: number;
}

export interface LoginRequest { email: string; password: string; }
export interface RegisterCustomerRequest { email: string; password: string; fullName: string; phoneNumber: string; }
export interface RegisterRestaurantOwnerRequest { email: string; password: string; fullName: string; phoneNumber: string; }
export interface RegisterDriverRequest {
  email: string; password: string; fullName: string; phoneNumber: string;
  vehicleType: VehicleType; licenseNumber?: string; zone?: string;
}
