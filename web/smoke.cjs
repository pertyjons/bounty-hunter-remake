// Exercise the packaged site, including the JS/Wasm bridge and real Web Audio
// buffers. Headless Chrome needs no physical sound device.
const assert = require("node:assert/strict");
const { chromium } = require("playwright-core");

async function smoke() {
    const browser = await chromium.launch({
        channel: "chrome",
        args: ["--enable-unsafe-swiftshader"],
    });
    try {
        const page = await browser.newPage();
        const errors = [];
        page.on("pageerror", error => errors.push(error.message));
        page.on("console", message => {
            if (message.type() === "error") errors.push(message.text());
        });
        await page.addInitScript(() => {
            // Keep the drawn frame available for inspection between repaints.
            const getContext = HTMLCanvasElement.prototype.getContext;
            HTMLCanvasElement.prototype.getContext = function (type, options) {
                return getContext.call(this, type, { ...options, preserveDrawingBuffer: true });
            };
            window.blocks = [];
            const start = AudioBufferSourceNode.prototype.start;
            AudioBufferSourceNode.prototype.start = function (...args) {
                if (this.buffer.sampleRate !== this.context.sampleRate) throw Error("Rate mismatch");
                window.blocks.push(this.buffer.getChannelData(0).some(value => value !== 0));
                return start.apply(this, args);
            };
        });
        await page.goto("http://127.0.0.1:8765/");
        await page.click("button");
        await page.waitForFunction(() => window.blocks.includes(true));
        await page.keyboard.press("Enter");
        await page.waitForTimeout(300);
        await page.keyboard.press("Enter");
        await page.waitForFunction(() => {
            const preview = document.createElement("canvas").getContext("2d");
            preview.drawImage(document.querySelector("canvas"), 0, 0, 32, 32);
            const pixels = preview.getImageData(0, 0, 32, 32).data;
            return new Set(new Uint32Array(pixels.buffer)).size > 8;
        });
        await page.keyboard.press("F4");
        await page.waitForFunction(() =>
            window.blocks.length > 10 && window.blocks.slice(-10).every(active => !active));
        await page.evaluate(() => { window.blocks = []; });
        await page.keyboard.press("Space", { delay: 200 });
        await page.waitForFunction(() => window.blocks.includes(true));
        assert.deepEqual(errors, []);
    } finally {
        await browser.close();
    }
}

smoke().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
