package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.analysis.dto.AnalysisRequest;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.ClaimStatus;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Claims;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Coverage;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.IngredientInfo;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Item;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Method;
import com.cosmeticanalysis.backend.analysis.dto.AnalysisResponse.Uncertainty;
import com.cosmeticanalysis.backend.catalog.CatalogName;
import com.cosmeticanalysis.backend.catalog.entity.Ingredient;
import com.cosmeticanalysis.backend.catalog.repository.IngredientAliasRepository;
import com.cosmeticanalysis.backend.catalog.repository.IngredientRepository;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class AnalysisService {

    private static final int MAX_FRAGMENTS = 100;
    private static final List<String> LIMITS = List.of(
            "Coverage describes label entries linked to this catalog. It is not a safety score.",
            "Catalog functions are reported by their source. Check each source status.",
            "Concentration, exposure and use are unknown. Product safety cannot be determined.",
            "Sensitivity matches report a name match only. They are not a diagnosis or a safety guarantee.",
            "Fuzzy candidates need confirmation and do not count as matches.");

    private final IngredientTextParser parser;
    private final IngredientRepository ingredients;
    private final IngredientAliasRepository aliases;

    public AnalysisService(IngredientTextParser parser, IngredientRepository ingredients,
                           IngredientAliasRepository aliases) {
        this.parser = parser;
        this.ingredients = ingredients;
        this.aliases = aliases;
    }

    @Transactional(readOnly = true, isolation = Isolation.REPEATABLE_READ)
    public AnalysisResponse analyze(AnalysisRequest request) {
        var canonical = ingredients.findAll().stream().collect(Collectors.toMap(
                Ingredient::getNormalizedName, AnalysisService::info));
        var aliasNames = aliases.findAll().stream().collect(Collectors.toMap(
                alias -> alias.getNormalizedAlias(), alias -> canonical.get(alias.getIngredient().getNormalizedName())));
        var matcher = new IngredientMatcher(canonical, aliasNames);
        var fragments = parser.parse(request.text(), matcher.names());
        if (fragments.size() > MAX_FRAGMENTS) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Use at most 100 ingredient entries.");
        }
        if (fragments.stream().noneMatch(IngredientTextParser.Fragment::valid)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Provide at least one valid ingredient name.");
        }

        var groups = new LinkedHashMap<IngredientTextParser.Fragment, List<String>>();
        for (var fragment : fragments) {
            // Preserve each original span; group only valid entries with the same normalized name.
            var group = fragment.valid() ? new IngredientTextParser.Fragment("", fragment.key(), true) : fragment;
            groups.computeIfAbsent(group, ignored -> new ArrayList<>()).add(fragment.original());
        }

        Set<String> sensitivityNames = new HashSet<>();
        Set<IngredientInfo> sensitivityIngredients = new HashSet<>();
        if (request.sensitivities() != null) {
            request.sensitivities().stream().map(CatalogName::key).filter(key -> !key.isEmpty()).forEach(key -> {
                sensitivityNames.add(key);
                var ingredient = matcher.resolveName(key);
                if (ingredient != null) {
                    sensitivityIngredients.add(ingredient);
                }
            });
        }

        var items = new ArrayList<Item>();
        int matched = 0;
        int needsConfirmation = 0;
        int unmatched = 0;
        int invalid = 0;
        int duplicates = 0;
        for (var entry : groups.entrySet()) {
            var fragment = entry.getKey();
            var originals = List.copyOf(entry.getValue());
            if (!fragment.valid()) {
                invalid += originals.size();
                items.add(new Item(originals, Method.NONE, null, null, Uncertainty.INVALID, List.of(), false));
                continue;
            }
            duplicates += originals.size() - 1;
            var match = matcher.match(fragment.key());
            switch (match.uncertainty()) {
                case NONE -> matched++;
                case CONFIRMATION_REQUIRED -> needsConfirmation++;
                case UNMATCHED -> unmatched++;
                default -> throw new IllegalStateException("Unexpected matching result");
            }
            boolean sensitivityMatch = sensitivityNames.contains(fragment.key())
                    || sensitivityIngredients.contains(match.ingredient());
            items.add(new Item(originals, match.method(), match.similarity(), match.ingredient(),
                    match.uncertainty(), match.candidates(), sensitivityMatch));
        }

        var coverage = new Coverage(canonical.size(), matched + needsConfirmation + unmatched, matched,
                needsConfirmation, unmatched, invalid, duplicates);
        var unknown = ClaimStatus.INSUFFICIENT_EVIDENCE;
        return new AnalysisResponse(List.copyOf(items), coverage, new Claims(unknown, unknown, unknown), LIMITS);
    }

    private static IngredientInfo info(Ingredient ingredient) {
        return new IngredientInfo(ingredient.getInciName(), ingredient.getSourceRef(),
                ingredient.getSourceStatus(), ingredient.getReportedFunctions());
    }
}
