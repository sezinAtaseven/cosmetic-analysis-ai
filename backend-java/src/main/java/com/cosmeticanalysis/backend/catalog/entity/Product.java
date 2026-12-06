package com.cosmeticanalysis.backend.catalog.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "products")
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, columnDefinition = "text")
    private String brand;

    @Column(nullable = false, columnDefinition = "text")
    private String name;

    @Column(nullable = false, columnDefinition = "text")
    private String category;

    @Column(name = "source_ref", nullable = false, columnDefinition = "text")
    private String sourceRef;

    @Column(name = "source_status", nullable = false, columnDefinition = "text")
    private String sourceStatus = "UNVERIFIED";

    protected Product() {
    }

    public Product(String brand, String name, String category, String sourceRef) {
        this.brand = brand;
        this.name = name;
        this.category = category;
        this.sourceRef = sourceRef;
    }

    public Long getId() {
        return id;
    }

    public String getBrand() {
        return brand;
    }

    public String getName() {
        return name;
    }

    public String getCategory() {
        return category;
    }

    public String getSourceRef() {
        return sourceRef;
    }

    public String getSourceStatus() {
        return sourceStatus;
    }
}
