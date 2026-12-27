(() => {
  const release = "https://cdn.jsdelivr.net/npm/tesseract.js@6.0.1/dist/";
  let tesseract;

  function loadEngine() {
    tesseract ??= new Promise((resolve, reject) => {
      const script = document.createElement("script");
      script.src = release + "tesseract.min.js";
      script.crossOrigin = "anonymous";
      script.integrity = "sha384-r1ru3tcf6FhnCFR4B7pIFG+BhFF9LlFtz/P1y4pblWn3AGs9y3lBx5SKLNf4+rED";
      script.onload = () => resolve(window.Tesseract);
      script.onerror = () => {
        script.remove();
        tesseract = undefined;
        reject(new Error("Could not load the OCR engine."));
      };
      document.head.append(script);
    });
    return tesseract;
  }

  async function preparePhoto(bytes, turns, inset) {
    const bitmap = await createImageBitmap(new Blob([bytes]));
    try {
      // Crop before downsampling so a small label keeps its native detail.
      const w = bitmap.width * (1 - 2 * inset);
      const h = bitmap.height * (1 - 2 * inset);
      const longest = Math.max(w, h);
      const scale = Math.min(2, Math.max(1650 / longest, Math.min(1, 3000 / longest)));
      const canvas = document.createElement("canvas");
      const width = Math.max(1, Math.round(w * scale));
      const height = Math.max(1, Math.round(h * scale));
      canvas.width = (turns % 2 ? height : width) + 24;
      canvas.height = (turns % 2 ? width : height) + 24;
      const ctx = canvas.getContext("2d", { willReadFrequently: true });
      ctx.fillStyle = "#fff";
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      ctx.save();
      ctx.translate(canvas.width / 2, canvas.height / 2);
      ctx.rotate(turns * Math.PI / 2);
      ctx.drawImage(bitmap, bitmap.width * inset, bitmap.height * inset, w, h,
        -width / 2, -height / 2, width, height);
      ctx.restore();
      const photo = ctx.getImageData(12, 12, canvas.width - 24, canvas.height - 24);
      const tones = new Uint32Array(256);
      for (let i = 0; i < photo.data.length; i += 4) {
        const tone = Math.round(0.299 * photo.data[i] + 0.587 * photo.data[i + 1] + 0.114 * photo.data[i + 2]);
        photo.data[i] = tone;
        tones[tone]++;
      }
      const percentile = (fraction) => {
        let count = 0;
        const target = fraction * photo.width * photo.height;
        return tones.findIndex((pixels) => (count += pixels) >= target);
      };
      const dark = percentile(0.01);
      const light = percentile(0.99);
      // Preserve smooth edges of blurred letters on evenly lit labels.
      // Sparse text may occupy less than 1% of the photograph.
      if (light - percentile(0.001) >= 80 && light - percentile(0.25) < 32 && percentile(0.5) >= 110) {
        for (let i = 0; i < photo.data.length; i += 4) {
          const value = (photo.data[i] - dark) * 255 / Math.max(40, light - dark);
          photo.data[i] = photo.data[i + 1] = photo.data[i + 2] = value;
        }
        ctx.putImageData(photo, 12, 12);
        return canvas;
      }
      // A box mean follows shadows across the package. Use a summed-area
      // table to keep the cost linear even for a large background window.
      const invert = percentile(0.5) < 110;
      const stride = photo.width + 1;
      const sums = new Uint32Array(stride * (photo.height + 1));
      for (let y = 0; y < photo.height; y++) {
        let row = 0;
        for (let x = 0; x < photo.width; x++) {
          const i = (y * photo.width + x) * 4;
          if (invert) photo.data[i] = 255 - photo.data[i];
          row += photo.data[i];
          sums[(y + 1) * stride + x + 1] = sums[y * stride + x + 1] + row;
        }
      }
      const radius = Math.max(15, Math.round(Math.max(width, height) / 48));
      for (let y = 0; y < photo.height; y++) {
        const top = Math.max(y - radius, 0);
        const bottom = Math.min(y + radius + 1, photo.height);
        for (let x = 0; x < photo.width; x++) {
          const left = Math.max(x - radius, 0);
          const right = Math.min(x + radius + 1, photo.width);
          const total = sums[bottom * stride + right] - sums[bottom * stride + left]
            - sums[top * stride + right] + sums[top * stride + left];
          const mean = total / ((right - left) * (bottom - top));
          const i = (y * photo.width + x) * 4;
          const value = 255 - Math.max(0, mean - photo.data[i] - 5) * 7;
          photo.data[i] = photo.data[i + 1] = photo.data[i + 2] = value;
        }
      }
      ctx.putImageData(photo, 12, 12);
      return canvas;
    } finally {
      bitmap.close();
    }
  }

  window.readCosmeticLabel = async (bytes, turns = 0, inset = 0) => {
    let expired = false;
    let worker;
    let timer;
    try {
      const recognize = async () => {
        const [engine, canvas] = await Promise.all([loadEngine(), preparePhoto(bytes, turns, inset)]);
        if (expired) return "";
        worker = await engine.createWorker("eng", 1, {
          workerPath: release + "worker.min.js",
          corePath: "https://cdn.jsdelivr.net/npm/tesseract.js-core@6.0.0",
        });
        if (expired) {
          await worker.terminate();
          return "";
        }
        const { data } = await worker.recognize(canvas, { rotateAuto: true });
        return JSON.stringify({ text: data.text.trim(), confidence: data.confidence });
      };
      const timeout = new Promise((_, reject) => {
        timer = setTimeout(() => {
          expired = true;
          reject(new Error("OCR timed out."));
        }, 75000);
      });
      return await Promise.race([recognize(), timeout]);
    } finally {
      clearTimeout(timer);
      if (worker) await worker.terminate();
    }
  };
})();
