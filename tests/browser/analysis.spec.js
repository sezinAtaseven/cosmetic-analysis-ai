const { expect, test } = require("@playwright/test");

test.use({ channel: "chrome" });
const url = process.env.ANALYSIS_TEST_WEB_URL || "http://localhost:7357";

async function openApp(page) {
  await page.goto(url);
  await page.locator("flt-semantics-placeholder").evaluate((element) => element.click());
}

test("manual entry analyzes a label through the live API", async ({ page }) => {
  await openApp(page);
  await page.getByRole("button", { name: "İçerik gir" }).waitFor();
  await page.screenshot({path:test.info().outputPath("home.png")});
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
  await expect(page.getByText(/Kısmi değerlendirme.*Dikkat gerektiren bileşen: 1/)).toBeAttached();
  await page.mouse.move(440, 500);
  await page.mouse.wheel(0, 650);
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
  await page.getByRole("button", { name: "Fotoğraf seç", exact: true }).click();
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
  await expect(page.getByRole("button", {name:/Niacinamide/i})).toBeVisible();
});

test("a narrow screen filters evidence and opens a source", async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await openApp(page);
  await page.getByRole("button", { name: "İçerik gir" }).click();
  await page.getByRole("textbox", { name: "İçindekiler" }).click();
  await page.keyboard.insertText("Aqua, Glycerin, Genistein, Butylphenyl Methylpropional, Glycer1n");
  await page.getByRole("button", { name: "Analiz et" }).click();
  await expect(page.getByText(/Kanıt kapsamı.*3.*5/)).toBeVisible();
  await page.screenshot({path:test.info().outputPath("mobile.png")});
  await page.getByRole("checkbox", {name:/Düşük endişe · 1/}).click();
  await expect(page.getByRole("checkbox", {name:/Düşük endişe · 1/})).toBeChecked();
  await expect(page.getByRole("button", {name:/Genistein/i})).toHaveCount(0);
  await page.getByRole("button", {name:/Glycerin/i}).click();
  await page.getByRole("button", {name:/İncelenen kullanım koşulları/}).click();
  await expect(page.getByRole("button", {name:/Bilimsel kaynağı aç/}).first()).toBeVisible();
});

test("synthetic OCR benchmark by capture condition", async ({ page }) => {
  test.setTimeout(300_000);
  await page.goto(url);
  const names = ["Aqua", "Glycerin", "Niacinamide", "Panthenol", "Limonene", "CI 77491"];
  const cases = [
    { name: "clear" }, { name: "blur", blur: 2.4 },
    { name: "shade", shade: true }, { name: "angle", angle: -6 },
    { name: "contrast", ink: "#bcbcbc" },
    { name: "rotate-crop", turns: 1, inset: 0.12 },
  ];
  for (const sample of cases) {
    const result = await page.evaluate(async ({sample, names}) => {
      const canvas = document.createElement("canvas");
      const side = 1100;
      canvas.width = side;
      canvas.height = side;
      const ctx = canvas.getContext("2d");
      const light = ctx.createLinearGradient(0, 0, side, 0);
      light.addColorStop(0, sample.shade ? "#818181" : "#eeeeee");
      light.addColorStop(1, "#eeeeee");
      ctx.fillStyle = light;
      ctx.fillRect(0, 0, side, side);
      ctx.translate(side / 2, side / 2);
      ctx.rotate(((sample.angle || 0) - 90 * (sample.turns || 0)) * Math.PI / 180);
      ctx.fillStyle = sample.ink || "#222222";
      ctx.font = "36px Arial";
      ctx.filter = "blur(" + (sample.blur || 0) + "px)";
      ctx.fillText("INGREDIENTS:", -340, -80);
      ctx.fillText(names.slice(0, 3).join(", ") + ",", -340, -10);
      ctx.fillText(names.slice(3).join(", "), -340, 60);
      const blob = await new Promise(resolve => canvas.toBlob(resolve));
      return JSON.parse(await window.readCosmeticLabel(
        new Uint8Array(await blob.arrayBuffer()), sample.turns, sample.inset));
    }, {sample,names});
    const normalize = value => value.toLowerCase().replace(/\s+/g, " ").trim();
    const tokens = result.text.replace(/^ingredients\s*:/i, "").split(/[,\n]/).map(normalize);
    const hits = names.filter(name => tokens.includes(normalize(name))).length;
    console.log(sample.name, hits + "/" + names.length, "confidence", result.confidence, tokens);
    expect.soft(hits, sample.name).toBeGreaterThanOrEqual(sample.blur ? 3 : 5);
  }
});
