package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.analysis.dto.AnalysisRequest;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse;
import jakarta.validation.Valid;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AnalysisController {

    private final AnalysisService service;

    public AnalysisController(AnalysisService service) {
        this.service = service;
    }

    @PostMapping("/api/v1/analysis")
    public ResponseEntity<AnalysisResponse> analyze(@Valid @RequestBody AnalysisRequest request) {
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body(service.analyze(request));
    }
}
