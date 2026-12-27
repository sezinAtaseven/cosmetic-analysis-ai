package com.cosmeticanalysis.backend.analysis;

import com.cosmeticanalysis.backend.catalog.CatalogName;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.regex.Pattern;
import org.springframework.stereotype.Component;

@Component
public class IngredientTextParser {

    private static final Pattern HEADING = Pattern.compile(
            "(?iu)(?<![\\p{L}\\p{N}])(?:[i1l]ngred[i1l]ents?|i[çc]indekiler|bileşenler|composition|inci)"
            + "\\h*(?:[:：]|\\R|\\h+-\\h+)\\s*");
    private static final Pattern FOOTER = Pattern.compile(
            "(?iu)(?:^|[\\r\\n.;]|\\h+(?=[\\p{L} ]{3,24}[:：]))\\h*"
            + "(?:directions|how to use|usage|warnings?|caution|kullanım(?: talimatı| şekli)?|uyarılar?"
            + "|adres|address|manufacturer|manufactured by|distributed by|üretici|made in|www\\."
            + "|https?://|net wt|net miktar|benefits|faydaları|dermatologically tested|for external use)"
            + "(?=[\\s:：]|$|(?<=\\.|/))");
    private static final Pattern LABEL = Pattern.compile("[\\p{L}\\p{M}\\p{N} ()\\[\\]{},.'+/&%\\-]+");
    private static final Pattern LOCANTS = Pattern.compile("\\h*\\p{Nd}+(?:\\h*[,，]\\h*\\p{Nd}+)*\\h*[-－‐‑–−]");
    private static final int MAX_FRAGMENT_LENGTH = 160;

    public List<Fragment> parse(String text, Set<String> knownNames) {
        var heading = HEADING.matcher(text);
        int headingEnd = 0;
        if (heading.find()) {
            text = text.substring(heading.start());
            headingEnd = heading.end() - heading.start();
        }
        var footer = FOOTER.matcher(text).region(headingEnd, text.length());
        if (footer.find()) {
            text = text.substring(0, footer.start());
        }
        boolean[] paired = pairedBrackets(text);
        var parts = split(text, headingEnd, paired);
        var result = new ArrayList<Fragment>();
        int longestName = knownNames.stream().mapToInt(String::length).max().orElse(0);

        for (int first = 0; first < parts.size(); first++) {
            Part part = parts.get(first);
            int last = first;
            String key = key(text, part.start(), part.end(), headingEnd);
            for (int next = first + 1; next < parts.size() && parts.get(next - 1).comma(); next++) {
                Part endPart = parts.get(next);
                String joined = key(text, part.start(), endPart.end(), headingEnd);
                if (joined.length() > longestName) {
                    break;
                }
                if (knownNames.contains(joined)) {
                    last = next;
                    key = joined;
                }
            }
            if (!key.isEmpty() || !text.substring(Math.max(part.start(), headingEnd), parts.get(last).end()).isBlank()) {
                String original = text.substring(part.start(), parts.get(last).end());
                result.add(new Fragment(original, key, isValid(key)));
            }
            first = last;
        }
        return List.copyOf(result);
    }

    private static String key(String text, int start, int end, int headingEnd) {
        return CatalogName.key(text.substring(Math.max(start, headingEnd), end)).replaceFirst("[.:]+$", "").strip();
    }

    private static boolean isValid(String key) {
        if (key.length() > MAX_FRAGMENT_LENGTH || !LABEL.matcher(key).matches()
                || key.codePoints().noneMatch(Character::isLetter)) {
            return false;
        }
        boolean[] paired = pairedBrackets(key);
        for (int i = 0; i < key.length(); i++) {
            if ("()[]{}".indexOf(key.charAt(i)) >= 0 && !paired[i]) {
                return false;
            }
        }
        return true;
    }

    private static List<Part> split(String text, int headingEnd, boolean[] paired) {
        var parts = new ArrayList<Part>();
        int start = 0;
        int depth = 0;
        for (int i = headingEnd; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (paired[i]) {
                depth += opening(ch) ? 1 : -1;
            }
            boolean comma = ch == ',' || ch == '，';
            if (depth == 0 && (comma || ";\r\n\u0085\u2028\u2029；•".indexOf(ch) >= 0)) {
                if (comma && followsDigit(text, start, i)
                        && LOCANTS.matcher(text).region(i + 1, text.length()).lookingAt()) {
                    continue;
                }
                parts.add(new Part(start, i, comma));
                start = i + 1;
            }
        }
        parts.add(new Part(start, text.length(), false));
        return parts;
    }

    private static boolean followsDigit(String text, int start, int comma) {
        int index = comma - 1;
        while (index >= start && Character.getType(text.charAt(index)) == Character.SPACE_SEPARATOR) {
            index--;
        }
        return index >= start && Character.isDigit(text.charAt(index));
    }

    private static boolean[] pairedBrackets(String text) {
        boolean[] paired = new boolean[text.length()];
        var open = new ArrayDeque<Integer>();
        for (int i = 0; i < text.length(); i++) {
            char ch = text.charAt(i);
            if (opening(ch)) {
                open.push(i);
            } else if (")]}）］｝".indexOf(ch) >= 0 && !open.isEmpty()) {
                int start = open.peek();
                if ("([{（［｛".indexOf(text.charAt(start)) == ")]}）］｝".indexOf(ch)) {
                    paired[open.pop()] = true;
                    paired[i] = true;
                }
            }
        }
        return paired;
    }

    private static boolean opening(char ch) {
        return "([{（［｛".indexOf(ch) >= 0;
    }

    private record Part(int start, int end, boolean comma) {}
    public record Fragment(String original, String key, boolean valid) {}
}
