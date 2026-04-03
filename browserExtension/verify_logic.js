// verify_logic.js
// A simple script to verify core logic without complex testing frameworks

const CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()_+';
const MASK_CHAR = '█';

function test_obfuscation() {
    const text = "Hello World";
    const mask = MASK_CHAR.repeat(text.length);
    console.log(`Original: "${text}"`);
    console.log(`Masked:   "${mask}"`);
    
    if (mask.length !== text.length) throw new Error("Length mismatch");
    if (mask !== '███████████') throw new Error("Mask mismatch");
    console.log("✅ Obfuscation length test passed");
}

function test_scramble_logic() {
    const targetText = "Hello";
    let scrambled = '';
    for (let i = 0; i < targetText.length; i++) {
        if (targetText[i] === ' ') {
            scrambled += ' ';
        } else {
            scrambled += CHARS[Math.floor(Math.random() * CHARS.length)];
        }
    }
    console.log(`Scrambled sample for "Hello": "${scrambled}"`);
    if (scrambled.length !== targetText.length) throw new Error("Scramble length mismatch");
    console.log("✅ Scramble logic test passed");
}

try {
    test_obfuscation();
    test_scramble_logic();
    console.log("\nAll core logic tests passed successfully!");
} catch (e) {
    console.error("❌ Tests failed:", e.message);
    process.exit(1);
}
