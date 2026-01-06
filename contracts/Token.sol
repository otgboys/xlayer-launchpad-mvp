// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title Token
 * @dev Simple ERC20 token with a fixed supply and a 90/10 vesting split.
 *      10% of the supply is minted to the deployer immediately.
 *      90% is held in the token contract and can be released to the deployer
 *      after a vesting duration by calling release(). Only the deployer (owner)
 *      can call release().
 */
contract Token is ERC20, Ownable {
    // Timestamp when vesting tokens become releasable
    uint256 public vestingReleaseTime;

    // Immutable amount expected to be vested (held in contract at deployment)
    uint256 public immutable vestedAmount;

    event Released(address indexed beneficiary, uint256 amount);

    /**
     * @param name_ Token name
     * @param symbol_ Token symbol
     * @param totalSupply_ Total fixed token supply (in token's smallest unit)
     * @param vestingDurationSeconds Duration (in seconds) from deployment until vested tokens can be released
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 totalSupply_,
        uint256 vestingDurationSeconds
    ) ERC20(name_, symbol_) {
        require(totalSupply_ > 0, "Token: total supply must be > 0");

        // Calculate 10% immediate and 90% vested amounts
        uint256 tenPercent = (totalSupply_ * 10) / 100;
        uint256 ninetyPercent = totalSupply_ - tenPercent;

        // Mint 10% to deployer, 90% to this contract for vesting
        _mint(msg.sender, tenPercent);
        _mint(address(this), ninetyPercent);

        vestedAmount = ninetyPercent;
        vestingReleaseTime = block.timestamp + vestingDurationSeconds;

        // Transfer ownership to deployer (Ownable does this by default in constructor)
    }

    /**
     * @dev Releases vested tokens to the deployer (owner) after vestingReleaseTime.
     *      Only callable by the owner.
     */
    function release() external onlyOwner {
        require(block.timestamp >= vestingReleaseTime, "Vesting: not yet releasable");

        uint256 amount = balanceOf(address(this));
        require(amount > 0, "Vesting: nothing to release");

        // transfer the entire contract balance to the owner
        _transfer(address(this), owner(), amount);

        emit Released(owner(), amount);
    }
}
