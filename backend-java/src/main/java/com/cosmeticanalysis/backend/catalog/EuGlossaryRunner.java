package com.cosmeticanalysis.backend.catalog;

import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Component;

@Component
@ConditionalOnProperty(name = "catalog.glossary.enabled", havingValue = "true")
public class EuGlossaryRunner implements ApplicationRunner {
    private final EuGlossaryImporter importer;

    public EuGlossaryRunner(EuGlossaryImporter importer) {
        this.importer = importer;
    }

    @Override
    public void run(ApplicationArguments arguments) throws Exception {
        System.out.println(importer.importGlossary());
    }
}
