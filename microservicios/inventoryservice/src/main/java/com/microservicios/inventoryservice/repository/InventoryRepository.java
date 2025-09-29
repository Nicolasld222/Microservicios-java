package com.microservicios.inventoryservice.repository;

import com.microservicios.inventoryservice.model.Inventory;
import org.springframework.data.repository.reactive.ReactiveCrudRepository;
import reactor.core.publisher.Mono;

public interface InventoryRepository extends ReactiveCrudRepository<Inventory, Long> {
    Mono<Inventory> findBySkuCode(String skuCode);
}