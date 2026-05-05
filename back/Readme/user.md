# User API Documentation

## Overview
The User API provides endpoints for managing users in the XFighter system with role-based access control and hierarchical privileges.

## Base URL
```
/api/users
```

## Authentication
All endpoints require JWT authentication. Include the token in the Authorization header:
```
Authorization: Bearer <your_jwt_token>
```

## Role Hierarchy & Permissions

### SUPER_ADMIN
- **Full access** to all users regardless of who created them
- Can view, activate, deactivate, verify, and delete any user
- Can access all roles and endpoints

### ADMIN
- Can only view/modify users they **created**
- Can access: ORGANIZER, CLUB, COACH, FIGHTER, REFEREE, USER
- **Cannot** access: SUPER_ADMIN, ADMIN (including themselves)
- Endpoints: All except can only see users they created

### ORGANIZER
- Can only view/modify users they **created**
- Can access: CLUB, COACH, FIGHTER, REFEREE, USER
- **Cannot** access: SUPER_ADMIN, ADMIN, ORGANIZER
- Endpoints: All except can only see users they created

---

## API Endpoints

### 1. Get All Users
Retrieves a paginated list of users based on the current user's role and hierarchy.

```http
GET /api/users?page=0&size=10&sort=createdAt,desc
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| page | Integer | Page number (0-based) |
| size | Integer | Number of items per page |
| sort | String | Sort field and direction (e.g., `createdAt,desc`) |

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER

**Response:**
```json
{
  "success": true,
  "message": "Users retrieved successfully",
  "data": {
    "content": [
      {
        "id": "uuid",
        "email": "user@example.com",
        "fullName": "John Doe",
        "phoneNumber": "+1234567890",
        "role": "FIGHTER",
        "isActive": true,
        "isVerified": true,
        "createdById": "admin-uuid",
        "verifiedById": "admin-uuid",
        "createdAt": "2026-04-19T07:00:00"
      }
    ],
    "totalElements": 50,
    "totalPages": 5,
    "size": 10,
    "number": 0
  },
  "path": "/api/users"
}
```

---

### 2. Get User by ID
Retrieves a specific user by their UUID.

```http
GET /api/users/{id}
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| id | UUID | User's unique identifier |

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER (only if they created the user)

**Response:**
```json
{
  "success": true,
  "message": "User retrieved successfully",
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "fullName": "John Doe",
    "phoneNumber": "+1234567890",
    "role": "FIGHTER",
    "isActive": true,
    "isVerified": true,
    "createdById": "admin-uuid",
    "verifiedById": "admin-uuid",
    "createdAt": "2026-04-19T07:00:00"
  },
  "path": "/api/users/{id}"
}
```

**Error Response (403):**
```json
{
  "success": false,
  "message": "You don't have permission to view this user",
  "path": "/api/users/{id}"
}
```

---

### 3. Get User by Email
Retrieves a user by their email address.

```http
GET /api/users/email/{email}
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| email | String | User's email address |

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER (only if they created the user)

---

### 4. Get Users by Role
Retrieves users filtered by specific role.

```http
GET /api/users/role/{role}?page=0&size=10
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| role | Enum | Role name: SUPER_ADMIN, ADMIN, ORGANIZER, CLUB, COACH, FIGHTER, REFEREE, USER |

**Access:** SUPER_ADMIN (all roles), ADMIN (lower roles only), ORGANIZER (lower roles only)

**Example:**
```http
GET /api/users/role/FIGHTER
```

**Note:** ADMIN cannot query for ADMIN or SUPER_ADMIN roles. ORGANIZER cannot query for ADMIN, SUPER_ADMIN, or ORGANIZER roles.

---

### 5. Get Active Users
Retrieves all active users accessible to the current user.

```http
GET /api/users/active?page=0&size=10
```

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER

---

### 6. Get Inactive Users
Retrieves all inactive users accessible to the current user.

```http
GET /api/users/inactive?page=0&size=10
```

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER

---

### 7. Get Verified Users
Retrieves all verified users accessible to the current user.

```http
GET /api/users/verified?page=0&size=10
```

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER

---

