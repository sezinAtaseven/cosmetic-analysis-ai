package com.cosmeticanalysis.backend;

import com.cosmeticanalysis.backend.catalog.entity.Ingredient;
import com.cosmeticanalysis.backend.catalog.entity.IngredientAlias;
import com.cosmeticanalysis.backend.catalog.entity.Product;
import com.cosmeticanalysis.backend.catalog.entity.ProductIngredient;
import com.cosmeticanalysis.backend.catalog.repository.IngredientAliasRepository;
import com.cosmeticanalysis.backend.catalog.repository.IngredientRepository;
import com.cosmeticanalysis.backend.catalog.repository.ProductIngredientRepository;
import com.cosmeticanalysis.backend.catalog.repository.ProductRepository;
import com.cosmeticanalysis.backend.history.entity.ScanHistory;
import com.cosmeticanalysis.backend.history.repository.ScanHistoryRepository;
import com.cosmeticanalysis.backend.user.entity.User;
import com.cosmeticanalysis.backend.user.repository.UserRepository;
import jakarta.persistence.EntityManager;
import java.time.Instant;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@Transactional
class DatabaseRepositoryTest {

    @Autowired private IngredientRepository ingredients;
    @Autowired private IngredientAliasRepository aliases;
    @Autowired private ProductRepository products;
    @Autowired private ProductIngredientRepository productIngredients;
    @Autowired private UserRepository users;
    @Autowired private ScanHistoryRepository scans;
    @Autowired private JdbcTemplate jdbc;
    @Autowired private EntityManager entityManager;

    @Test
    void appliesBothFlywayMigrationsOnPostgreSql() {
        assertThat(jdbc.queryForObject("select version()", String.class)).startsWith("PostgreSQL ");
        assertThat(jdbc.queryForList("""
                select version from flyway_schema_history
                where success and version is not null order by installed_rank
                """, String.class)).contains("1", "2");
    }

    @Test
    void roundTripsTheCatalogAndReturnsOnlyTheRequestedUsersLatestScans() {
        var water = ingredients.save(new Ingredient("Aqua", "aqua", "test:catalog"));
        var glycerin = ingredients.save(new Ingredient("Glycerin", "glycerin", "test:catalog"));
        aliases.save(new IngredientAlias(water, "Water", "water"));
        var product = products.save(new Product("Test Brand", "Test Product", "cleanser", "test:catalog"));
        productIngredients.save(new ProductIngredient(product, glycerin, 2));
        productIngredients.save(new ProductIngredient(product, water, 1));

        var user = users.save(new User());
        var otherUser = users.save(new User());
        var time = Instant.parse("2026-01-01T12:00:00Z");
        scans.save(new ScanHistory(user, product, time));
        var newest = scans.save(new ScanHistory(user, null, time));
        scans.save(new ScanHistory(otherUser, product, time.plusSeconds(1)));
        entityManager.flush();
        entityManager.clear();

        assertThat(ingredients.findByNormalizedName("aqua")).get().extracting(Ingredient::getId).isEqualTo(water.getId());
        assertThat(aliases.findByNormalizedAlias("water")).get().extracting(alias -> alias.getIngredient().getId())
                .isEqualTo(water.getId());
        assertThat(products.findByBrandAndNameAndCategory("Test Brand", "Test Product", "cleanser")).get()
                .extracting(Product::getId).isEqualTo(product.getId());
        assertThat(productIngredients.findByProductIdOrderByLabelPosition(product.getId()))
                .extracting(link -> link.getIngredient().getId()).containsExactly(water.getId(), glycerin.getId());
        assertThat(scans.findByUserIdOrderByScannedAtDescIdDesc(user.getId(), PageRequest.of(0, 1)))
                .extracting(ScanHistory::getId).containsExactly(newest.getId());
    }

    @Test
    void rejectsDuplicateNormalizedIngredientNames() {
        ingredients.saveAndFlush(new Ingredient("Aqua", "aqua", "test:catalog"));
        assertThatThrownBy(() -> ingredients.saveAndFlush(new Ingredient("AQUA", "aqua", "test:catalog")))
                .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void rejectsAliasForMissingIngredient() {
        assertThatThrownBy(() -> jdbc.update("""
                insert into ingredient_aliases (ingredient_id, alias, normalized_alias)
                values (-1, 'Water', 'water')
                """)).isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void deletesProductLinksAndKeepsScanUntilTheUserIsDeleted() {
        var ingredient = ingredients.save(new Ingredient("Aqua", "aqua", "test:catalog"));
        var product = products.save(new Product("Test Brand", "Test Product", "cleanser", "test:catalog"));
        jdbc.update("insert into product_ingredients (product_id, ingredient_id, label_position) values (?, ?, 1)",
                product.getId(), ingredient.getId());
        var user = users.saveAndFlush(new User());
        var scan = scans.saveAndFlush(new ScanHistory(user, product, Instant.now()));

        jdbc.update("delete from products where id = ?", product.getId());
        assertThat(jdbc.queryForObject("select count(*) from product_ingredients where product_id = ?",
                Long.class, product.getId())).isZero();
        assertThat(jdbc.queryForObject("select product_id from scan_history where id = ?",
                Long.class, scan.getId())).isNull();

        jdbc.update("delete from users where id = ?", user.getId());
        assertThat(jdbc.queryForObject("select count(*) from scan_history where id = ?",
                Long.class, scan.getId())).isZero();
    }
}
