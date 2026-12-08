package com.esd.hostel.exception;

import org.springframework.http.HttpStatus;

public class RoomAlreadyExistsException extends ApiException {
    public RoomAlreadyExistsException(String hostelName, String roomNumber) {
        super(HttpStatus.CONFLICT, "ROOM_ALREADY_EXISTS",
                "Room " + roomNumber + " already exists in " + hostelName + ".");
    }
}
