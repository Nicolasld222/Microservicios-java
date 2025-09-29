package com.microservicios.inventoryservice.service;

import com.microservicios.inventoryservice.model.Inventory;
import com.microservicios.inventoryservice.repository.InventoryRepository;
import org.springframework.stereotype.Service;
import reactor.core.publisher.Mono;

@Service
public class InventoryService {

    private final InventoryRepository inventoryRepository;

    public InventoryService(InventoryRepository inventoryRepository) {
        this.inventoryRepository = inventoryRepository;
    }

    public Mono<Boolean> isInStock(String skuCode, int quantity) {
        return inventoryRepository.findBySkuCode(skuCode)
                .map(inventory -> inventory.getQuantity() >= quantity)
                .defaultIfEmpty(false);
    }
}