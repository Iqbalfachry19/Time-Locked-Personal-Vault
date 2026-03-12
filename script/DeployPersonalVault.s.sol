// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/PersonalVault.sol";

contract DeployPersonalVault is Script {
    function run() external {
        uint256 unlockTime = vm.envUint("UNLOCK_TIME");

        vm.startBroadcast();
        new PersonalVault(unlockTime);
        vm.stopBroadcast();
    }
}