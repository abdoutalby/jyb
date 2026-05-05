# XFIGHTER Authentication & Authorization System

## Overview

Enterprise-grade authentication and authorization system built on **Spring Boot 4.x**, **Spring Security 6**, and **JWT (JSON Web Tokens)**. Implements OAuth2-inspired token management with refresh token rotation, role-based access control (RBAC), and comprehensive user lifecycle management.

## Architecture

### Security Flow

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐     ┌─────────────┐
│   Client    │────▶│   Login      │────▶│  Generate   │────▶│   Return    │
│             │     │  Endpoint    │     │   Tokens    │     │  Tokens     │
└─────────────┘     └──────────────┘     └─────────────┘     └─────────────┘
       │                                                    │
       │         ┌──────────────┐                           │
       │         │  Access JWT  │◀──── 15 min validity    │
       │         │  (Stateless) │                           │
       │         └──────────────┘                           │
       │                                                    │
       │         ┌──────────────┐                           │
       │         │ Refresh Token│◀──── 7 days validity     │
       │         │  (Database)  │                           │
       │         └──────────────┘                           │
       │                                                    │
       ▼                                                    │
┌─────────────┐                                             │
│  Protected  │◀───────────── Bearer <JWT> ─────────────────┘
│   Resource  │                    │
└─────────────┘                    │
                                   │
                          ┌────────┴────────┐
                          │  JWT Expired?   │
                          └────────┬────────┘
                                   │
                    ┌──────────────┼──────────────┐
                    │ YES          │              │ NO
                    ▼              │              ▼
            ┌──────────────┐       │      ┌──────────────┐
            │  POST /refresh│◀──────┘      │   Access     │
            │   Token     │              │  Granted     │
            └──────────────┘              └──────────────┘
                   │
                   ▼
        ┌────────────────────┐
        │  Token Rotation:   │
        │  • Delete old RT   │
        │  • Create new RT   │
        │  • Return new JWT  │
        └────────────────────┘
```

---

## Token Specifications

### Access Token (JWT)

| Property | Value |
|----------|-------|
| **Type** | JWT (HS256) |
| **Duration** | 15 minutes |
| **Storage** | Client-side (memory) |
| **Payload** | `sub` (email), `userId`, `role`, `iat`, `exp` |
| **Transmission** | `Authorization: Bearer <token>` |

### Refresh Token

| Property | Value |
|----------|-------|
| **Type** | UUID v4 |
| **Duration** | 7 days |
| **Storage** | Database (hashed) |
| **Unique Per** | User (single active token policy) |
| **Rotation** | Yes (new token on each refresh) |

---

## API Endpoints

### Authentication Endpoints

#### 1. User Registration
```http
POST /api/auth/register
Content-Type: application/json

{
    "email": "user@example.com",
    "password": "SecurePass123!",
    "fullName": "John Doe",
    "phoneNumber": "+1234567890",
    "role": "FIGHTER",
    "category": "Middleweight"
}
```

**Response (201 Created):**
```json
{
    "success": true,
    "message": "User registered successfully",
    "data": {
        "id": "uuid",
        "email": "user@example.com",
        "role": "FIGHTER",
        "isVerified": false,
        "isActive": true
    }
}
```

> **Note:** Public registration creates unverified users. System users (ADMIN, ORGANIZER, CLUB, COACH, FIGHTER) created by privileged users are auto-verified.

---

#### 2. User Login
```http
POST /api/auth/login
Content-Type: application/json

{
    "email": "user@example.com",
    "password": "SecurePass123!"
}
```

**Response (200 OK):**
```json
{
    "success": true,
    "message": "User authenticated successfully",
    "data": {
        "accessToken": "eyJhbGciOiJIUzI1NiIs...",
        "refreshToken": "550e8400-e29b-41d4-a716-446655440000",
        "role": "FIGHTER",
        "userId": "uuid"
    }
}
```

**Business Rules:**
- Unverified accounts cannot login
- Inactive accounts cannot login
- **DISABLED users cannot login** (blocked by authentication system)
- Each login generates a new refresh token (replaces any existing)

---

#### 3. Token Refresh
```http
POST /api/auth/refresh
Content-Type: application/json

