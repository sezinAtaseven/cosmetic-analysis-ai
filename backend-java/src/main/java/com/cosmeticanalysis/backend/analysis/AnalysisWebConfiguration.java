package com.cosmeticanalysis.backend.analysis;

import java.net.URI;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class AnalysisWebConfiguration implements WebMvcConfigurer {

    private final String origin;

    public AnalysisWebConfiguration(@Value("${ANALYSIS_WEB_ORIGIN:}") String origin) {
        this.origin = origin.strip();
        if (!this.origin.isEmpty()) {
            validateOrigin(this.origin);
        }
    }

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        if (!origin.isEmpty()) {
            registry.addMapping("/api/v1/analysis")
                    .allowedOrigins(origin)
                    .allowedMethods("POST")
                    .allowedHeaders("Content-Type", "Accept")
                    .allowCredentials(false);
        }
    }

    private static void validateOrigin(String origin) {
        URI uri = URI.create(origin);
        if (!("http".equals(uri.getScheme()) || "https".equals(uri.getScheme()))
                || uri.getHost() == null || uri.getUserInfo() != null || !uri.getPath().isEmpty()
                || uri.getRawQuery() != null || uri.getRawFragment() != null) {
            throw new IllegalArgumentException("ANALYSIS_WEB_ORIGIN must be a single HTTP origin.");
        }
    }
}
