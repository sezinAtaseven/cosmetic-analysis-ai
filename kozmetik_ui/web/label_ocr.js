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

  async function preparePhoto(bytes) {
    const bitmap = await createImageBitmap(new Blob([bytes]));
    try {
      const longest = Math.max(bitmap.width, bitmap.height);
      const scale = Math.min(2, Math.max(1200 / longest, Math.min(1, 3000 / longest)));
      const canvas = document.createElement("canvas");
      canvas.width = Math.max(1, Math.round(bitmap.width * scale)) + 24;
      canvas.height = Math.max(1, Math.round(bitmap.height * scale)) + 24;
      const ctx = canvas.getContext("2d", { willReadFrequently: true });
      ctx.fillStyle = "#fff";
      ctx.fillRect(0, 0, canvas.width, canvas.height);
      ctx.drawImage(bitmap, 12, 12, canvas.width - 24, canvas.height - 24);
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
      const range = Math.max(light - dark, 40);
      for (let i = 0; i < photo.data.length; i += 4) {
        const value = (photo.data[i] - dark) * 255 / range;
        photo.data[i] = photo.data[i + 1] = photo.data[i + 2] = value;
      }
      ctx.putImageData(photo, 12, 12);
      return canvas;
    } finally {
      bitmap.close();
    }
  }

  window.readCosmeticLabel = async (bytes) => {
    let expired = false;
    let worker;
    let timer;
    try {
      const recognize = async () => {
        const [engine, canvas] = await Promise.all([loadEngine(), preparePhoto(bytes)]);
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
        return data.text.trim();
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
