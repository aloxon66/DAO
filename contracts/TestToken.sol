// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/**
 * @title TestToken
 * @dev Merkle Treasury loyihasi uchun oddiy ERC-20 tokeni.
 * Barcha tokenlar konstruktor orqali deployerga beriladi.
 */
contract TestToken is ERC20 {
    constructor(uint256 initialSupply) ERC20("Merkle Test Token", "TST") {
        // Kontraktni joylashtirgan manzilga (deployer) barcha tokenlarni (initialSupply) mint qilish
        _mint(msg.sender, initialSupply);
    }
}