{
    "refreshToken": "550e8400-e29b-41d4-a716-446655440000"
}
```

**Response (200 OK):**
```json
{
    "success": true,
    "message": "Token refreshed successfully",
    "data": {
        "accessToken": "eyJhbGciOiJIUzI1NiIs...NEW",
        "refreshToken": "6ba7b810-9dad-11d1-80b4-00c04fd430c8",
        "role": "FIGHTER",
        "userId": "uuid"
    }
}
```

**Security Features:**
- ✅ **Token Rotation**: Old refresh token invalidated, new one issued
- ✅ **Expiration Check**: Expired tokens auto-deleted from DB
- ✅ **Not Found Handling**: Returns 401 if token doesn't exist

---

#### 4. Get Current User
```http
GET /api/auth/me
Authorization: Bearer <access_token>
```

**Response (200 OK):**
```json
{
    "success": true,
    "message": "Current user retrieved",
    "data": {
        "id": "uuid",
        "email": "user@example.com",
        "fullName": "John Doe",
        "role": "FIGHTER",
        "isVerified": true,
        "isActive": true
    }
}
```

---

## Role-Based User Creation

### Hierarchy & Privileges

```
SUPER_ADMIN (auto-created)
    └── Create: ADMIN, ORGANIZER

ADMIN
    └── Create: ORGANIZER
    └── Verify: Any user type
    └── Manage: System settings

ORGANIZER
    └── Create: CLUB, COACH, FIGHTER (auto-verified)
    └── Verify: CLUB

CLUB
    └── Verify: FIGHTER (own club only)
    └── Manage: Club membership

COACH
    └── Request: Train fighters (same club)

FIGHTER
    └── Request: Join club
    └── Request: Have coach
```

### Privileged Creation Endpoints

| Endpoint | Creator | Creates | Auto-Verified |
|----------|---------|---------|---------------|
| `POST /api/admin/create-admin` | SUPER_ADMIN, ADMIN | ADMIN | ✅ Yes |
| `POST /api/admin/create-organizer` | SUPER_ADMIN, ADMIN | ORGANIZER | ✅ Yes |
| `POST /api/organizer/create-club` | ORGANIZER | CLUB | ✅ Yes |
| `POST /api/organizer/create-coach` | ORGANIZER | COACH | ✅ Yes |
| `POST /api/organizer/create-fighter` | ORGANIZER | FIGHTER | ✅ Yes |

**Example: ORGANIZER creating a FIGHTER**
```http
POST /api/organizer/create-fighter
Authorization: Bearer <organizer_jwt>
Content-Type: application/json

{
    "email": "fighter@example.com",
    "password": "FighterPass123!",
    "fullName": "Mike Tyson",
    "phoneNumber": "+1234567890",
    "clubId": "club-uuid",
    "coachId": "coach-uuid",
    "weight": 85.5,
    "category": "Heavyweight"
}
```

---

## User Status Lifecycle

The system implements a comprehensive status workflow for all user types:

### Status Values

| Status | Description | Can Login? |
|--------|-------------|------------|
| `NODOCS` | Initial state after registration, documents not uploaded | ✅ Yes (to upload docs) |
| `PENDING` | Documents uploaded, awaiting admin review | ✅ Yes (to check status) |
| `ACTIVE` | Verified and approved user | ✅ Yes |
| `REFUSED` | Documents rejected, needs resubmission | ✅ Yes (to resubmit) |
| `DISABLED` | Account blocked/suspended by admin | ❌ **No** |

### Status Flow Diagram

```
┌─────────┐    upload docs     ┌──────────┐    admin approve    ┌─────────┐
│  NODOCS │ ──────────────────▶ │  PENDING  │ ───────────────────▶ │  ACTIVE │
│ (new)   │                    │ (review)  │                    │ (ok)    │
└─────────┘                    └──────────┘                    └─────────┘
       │                            │                              │
       │                            │ admin reject                   │ admin
       │                            ▼                              │ disable
       │                      ┌──────────┐                         ▼
       │                      │ REFUSED  │ ◀──────────────────  ┌─────────┐
       │                      │ (fix)    │    resubmit docs     │ DISABLED│
       │                      └──────────┘                       │ (block) │
       │                            │                          └─────────┘
       └────────────────────────────┘                              │
                    (update docs)                                 ▼
                                                            (admin activate)
```

### Login Response by Status

```json
// NODOCS status
{
    "status": "NODOCS",
    "message": "Please upload your documents to complete registration."
}

// PENDING status
{
    "status": "PENDING",
    "message": "Your account is under review. Please wait for admin approval."
}

