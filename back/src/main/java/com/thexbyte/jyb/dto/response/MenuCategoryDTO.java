package com.thexbyte.jyb.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.thexbyte.jyb.dto.response.MenuItemDTO;
import lombok.*;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class MenuCategoryDTO {

    private Long categoryId;
    private String categoryName;
    private String categoryDescription;
    private Integer displayOrder;
    private List<MenuItemDTO> items;
}
