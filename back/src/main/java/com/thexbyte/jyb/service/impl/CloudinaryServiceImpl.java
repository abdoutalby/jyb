package com.thexbyte.jyb.service.impl;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import com.thexbyte.jyb.service.CloudinaryService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.Map;
import java.util.Optional;

@Service
@Slf4j
public class CloudinaryServiceImpl implements CloudinaryService {

    private final Optional<Cloudinary> cloudinaryOptional;

    @Autowired
    public CloudinaryServiceImpl(Optional<Cloudinary> cloudinaryOptional) {
        this.cloudinaryOptional = cloudinaryOptional;
    }

    @Override
    public String uploadFile(MultipartFile file, String folder) {
        Cloudinary cloudinary = cloudinaryOptional.orElseThrow(() ->
            new RuntimeException("Cloudinary not configured. Set CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, and CLOUDINARY_API_SECRET in your .env file."));
        try {
            Map<?, ?> uploadResult = cloudinary.uploader().upload(
                file.getBytes(),
                ObjectUtils.asMap("folder", folder, "resource_type", "auto"));
            String url = uploadResult.get("secure_url").toString();
            log.info("File uploaded to Cloudinary: {}", url);
            return url;
        } catch (IOException e) {
            log.error("Failed to upload file to Cloudinary", e);
            throw new RuntimeException("Failed to upload file: " + e.getMessage());
        }
    }

    @Override
    public void deleteFile(String publicId) {
        Cloudinary cloudinary = cloudinaryOptional.orElseThrow(() ->
            new RuntimeException("Cloudinary not configured."));
        try {
            cloudinary.uploader().destroy(publicId, ObjectUtils.emptyMap());
            log.info("File deleted from Cloudinary: {}", publicId);
        } catch (IOException e) {
            log.error("Failed to delete file from Cloudinary", e);
            throw new RuntimeException("Failed to delete file: " + e.getMessage());
        }
    }

    @Override
    public String extractPublicId(String url) {
        if (url == null || url.isEmpty()) return null;
        try {
            String cleaned = url.replaceAll("/v\\d+/", "/");
            int uploadIndex = cleaned.indexOf("/upload/");
            if (uploadIndex == -1) return null;
            String afterUpload = cleaned.substring(uploadIndex + 8);
            int lastDot = afterUpload.lastIndexOf('.');
            if (lastDot != -1) afterUpload = afterUpload.substring(0, lastDot);
            return afterUpload;
        } catch (Exception e) {
            log.error("Error extracting publicId from URL: {}", url, e);
            return null;
        }
    }
}