### 8. Get Unverified Users
Retrieves all unverified users accessible to the current user.

```http
GET /api/users/unverified?page=0&size=10
```

**Access:** SUPER_ADMIN, ADMIN, ORGANIZER

---

### 9. Activate User
Activates a user account.

```http
POST /api/users/{id}/activate
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| id | UUID | User's unique identifier |

**Access:** 
- SUPER_ADMIN: Any user
- ADMIN: Only users they created with lower roles
- ORGANIZER: Only users they created with lower roles

**Response:**
```json
{
  "success": true,
  "message": "User activated successfully",
  "path": "/api/users/{id}/activate"
}
```

---

### 10. Deactivate User
Deactivates a user account.

```http
POST /api/users/{id}/deactivate
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| id | UUID | User's unique identifier |

**Access:** 
- SUPER_ADMIN: Any user
- ADMIN: Only users they created with lower roles
- ORGANIZER: Only users they created with lower roles

---

### 11. Verify User
Verifies a user account.

```http
POST /api/users/{id}/verify
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| id | UUID | User's unique identifier |

**Access:** 
- SUPER_ADMIN: Any user
- ADMIN: Only users they created with lower roles
- ORGANIZER: Only users they created with lower roles

---

### 12. Delete User
Permanently deletes a user.

```http
DELETE /api/users/{id}
```

**Path Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| id | UUID | User's unique identifier |

**Access:** 
- SUPER_ADMIN: Any user
- ADMIN: Only users they created with lower roles
- ORGANIZER: Only users they created with lower roles

**Warning:** This action cannot be undone!

---

## Error Responses

### 401 Unauthorized
```json
{
  "success": false,
  "message": "Authentication required",
  "path": "/api/users"
}
```

### 403 Forbidden
```json
{
  "success": false,
  "message": "You don't have permission to view/modify this user",
  "path": "/api/users/{id}"
}
```

### 404 Not Found
```json
{
  "success": false,
  "message": "User not found",
  "path": "/api/users/{id}"
}
```

---

## User Hierarchy Examples

### Example 1: SUPER_ADMIN View
```
SUPER_ADMIN (id: 1)
├── ADMIN (id: 2, createdBy: 1)
│   ├── ORGANIZER (id: 3, createdBy: 2)
│   │   └── FIGHTER (id: 4, createdBy: 3)
│   └── ORGANIZER (id: 5, createdBy: 2)
│       └── COACH (id: 6, createdBy: 5)
└── ADMIN (id: 7, createdBy: 1)
    └── REFEREE (id: 8, createdBy: 7)

SUPER_ADMIN sees: All 8 users
```

### Example 2: ADMIN View
```
ADMIN (id: 2) sees:
├── ORGANIZER (id: 3, createdBy: 2) ✓
│   └── FIGHTER (id: 4, createdBy: 3) ✓
├── ORGANIZER (id: 5, createdBy: 2) ✓
│   └── COACH (id: 6, createdBy: 5) ✓

ADMIN (id: 2) does NOT see:
├── SUPER_ADMIN (id: 1) ✗
├── ADMIN (id: 7) ✗ (different admin)
├── REFEREE (id: 8, createdBy: 7) ✗ (created by different admin)
```

### Example 3: ORGANIZER View
```
ORGANIZER (id: 3) sees:
└── FIGHTER (id: 4, createdBy: 3) ✓

ORGANIZER (id: 3) does NOT see:
├── SUPER_ADMIN (id: 1) ✗
├── ADMIN (id: 2) ✗
├── ORGANIZER (id: 5) ✗
├── COACH (id: 6) ✗ (created by different organizer)
```

---

## Best Practices

1. **Always check `createdById`** in responses to understand the user hierarchy
2. **Use pagination** for large user lists (default size is 20)
3. **Handle 403 errors gracefully** - users may try to access resources outside their hierarchy
4. **Verify user status** before allowing sensitive operations
5. **Use appropriate sorting** - `createdAt,desc` shows newest users first

---

## Related APIs

- [Admin API](./admin.md) - Create ADMIN and ORGANIZER users
- [Authentication API](./auth.md) - Login, register, logout
