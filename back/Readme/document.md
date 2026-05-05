# XFIGHTER Document Management System

## Overview

Secure document upload and management system integrated with **Cloudinary** cloud storage. Supports ID cards, profile images, medical certificates, and licenses for Fighters and Referees with configurable file validation and security controls.

---

## Features

- **File Validation**: Size limits, type restrictions, filename sanitization
- **Cloudinary Integration**: Auto resource type detection, private storage for sensitive docs
- **Role-Based Access**: Fighters and Referees can only manage their own documents
- **Automatic Cleanup**: Old files deleted when uploading replacements
- **Security**: Private uploads for sensitive documents, public only for profile images

---

## File Configuration

### Size Limits

| Document Type | Max Size | Max Size (Human) |
|---------------|----------|------------------|
| Profile Image | 204,800 bytes | 200 KB |
| ID Card | 1,048,576 bytes | 1 MB |
| Medical Certificate | 2,097,152 bytes | 2 MB |
| Federal License | 1,048,576 bytes | 1 MB |
| License (Referee) | 1,048,576 bytes | 1 MB |

### Allowed File Types

| Document Type | Allowed MIME Types |
|---------------|-------------------|
| Profile Image | `image/jpeg`, `image/png` |
| ID Card | `image/jpeg`, `image/png`, `application/pdf` |
| Medical Certificate | `image/jpeg`, `image/png`, `application/pdf` |
| Federal License | `image/jpeg`, `image/png`, `application/pdf` |
| License (Referee) | `image/jpeg`, `image/png`, `application/pdf` |

### Configuration (application.properties)

```properties
# Profile image (200KB max)
file.profile.max-size=204800
file.profile.allowed-types=image/jpeg,image/png

# ID card (1MB max)
file.id.max-size=1048576
file.id.allowed-types=image/jpeg,image/png,application/pdf

# Medical certificate (2MB max)
file.medical.max-size=2097152
file.medical.allowed-types=image/jpeg,image/png,application/pdf

# Licenses (1MB max)
file.license.max-size=1048576
file.license.allowed-types=image/jpeg,image/png,application/pdf
```

---

## API Endpoints

### Get My Documents

Retrieve all document URLs for the authenticated user.

```http
GET /api/documents/me
Authorization: Bearer <access_token>
```

**Response (200 OK):**
```json
{
    "success": true,
    "message": "Documents retrieved successfully",
    "data": {
        "idCardUrl": "https://res.cloudinary.com/.../private/fighters/id-cards/uuid.pdf",
        "profileImageUrl": "https://res.cloudinary.com/.../fighters/profile-images/uuid.jpg",
        "medicalCertificateUrl": "https://res.cloudinary.com/.../private/fighters/medical-certificates/uuid.pdf",
        "federalLicenseUrl": "https://res.cloudinary.com/.../private/fighters/federal-licenses/uuid.pdf",
        "licenseUrl": null
    }
}
```

**Access:** FIGHTER, REFEREE

---

### Upload/Update ID Card

Upload or replace ID card document.

```http
POST /api/documents/id-card
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <binary_file_data>
```

**Request Parameters:**
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `file` | File | Yes | ID Card file (JPG, PNG, PDF), max 1MB |

**Response (200 OK):**
```json
{
    "success": true,
    "message": "ID Card uploaded successfully",
    "data": {
        "url": "https://res.cloudinary.com/.../private/fighters/id-cards/uuid.pdf"
    }
}
```

**Validation Errors:**
- `400 Bad Request`: File empty or missing
- `400 Bad Request`: File size exceeds 1MB
- `400 Bad Request`: Invalid file type (only JPG, PNG, PDF allowed)
- `400 Bad Request`: Filename contains dangerous patterns (`..`, `//`, etc.)

**Access:** FIGHTER, REFEREE

---

### Delete ID Card

Remove ID card from Cloudinary and clear the reference.

```http
DELETE /api/documents/id-card
Authorization: Bearer <access_token>
```

**Response (200 OK):**
```json
{
    "success": true,
    "message": "ID Card deleted successfully",
    "data": null
}
```

**Access:** FIGHTER, REFEREE

---

### Upload/Update Profile Image

Upload or replace profile image.

```http
POST /api/documents/profile-image
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <binary_file_data>
```

**Request Parameters:**
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `file` | File | Yes | Profile image (JPG, PNG), max 200KB |

**Response (200 OK):**
```json
{
    "success": true,
    "message": "Profile image uploaded successfully",
    "data": {
        "url": "https://res.cloudinary.com/.../fighters/profile-images/uuid.jpg"
    }
}
```

**Storage:** Public (accessible without authentication)

**Access:** FIGHTER, REFEREE

---

### Delete Profile Image

Remove profile image.

```http
DELETE /api/documents/profile-image
Authorization: Bearer <access_token>
```

**Access:** FIGHTER, REFEREE

---

### Upload/Update Medical Certificate (Fighter Only)

Upload or replace medical certificate.

```http
POST /api/documents/medical-certificate
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <binary_file_data>
```

