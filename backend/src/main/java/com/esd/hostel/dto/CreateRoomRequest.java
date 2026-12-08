package com.esd.hostel.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record CreateRoomRequest(
        @NotBlank(message = "hostelName is required")
        @Size(max = 100, message = "hostelName must be 100 characters or fewer")
        String hostelName,

        @NotNull(message = "floor is required")
        @Min(value = 0, message = "floor must be 0 or greater")
        Integer floor,

        @NotBlank(message = "roomNumber is required")
        @Size(max = 10, message = "roomNumber must be 10 characters or fewer")
        String roomNumber
) {}
