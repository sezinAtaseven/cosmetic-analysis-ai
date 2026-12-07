const { expect, test } = require("@playwright/test");

test.use({ channel: "chrome" });
const url = process.env.ANALYSIS_TEST_WEB_URL || "http://localhost:7357";

async function openApp(page) {
  await page.goto(url);
  await page.locator("flt-semantics-placeholder").evaluate((element) => element.click());
}

test("manual entry analyzes a label through the live API", async ({ page }) => {
  await openApp(page);
  await page.getByRole("button", { name: "İçerik gir" }).click();
  await page.getByRole("textbox", { name: "İçindekiler" }).click();
  await page.keyboard.insertText("Aqua, Glycerin, Glycerol, Niacinamide, Methylisothiazolinone, Unknown XYZ");
  const analysis = page.waitForResponse((response) =>
    response.url().endsWith("/api/v1/analysis") && response.request().method() === "POST");
  await page.getByRole("button", { name: "Analiz et" }).click();
  const response = await analysis;
  expect(response.status()).toBe(200);
  expect((await response.json()).productAssessment).toMatchObject({
    score: 0.67, scoredIngredients: 3, concerningIngredients: 1,
  });
  await expect(page.getByRole("group", { name: /Kısmi değerlendirme.*Dikkat gerektiren bileşen: 1/ })).toBeAttached();
  await expect(page.getByRole("heading", { name: "Bilinmeyen içerikler" })).toBeVisible();
  await expect(page.getByRole("button", { name: /Niacinamide/i })).toBeVisible();
});

test("a low-contrast label photo opens editable OCR text", async ({ page }) => {
  test.setTimeout(100_000);
  await openApp(page);
  const image = await page.evaluate(() => {
    const canvas = document.createElement("canvas");
    canvas.width = 950;
    canvas.height = 320;
    const ctx = canvas.getContext("2d");
    const light = ctx.createLinearGradient(0, 0, 950, 320);
    light.addColorStop(0, "#b6b1a3");
    light.addColorStop(1, "#e7e2d0");
    ctx.fillStyle = light;
    ctx.fillRect(0, 0, 950, 320);
    ctx.translate(45, 100);
    ctx.rotate(-0.018);
    ctx.font = "32px Arial";
    ctx.fillStyle = "#515047";
    ctx.fillText("INGREDIENTS: Aqua, Glycerin, Niacinamide,", 0, 0);
    ctx.fillText("PEG-40 Hydrogenated Castor Oil, CI 77491", 0, 55);
    return canvas.toDataURL("image/png").split(",")[1];
  });
  await page.getByRole("button", { name: "Tarama seçenekleri" }).click();
  const chooser = page.waitForEvent("filechooser");
  await page.getByRole("button", { name: "Fotoğraf seç" }).click();
  await (await chooser).setFiles({
    name: "label.png",
    mimeType: "image/png",
    buffer: Buffer.from(image, "base64"),
  });
  const submit = page.getByRole("button", { name: "Analiz et" });
  await expect(submit).toBeVisible({ timeout: 80_000 });
  const request = page.waitForRequest((request) =>
    request.url().endsWith("/api/v1/analysis") && request.method() === "POST");
  const response = page.waitForResponse((response) =>
    response.url().endsWith("/api/v1/analysis") && response.request().method() === "POST");
  await submit.click();
  expect((await request).postDataJSON().text)
    .toMatch(/Aqua, Glycerin, Niacinamide,[\s\S]*PEG-40 Hydrogenated Castor Oil, C[Il] 77491/);
  const result = await (await response).json();
  const color = result.items.find((item) => item.fragments.join("").includes("77491"));
  expect(color.ingredient?.inciName ?? color.candidates[0]?.ingredient.inciName).toBe("CI 77491");
  await expect(page.getByText(/Niacinamide/i)).toBeVisible();
});
