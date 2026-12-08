package com.esd.hostel.service;

import com.esd.hostel.dto.*;

import java.util.List;

public interface HostelRoomService {
    RoomResponse createRoom(CreateRoomRequest request);
    PagedResponse<RoomResponse> listRooms(RoomFilterRequest filter);
    RoomResponse allocate(AllocateRoomRequest request);
    RoomResponse modify(ModifyAllocationRequest request);
    RoomResponse deallocate(Long roomId);
    List<StudentOptionResponse> getUnallocatedStudents(String search);
    RoomResponse getMyRoom(String email);
    List<String> getHostelNames();
    List<Integer> getFloors();
}