**Request Parameters:**
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `file` | File | Yes | Medical certificate (JPG, PNG, PDF), max 2MB |

**Response (200 OK):**
```json
{
    "success": true,
    "message": "Medical certificate uploaded successfully",
    "data": {
        "url": "https://res.cloudinary.com/.../private/fighters/medical-certificates/uuid.pdf"
    }
}
```

**Storage:** Private (requires signed URL or authentication)

**Access:** FIGHTER only

---

### Delete Medical Certificate (Fighter Only)

Remove medical certificate.

```http
DELETE /api/documents/medical-certificate
Authorization: Bearer <access_token>
```

**Access:** FIGHTER only

---

### Upload/Update Federal License (Fighter Only)

Upload or replace federal license.

```http
POST /api/documents/federal-license
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <binary_file_data>
```

**Request Parameters:**
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `file` | File | Yes | Federal license (JPG, PNG, PDF), max 1MB |

**Storage:** Private

**Access:** FIGHTER only

---

### Delete Federal License (Fighter Only)

Remove federal license.

```http
DELETE /api/documents/federal-license
Authorization: Bearer <access_token>
```

**Access:** FIGHTER only

---

### Upload/Update License (Referee Only)

Upload or replace referee license.

```http
POST /api/documents/license
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <binary_file_data>
```

**Request Parameters:**
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `file` | File | Yes | License (JPG, PNG, PDF), max 1MB |

**Storage:** Private

**Access:** REFEREE only

---

### Delete License (Referee Only)

Remove referee license.

```http
DELETE /api/documents/license
Authorization: Bearer <access_token>
```

**Access:** REFEREE only

---

## Document Resubmission (After Rejection)

When a user's documents are rejected (status = `REFUSED`), they can resubmit all documents at once.

### Resubmit Documents (Fighter)

```http
POST /api/documents/resubmit/fighter
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

idCard: <binary_file_data>
medicalCertificate: <binary_file_data>
federalLicense: <binary_file_data>
```

**Business Rules:**
- Only allowed when `status = REFUSED`
- All old documents are deleted from Cloudinary
- All new documents are uploaded
- Status changes to `PENDING`
- Resubmission count tracked for audit

**Response (200 OK):**
```json
{
    "success": true,
    "message": "Documents resubmitted successfully. Status changed to PENDING awaiting review.",
    "data": {
        "status": "PENDING",
        "resubmissionCount": "2",
        "resubmittedAt": "2026-04-22T10:30:00"
    }
}
```

**Access:** FIGHTER only

---

### Resubmit Documents (Referee)

```http
POST /api/documents/resubmit/referee
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

idCard: <binary_file_data>
license: <binary_file_data>
```

**Access:** REFEREE only

---

## File Validation Rules

### Automatic Validations

1. **File Not Empty**
   - Rejects empty files or missing file parameter
   - Error: `"File is required and cannot be empty"`

2. **Filename Sanitization**
   - Rejects filenames containing dangerous patterns:
     - `..` (directory traversal)
     - `//`, `\\` (path separators)
     - `:`, `*`, `?`, `<`, `>`, `|` (Windows reserved)
     - `&`, `$` (shell special chars)
   - Error: `"Invalid file name containing dangerous pattern: {pattern}"`

3. **File Size Validation**
   - Checked against configured limits per document type
   - Error: `"File size exceeds maximum allowed size of {maxSize} bytes ({mb} MB)"`

4. **MIME Type Validation**
   - Checked against configured allowed types
   - Error: `"Invalid file type '{type}'. Allowed types: {allowed}"`

---

## Cloudinary Storage Structure

### Folder Organization

```
fighters/
├── id-cards/
├── profile-images/
├── medical-certificates/
└── federal-licenses/

referees/
├── id-cards/
├── profile-images/
└── licenses/
```

### Storage Types

| Document | Storage Type | Access Control |
|----------|--------------|----------------|
| Profile Image | `upload` (public) | Public URL accessible |
| ID Card | `private` | Requires authentication |
| Medical Certificate | `private` | Requires authentication |
| Federal License | `private` | Requires authentication |
| License (Referee) | `private` | Requires authentication |

### URL Format

**Public files:**
```
https://res.cloudinary.com/{cloud}/image/upload/{folder}/{id}.{ext}
```

**Private files:**
```
https://res.cloudinary.com/{cloud}/image/private/{folder}/{id}.{ext}
```

---

## Error Handling

### Standard Error Response

```json
{
    "success": false,
    "message": "Error description",
    "data": null
}
```

### Common Error Codes

| HTTP Status | Scenario | Message Example |
|-------------|----------|-----------------|
| `400` | File validation failed | `"File size exceeds maximum allowed size of 1048576 bytes (1.00 MB)"` |
| `400` | Invalid file type | `"Invalid file type 'image/gif'. Allowed types: image/jpeg, image/png"` |
| `400` | Dangerous filename | `"Invalid file name containing dangerous pattern: .."` |
| `401` | Missing/Invalid JWT | Authentication required |
| `403` | Wrong role | `"Only FIGHTER can access these documents"` |
| `403` | Not REFUSED status | `"Documents can only be resubmitted after being refused"` |
| `500` | Cloudinary error | `"Failed to upload file: {error}"` |

