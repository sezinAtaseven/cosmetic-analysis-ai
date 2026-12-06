package com.cosmeticanalysis.backend.catalog.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "product_ingredients")
public class ProductIngredient {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "product_id", nullable = false)
    private Product product;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "ingredient_id", nullable = false)
    private Ingredient ingredient;

    @Column(name = "label_position", nullable = false)
    private int labelPosition;

    protected ProductIngredient() {
    }

    public ProductIngredient(Product product, Ingredient ingredient, int labelPosition) {
        this.product = product;
        this.ingredient = ingredient;
        this.labelPosition = labelPosition;
    }

    public Long getId() {
        return id;
    }

    public Product getProduct() {
        return product;
    }

    public Ingredient getIngredient() {
        return ingredient;
    }

    public int getLabelPosition() {
        return labelPosition;
    }
}
