// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;
import {Ownable, Ownable2Step} from "@openzeppelin/contracts/access/Ownable2Step.sol";
import {IERC20, SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {BscConfig, IBscToken} from "./BscConfig.sol";

contract BscTreasury is Ownable2Step {
    using SafeERC20 for IERC20;
    address public constant stable = BscConfig.USDT;
    event Withdrawn(address indexed recipient, uint256 amount);
    error InvalidTreasury();
    constructor(address initialOwner) Ownable(initialOwner) {
        if (block.chainid != BscConfig.CHAIN || IBscToken(stable).decimals() != 18) revert InvalidTreasury();
    }
    function withdraw(uint256 amount) external onlyOwner {
        if (amount == 0) revert InvalidTreasury();
        IERC20(stable).safeTransfer(msg.sender, amount);
        emit Withdrawn(msg.sender, amount);
    }
    function renounceOwnership() public pure override { revert InvalidTreasury(); }
}