---

## Client Implementation Examples

### JavaScript/Axios - Upload Document

```javascript
const uploadIdCard = async (file) => {
    const formData = new FormData();
    formData.append('file', file);
    
    const response = await axios.post(
        '/api/documents/id-card',
        formData,
        {
            headers: {
                'Authorization': `Bearer ${accessToken}`,
                'Content-Type': 'multipart/form-data'
            }
        }
    );
    
    return response.data.data.url;
};
```

### JavaScript/Axios - Get Documents

```javascript
const getMyDocuments = async () => {
    const response = await axios.get('/api/documents/me', {
        headers: { 'Authorization': `Bearer ${accessToken}` }
    });
    
    return response.data.data;
    // Returns: { idCardUrl, profileImageUrl, medicalCertificateUrl, federalLicenseUrl, licenseUrl }
};
```

### cURL Examples

```bash
# Upload ID Card
curl -X POST http://localhost:8080/api/documents/id-card \
  -H "Authorization: Bearer <access_token>" \
  -F "file=@/path/to/id-card.pdf"

# Get My Documents
curl -X GET http://localhost:8080/api/documents/me \
  -H "Authorization: Bearer <access_token>"

# Delete Medical Certificate
curl -X DELETE http://localhost:8080/api/documents/medical-certificate \
  -H "Authorization: Bearer <access_token>"

# Resubmit Documents (Fighter)
curl -X POST http://localhost:8080/api/documents/resubmit/fighter \
  -H "Authorization: Bearer <access_token>" \
  -F "idCard=@/path/to/id-card.pdf" \
  -F "medicalCertificate=@/path/to/medical.pdf" \
  -F "federalLicense=@/path/to/license.pdf"
```

---

## Testing Guide

### 1. Test File Validation

```bash
# Test oversize file (should fail)
curl -X POST http://localhost:8080/api/documents/id-card \
  -H "Authorization: Bearer <token>" \
  -F "file=@/path/to/5mb-file.pdf"
# Expected: 400 Bad Request - File size exceeds

# Test invalid type (should fail)
curl -X POST http://localhost:8080/api/documents/profile-image \
  -H "Authorization: Bearer <token>" \
  -F "file=@/path/to/image.gif"
# Expected: 400 Bad Request - Invalid file type
```

### 2. Test Role Restrictions

```bash
# Fighter trying to access referee endpoint (should fail)
curl -X POST http://localhost:8080/api/documents/license \
  -H "Authorization: Bearer <fighter_token>" \
  -F "file=@/path/to/license.pdf"
# Expected: 403 Forbidden
```

### 3. Test Document Replacement

```bash
# Upload initial document
curl -X POST http://localhost:8080/api/documents/id-card \
  -H "Authorization: Bearer <token>" \
  -F "file=@/path/to/old-id-card.pdf"

# Upload new document (should replace old one)
curl -X POST http://localhost:8080/api/documents/id-card \
  -H "Authorization: Bearer <token>" \
  -F "file=@/path/to/new-id-card.pdf"
# Old file deleted from Cloudinary automatically
```

---

## Security Checklist

- [ ] File size limits enforced server-side
- [ ] MIME type validation (not just extension)
- [ ] Filename sanitization (prevent directory traversal)
- [ ] Private storage for sensitive documents
- [ ] Authentication required for all endpoints
- [ ] Role-based access control (FIGHTER vs REFEREE)
- [ ] Automatic cleanup of replaced files
- [ ] Cloudinary credentials secured (environment variables)
- [ ] No local file storage (direct to Cloudinary)

---

## Database Schema

### users table (document fields)

```sql
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY,
    -- ... other fields ...
    
    -- Document URLs (stored as Cloudinary URLs)
    id_card_url VARCHAR(500),
    profile_image_url VARCHAR(500),
    medical_certificate_url VARCHAR(500),
    federal_license_url VARCHAR(500),
    license_url VARCHAR(500),
    
    -- Resubmission tracking
    rejection_note VARCHAR(1000),
    previous_rejection_note VARCHAR(1000),
    resubmission_count INT DEFAULT 0,
    resubmitted_at TIMESTAMP,
    
    -- Status
    status VARCHAR(20) DEFAULT 'NODOCS',
    -- ... other fields ...
);
```

---

## Team Notes

### Frontend Developers
- Use `multipart/form-data` for file uploads
- Implement client-side preview before upload
- Handle progress indicators for large files
- Validate file size before sending (UX improvement)

### Backend Developers
- Never trust client-side validation alone
- Use `@PreAuthorize` for role checks
- Log file operations for audit trail
- Handle Cloudinary failures gracefully

### DevOps
- Configure Cloudinary environment variables
- Monitor Cloudinary storage usage
- Set up Cloudinary backup policies

---

**Document Version:** 1.0  
**Last Updated:** April 2026  
**Maintained By:** XFIGHTER Backend Team
