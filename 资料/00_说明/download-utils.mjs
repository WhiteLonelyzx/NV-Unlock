
import https from "node:https";
import fs from "node:fs";

const url = "https://archive.cachyos.org/archive/cachyos-v3/nvidia-utils-610.43.03-1-x86_64_v3.pkg.tar.zst";
const dest = "D:\\deepseek harness work\\nv-uefi-unlocker\\inputs\\nvidia-utils-610.43.03-1-x86_64_v3.pkg.tar.zst";
const total = 314789539;

function once() {
  return new Promise((resolve) => {
    const have = fs.existsSync(dest) ? fs.statSync(dest).size : 0;
    if (have >= total) return resolve("done");
    const req = https.request(url, { headers: { Range: "bytes=" + have + "-" }, timeout: 60000 }, (res) => {
      if (res.statusCode !== 206 && res.statusCode !== 200) { resolve("http " + res.statusCode); return; }
      const ws = fs.createWriteStream(dest, { flags: "a" });
      res.pipe(ws);
      ws.on("finish", () => resolve("chunk"));
      ws.on("error", () => resolve("werr"));
      res.on("error", () => resolve("rerr"));
      res.on("aborted", () => resolve("aborted"));
    });
    req.on("error", () => resolve("reqerr"));
    req.on("timeout", () => { req.destroy(); resolve("timeout"); });
    req.end();
  });
}

for (let i = 0; i < 4000; i++) {
  const r = await once();
  const have = fs.existsSync(dest) ? fs.statSync(dest).size : 0;
  console.log(new Date().toISOString(), r, (have / 1e6).toFixed(1) + "MB");
  if (have >= total) { console.log("COMPLETE"); break; }
  await new Promise((r2) => setTimeout(r2, 3000));
}
