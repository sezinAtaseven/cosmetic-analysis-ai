package com.cosmeticanalysis.backend.catalog;

import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;

public final class CatalogName {

    private static final Pattern SPACE = Pattern.compile("\\s+", Pattern.UNICODE_CHARACTER_CLASS);
    private static final Pattern PUNCTUATION = Pattern.compile(" *([,()/\\[\\]{}-]) *");

    private CatalogName() {
    }

    public static String key(String name) {
        String text = Normalizer.normalize(name, Normalizer.Form.NFKC).toLowerCase(Locale.ROOT)
                .replace('’', '\'').replace('‐', '-').replace('‑', '-')
                .replace('–', '-').replace('−', '-');
        text = SPACE.matcher(text).replaceAll(" ").strip();
        return PUNCTUATION.matcher(text).replaceAll("$1");
    }
}
