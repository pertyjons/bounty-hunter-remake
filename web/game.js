import * as bindings from "./bounty-hunter_bg.js";

const menu = document.querySelector("main");
const play = document.querySelector("button");
const status = document.querySelector('[role="status"]');
play.focus();

// Miniquad supplies the WebGL and input imports. Initialize both runtimes
// against the same instance before starting the game loop.
async function startGame(context) {
    importObject["./bounty-hunter_bg.js"] = bindings;
    const response = await fetch("./bounty-hunter_bg.wasm");
    if (!response.ok) throw new Error(response.statusText);
    const { instance } = await WebAssembly.instantiate(await response.arrayBuffer(), importObject);
    wasm_exports = instance.exports;
    wasm_memory = wasm_exports.memory;
    bindings.__wbg_set_wasm(wasm_exports);
    if (wasm_exports.crate_version() !== version) throw new Error("Miniquad version mismatch");
    if (context) bindings.set_audio_sample_rate(context.sampleRate);
    // wasm-bindgen starts the binary entry point here.
    wasm_exports.__wbindgen_start();
    menu.hidden = true;
    canvas.focus();
}

function startAudio(context) {
    // Schedule a short queue ahead of playback so uneven animation frames
    // don't interrupt the mixer. Use the context rate for every block.
    const rate = context.sampleRate;
    let next = 0;
    function pump() {
        if (context.state !== "running" || document.hidden) return;
        const now = context.currentTime;
        next = Math.max(now, next);
        while (next < now + 0.08) {
            const samples = bindings.audio_block();
            if (!samples) return;
            const buffer = context.createBuffer(2, samples.length / 2, rate);
            const left = buffer.getChannelData(0);
            const right = buffer.getChannelData(1);
            for (let i = 0; i < buffer.length; i++) {
                left[i] = samples[2 * i];
                right[i] = samples[2 * i + 1];
            }
            const source = context.createBufferSource();
            source.buffer = buffer;
            source.connect(context.destination);
            source.start(next);
            next += buffer.duration;
        }
    }
    setInterval(pump, 20);
    function resume() {
        if (context.state !== "running") context.resume().catch(console.warn);
    }
    canvas.addEventListener("keydown", resume);
    canvas.addEventListener("pointerdown", resume);
}

play.onclick = async () => {
    play.disabled = true;
    status.textContent = "Loading…";
    let context;
    try {
        context = new AudioContext();
        context.resume().catch(console.warn);
    } catch (error) {
        console.warn("Audio unavailable", error);
    }
    try {
        await startGame(context);
        if (context) startAudio(context);
    } catch (error) {
        console.error(error);
        status.textContent = "Could not start the game. Reload to try again.";
        context?.close();
    }
};
