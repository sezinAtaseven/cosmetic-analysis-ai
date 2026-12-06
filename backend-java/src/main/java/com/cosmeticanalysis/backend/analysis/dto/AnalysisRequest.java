package com.cosmeticanalysis.backend.analysis.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.List;

public record AnalysisRequest(
        @NotBlank @Size(max = 10000) String text,
        @Size(max = 20) List<@NotBlank @Size(max = 160) String> sensitivities) {
}
