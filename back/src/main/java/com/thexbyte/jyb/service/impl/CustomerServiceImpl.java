package com.thexbyte.jyb.service.impl;

import com.thexbyte.jyb.dto.request.CreateAddressRequest;
import com.thexbyte.jyb.dto.response.AddressDTO;
import com.thexbyte.jyb.entity.Address;
import com.thexbyte.jyb.entity.User;
import com.thexbyte.jyb.exception.ResourceNotFoundException;
import com.thexbyte.jyb.exception.UnauthorizedActionException;
import com.thexbyte.jyb.repository.AddressRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CustomerServiceImpl {

    private final AddressRepository addressRepository;

    public List<AddressDTO> getAddresses(User customer) {
        return addressRepository.findByUserOrderByIsDefaultDescCreatedAtDesc(customer)
                .stream().map(AddressDTO::fromAddress).collect(Collectors.toList());
    }

    @Transactional
    public AddressDTO addAddress(User customer, CreateAddressRequest request) {
        // If first address or marked as default, clear other defaults
        if (Boolean.TRUE.equals(request.getIsDefault())) {
            clearDefaultAddresses(customer);
        }
        // If it's the first address, make it default automatically
        boolean isFirstAddress = addressRepository.countByUser(customer) == 0;

        Address address = Address.builder()
                .user(customer)
                .label(request.getLabel())
                .street(request.getStreet())
                .city(request.getCity())
                .postalCode(request.getPostalCode())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .isDefault(Boolean.TRUE.equals(request.getIsDefault()) || isFirstAddress)
                .build();
        return AddressDTO.fromAddress(addressRepository.save(address));
    }

    @Transactional
    public void deleteAddress(UUID addressId, User customer) {
        Address address = addressRepository.findById(addressId)
                .orElseThrow(() -> new ResourceNotFoundException("Address not found"));
        if (!address.getUser().getId().equals(customer.getId())) {
            throw new UnauthorizedActionException("This address does not belong to you.");
        }
        addressRepository.delete(address);
    }

    @Transactional
    public AddressDTO setDefaultAddress(UUID addressId, User customer) {
        Address address = addressRepository.findById(addressId)
                .orElseThrow(() -> new ResourceNotFoundException("Address not found"));
        if (!address.getUser().getId().equals(customer.getId())) {
            throw new UnauthorizedActionException("This address does not belong to you.");
        }
        clearDefaultAddresses(customer);
        address.setIsDefault(true);
        return AddressDTO.fromAddress(addressRepository.save(address));
    }

    private void clearDefaultAddresses(User customer) {
        addressRepository.findByUserAndIsDefaultTrue(customer)
                .ifPresent(a -> {
                    a.setIsDefault(false);
                    addressRepository.save(a);
                });
    }
}
