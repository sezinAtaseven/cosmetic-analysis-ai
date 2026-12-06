package com.cosmeticanalysis.backend.history.entity;

import com.cosmeticanalysis.backend.catalog.entity.Product;
import com.cosmeticanalysis.backend.user.entity.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.time.Instant;

@Entity
@Table(name = "scan_history")
public class ScanHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "product_id")
    private Product product;

    @Column(name = "scanned_at", nullable = false)
    private Instant scannedAt;

    protected ScanHistory() {
    }

    public ScanHistory(User user, Product product, Instant scannedAt) {
        this.user = user;
        this.product = product;
        this.scannedAt = scannedAt;
    }

    public Long getId() {
        return id;
    }

    public User getUser() {
        return user;
    }

    public Product getProduct() {
        return product;
    }

    public Instant getScannedAt() {
        return scannedAt;
    }
}