// REFUSED status
{
    "status": "REFUSED",
    "message": "Your registration has been rejected. Reason: {rejectionNote}"
}

// DISABLED status
{
    "error": "Your account has been blocked. Contact admin for assistance."
}
// ❌ No tokens returned - user cannot login

// ACTIVE status
{
    "status": "ACTIVE",
    "message": "Login successful."
}
```

---

## Admin Status Management

### Admin User Creation

When **SUPER_ADMIN** creates an admin, the status is automatically set to `ACTIVE`:

```http
POST /api/admin
Authorization: Bearer <super_admin_jwt>
Content-Type: application/json

{
    "email": "admin@example.com",
    "password": "AdminPass123!",
    "fullName": "John Admin",
    "phoneNumber": "+1234567890"
}
```

**Auto-Applied Fields:**
- `status`: `ACTIVE`
- `isActive`: `true`
- `isVerified`: `true`

### Admin Status Endpoints (SUPER_ADMIN only)

#### Activate Admin
```http
PUT /api/admin/{id}/activate
Authorization: Bearer <super_admin_jwt>
```

**Effects:**
- Status → `ACTIVE`
- `isActive` → `true`
- `isVerified` → `true`
- Clears any `rejectionNote`

#### Deactivate Admin
```http
PUT /api/admin/{id}/deactivate
Authorization: Bearer <super_admin_jwt>
```

**Effects:**
- Status → `DISABLED`
- `isActive` → `false`
- User **cannot login** (authentication blocked)
- Self-deactivation prevention: Cannot deactivate yourself

### Admin Self-Service Endpoints

Admins can manage their own profile using token-based endpoints (no ID required):

```http
# Get my profile
GET /api/admin/me

# Update my profile
PUT /api/admin/me

# Change my password
PUT /api/admin/me/password

# Change my email
PUT /api/admin/me/email
```

---

## Verification System

### Verification Chain

1. **ORGANIZER creates CLUB** → CLUB is auto-verified (verifiedBy=ORGANIZER)
2. **ORGANIZER verifies CLUB** → Explicit verification endpoint
3. **CLUB verifies FIGHTER** → Only fighters belonging to that club

### Verification Endpoints

```http
# ORGANIZER verifies CLUB
PUT /api/organizer/verify-club/{clubId}
Authorization: Bearer <organizer_jwt>

# CLUB verifies FIGHTER
PUT /api/club/verify-fighter/{fighterId}
Authorization: Bearer <club_jwt>
```

**Verification Record:**
- `verifiedBy`: User who performed verification
- `verifiedAt`: Timestamp
- `isVerified`: Boolean flag

---

## Security Mechanisms

### 1. Password Security
- **Algorithm**: BCrypt (adaptive hashing, cost factor 10+)
- **Storage**: Never plain text, only hash
- **Validation**: Minimum 8 characters, complexity enforced

### 2. Token Security
- **JWT Secret**: Environment variable, minimum 256 bits
- **Token Binding**: Tokens user-specific and non-transferable
- **Rotation**: Refresh tokens single-use (rotation on every refresh)

### 3. Session Management
- **Single Session Policy**: One refresh token per user
- **Logout**: Deletes refresh token from database
- **Auto-cleanup**: Expired tokens removed on validation attempt

### 4. Access Control
```java
@PreAuthorize("hasRole('ADMIN')")
@PreAuthorize("hasAnyRole('ADMIN', 'ORGANIZER')")
@PreAuthorize("@securityUtils.isClubOwner(#fighterId, authentication)")
```

---

## Error Handling

### Standard Error Response
```json
{
    "success": false,
    "message": "Descriptive error message",
    "errors": {
        "field": "specific field error",
        "global": "general error"
    }
}
```

### Common HTTP Status Codes

| Status | Scenario |
|--------|----------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request (validation errors) |
| 401 | Unauthorized (invalid/missing JWT) |
| 403 | Forbidden (insufficient privileges) |
| 404 | Resource Not Found |
| 409 | Conflict (duplicate email, duplicate request) |
| 422 | Unprocessable Entity (business rule violation) |
| 500 | Internal Server Error |

---

## Client Implementation Guide

### Token Storage Strategy
```javascript
// Recommended: Memory-only for access token
let accessToken = null;

