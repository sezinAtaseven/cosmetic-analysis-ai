package com.cosmeticanalysis.backend.catalog;

import java.nio.file.Path;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import tools.jackson.databind.json.JsonMapper;

@Component
@ConditionalOnProperty(name = "catalog.import.enabled", havingValue = "true")
public class CatalogImportRunner implements ApplicationRunner {

    private final LegacyCatalogImporter importer;
    private final Path source;
    private final JsonMapper mapper;

    public CatalogImportRunner(LegacyCatalogImporter importer,
                               @Value("${catalog.import.directory}") String directory, JsonMapper mapper) {
        this.importer = importer;
        this.source = Path.of(directory);
        this.mapper = mapper;
    }

    @Override
    public void run(ApplicationArguments arguments) throws Exception {
        System.out.println(mapper.writeValueAsString(importer.importDirectory(source)));
    }
}
