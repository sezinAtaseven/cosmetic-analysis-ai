package com.cosmeticanalysis.backend.catalog.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.util.List;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

@Entity
@Table(name = "ingredients")
public class Ingredient {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "inci_name", nullable = false, columnDefinition = "text")
    private String inciName;

    @Column(name = "normalized_name", nullable = false, columnDefinition = "text")
    private String normalizedName;

    @Column(name = "source_ref", nullable = false, columnDefinition = "text")
    private String sourceRef;

    @Column(name = "source_status", nullable = false, columnDefinition = "text")
    private String sourceStatus = "UNVERIFIED";

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "reported_functions", nullable = false, columnDefinition = "jsonb")
    private List<String> reportedFunctions = List.of();

    protected Ingredient() {
    }

    public Ingredient(String inciName, String normalizedName, String sourceRef) {
        this.inciName = inciName;
        this.normalizedName = normalizedName;
        this.sourceRef = sourceRef;
    }

    public Long getId() {
        return id;
    }

    public String getInciName() {
        return inciName;
    }

    public String getNormalizedName() {
        return normalizedName;
    }

    public String getSourceRef() {
        return sourceRef;
    }

    public String getSourceStatus() {
        return sourceStatus;
    }

    public List<String> getReportedFunctions() {
        return List.copyOf(reportedFunctions);
    }
}
