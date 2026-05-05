package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.entity.Role;
import com.thexbyte.jyb.entity.UserStatus;
import lombok.*;

import java.util.UUID;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class AuthResponse {

    private String accessToken;
    private String refreshToken;
    private UUID userId;
    private Role role;
    private UserStatus status;
    private String message;
}