// Optional: Secure httpOnly cookie for refresh token
// Or: Encrypted localStorage (understand risks)
```

### Axios Interceptor Example
```javascript
axios.interceptors.response.use(
    (response) => response,
    async (error) => {
        const originalRequest = error.config;
        
        if (error.response.status === 401 && !originalRequest._retry) {
            originalRequest._retry = true;
            
            const refreshToken = getRefreshToken();
            const response = await axios.post('/api/auth/refresh', {
                refreshToken
            });
            
            accessToken = response.data.data.accessToken;
            storeRefreshToken(response.data.data.refreshToken);
            
            originalRequest.headers['Authorization'] = 'Bearer ' + accessToken;
            return axios(originalRequest);
        }
        return Promise.reject(error);
    }
);
```

### Token Expiration Handling
```javascript
// Check token expiration before request
function isTokenExpired(token) {
    const payload = JSON.parse(atob(token.split('.')[1]));
    return payload.exp * 1000 < Date.now();
}

// Proactive refresh (optional optimization)
if (isTokenExpiringSoon(accessToken)) {
    await refreshToken();
}
```

---

## Database Schema

### users table
```sql
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    phone_number VARCHAR(50),
    role VARCHAR(50) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    created_by_id VARCHAR(36),
    verified_by_id VARCHAR(36),
    verified_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by_id) REFERENCES users(id),
    FOREIGN KEY (verified_by_id) REFERENCES users(id)
);
```

### refresh_tokens table
```sql
CREATE TABLE refresh_tokens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    token VARCHAR(255) UNIQUE NOT NULL,
    user_id VARCHAR(36) NOT NULL,
    expiry_date TIMESTAMP NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

---

## Environment Configuration

### Required Variables
```bash
# Database
MYSQL_ROOT_PASSWORD=secure_root_password
MYSQL_DATABASE=xfighter_db
SPRING_DATASOURCE_URL=jdbc:mysql://localhost:3306/xfighter_db
SPRING_DATASOURCE_USERNAME=root
SPRING_DATOSOURCE_PASSWORD=secure_password

# JWT (min 32 bytes base64 encoded)
JWT_SECRET=your_base64_encoded_secret_here

# Superuser (auto-created on startup)
SUPERUSER_EMAIL=admin@xfighter.com
SUPERUSER_PASSWORD=SuperSecurePass123!
SUPERUSER_FULLNAME=System Administrator
SUPERUSER_PHONE=+1234567890
```

---

## Testing Guide

### 1. Superuser Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@xfighter.com","password":"SuperSecurePass123!"}'
```

### 2. Create Role Hierarchy
```bash
# 1. Superuser → Create ADMIN
# 2. ADMIN → Create ORGANIZER  
# 3. ORGANIZER → Create CLUB, COACH, FIGHTER
```

### 3. Token Refresh Flow
```bash
# Login
curl -X POST http://localhost:8080/api/auth/login ...

# Use access token (15 min)
curl -H "Authorization: Bearer <access_token>" ...

# Refresh before expiry
curl -X POST http://localhost:8080/api/auth/refresh \
  -H "Content-Type: application/json" \
  -d '{"refreshToken":"<refresh_token>"}'

# Use new access token
curl -H "Authorization: Bearer <new_access_token>" ...
```

---

## Security Checklist

- [ ] JWT secret is strong (256+ bits) and environment-based
- [ ] HTTPS enforced in production
- [ ] CORS properly configured (not `*` in production)
- [ ] Rate limiting implemented on auth endpoints
- [ ] Password complexity enforced
- [ ] Failed login attempts logged and rate-limited
- [ ] Refresh tokens stored securely (httpOnly cookies preferred)
- [ ] Token expiration times appropriate for use case
- [ ] Database connections encrypted (SSL/TLS)
- [ ] Secrets not committed to version control

---

## Team Notes

### Frontend Developers
- Store access token in memory (React Context/Redux/Vuex)
- Implement automatic token refresh via interceptor
- Handle 401/403 gracefully (redirect to login)

### Mobile Developers
- Use secure storage (Keychain iOS / Keystore Android)
- Implement biometric authentication as optional layer
- Handle offline token expiration scenarios

### Backend Developers
- All endpoints secured by default (whitelist public)
- Use `@PreAuthorize` for fine-grained access control
- Log security events (login failures, token anomalies)

### DevOps
- Rotate JWT secrets periodically
- Monitor refresh token database growth
- Enable SSL/TLS at load balancer level

---

**Document Version:** 1.0  
**Last Updated:** April 2026  
**Maintained By:** XFIGHTER Backend Team
