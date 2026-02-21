// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/EventTicket.sol";

contract DeployEventTicket is Script {
    function run() external returns (EventTicket deployed) {
        uint256 pk = vm.envUint("DEPLOYER_PRIVATE_KEY");

        address admin   = vm.envAddress("ADMIN_ADDRESS");
        address minter  = vm.envAddress("MINTER_ADDRESS");
        address checkin = vm.envAddress("CHECKIN_ADDRESS");

        string memory name = vm.envString("EVENT_NAME");
        string memory symbol = vm.envString("EVENT_SYMBOL");
        uint256 maxSupply = vm.envUint("EVENT_MAX_SUPPLY");

        vm.startBroadcast(pk);
        deployed = new EventTicket(name, symbol, maxSupply, admin, minter, checkin);
        vm.stopBroadcast();
    }
}