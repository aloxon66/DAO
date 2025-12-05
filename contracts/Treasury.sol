// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

/**
 * @title Treasury
 * @dev Merkle Tree asosidagi g'azna. 
 * Tokenlarni ommaviy to'lash (mass payout) uchun Merkle isbotini tekshiradi.
 */
contract Treasury is Ownable {
    // G'azna saqlayotgan token (ERC20)
    IERC20 public immutable token; 

    // Joriy to'lov partiyasi uchun saqlangan Merkle Root hashi
    bytes32 public currentMerkleRoot; 

    // Pulni olgan manzillarni kuzatish uchun xarita (qayta talab qilishning oldini oladi)
    // mapping(address => bool) public isClaimed; 
    
    // Xavfsizlikni oshirish va har bir Rootni kuzatish uchun murakkabroq xarita:
    mapping(bytes32 => mapping(address => bool)) public isClaimed;

    constructor(address _tokenAddress) {
        token = IERC20(_tokenAddress);
    }

    /**
     * @notice Faqat egasi (DAO multisig) yangi Merkle Root o'rnatishi mumkin.
     * @param _newRoot Yangi to'lov partiyasining Merkle Root hashi.
     */
    function setMerkleRoot(bytes32 _newRoot) public onlyOwner {
        currentMerkleRoot = _newRoot;
    }

    /**
     * @notice Foydalanuvchi o'z ulushini da'vo qilishi mumkin.
     * @param _amount Foydalanuvchi da'vo qilayotgan miqdor (eng kichik birlikda, masalan, Wei).
     * @param _merkleProof Da'voni tasdiqlovchi Merkle isboti.
     */
    function claim(uint256 _amount, bytes32[] calldata _merkleProof) public {
        bytes32 root = currentMerkleRoot;
        
        // 1. Manzil avval shu Root uchun pul olmaganligini tekshirish
        require(!isClaimed[root][msg.sender], "Oldindan olingan.");

        // 2. Leaf (Manzil va Miqdor hashi)ni hosil qilish. 
        // Off-chain skriptdagi formula bilan bir xil bo'lishi SHART: keccak256(abi.encodePacked(address, uint256))
        bytes32 leaf = keccak256(abi.encodePacked(msg.sender, _amount));

        // 3. Merkle Isbotini Rootga nisbatan tekshirish
        bool isValid = MerkleProof.verify(_merkleProof, root, leaf);
        require(isValid, "Noto'g'ri Merkle Isboti.");

        // 4. Da'voni belgilash
        isClaimed[root][msg.sender] = true;

        // 5. Tokenlarni yuborish
        bool success = token.transfer(msg.sender, _amount);
        require(success, "Token o'tkazish muvaffaqiyatsiz.");
    }
}