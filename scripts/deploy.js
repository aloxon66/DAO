// scripts/deploy.js
// Faqat Merkle Tree loyihasi uchun kerakli kontraktlarni joylashtiradi
const { ethers } = require("hardhat");

async function main() {
    const [deployer] = await ethers.getSigners();
    console.log("Kontraktlar joylashtirilmoqda, manzil:", deployer.address);

    // --- 1. TestToken ni joylashtirish ---
    // Kontrakt nomlari to'g'ri ekanligiga ishonch hosil qiling
    const TestToken = await ethers.getContractFactory("TestToken");
    const initialSupply = ethers.utils.parseUnits("1000000", 18); // 1 million TST
    const token = await TestToken.deploy(initialSupply);
    await token.deployed();
    console.log(`TestToken joylashtirildi: ${token.address}`);

    // --- 2. Treasury ni joylashtirish ---
    const Treasury = await ethers.getContractFactory("Treasury");
    const treasury = await Treasury.deploy(token.address); 
    await treasury.deployed();
    console.log(`Treasury joylashtirildi: ${treasury.address}`);

    // --- 3. Treasury ni tokenlar bilan ta'minlash ---
    const treasurySupply = ethers.utils.parseUnits("500000", 18); // 500,000 TST miqdori
    await token.transfer(treasury.address, treasurySupply); 
    console.log(`Treasury ${ethers.utils.formatUnits(treasurySupply, 18)} TST bilan ta'minlandi.`);

    console.log("\n✅ Joylashtirish muvaffaqiyatli yakunlandi.");
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});