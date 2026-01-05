// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import "forge-std/Script.sol";
import "forge-std/console2.sol";
import "../src/PaymentSplitter.sol";

/// @notice Import the Script utility from Forge for deployment logic
contract DeployPaymentSplitter is Script {
    /**
     * @notice The main entry point for the deployment script.
     */
    function run() external {
        // Initialize dynamic arrays to hold the addresses and their respective share allocations
        address[] memory recipients = new address[](3);
        uint256[] memory shares = new uint256[](3);

        // Fetch recipient addresses from environment variables for security and flexibility
        recipients[0] = vm.envAddress("ALICE");
        recipients[1] = vm.envAddress("BOB");
        recipients[2] = vm.envAddress("CAROL");

        // Define the allocation for each recipient (summing up to 10,000 BPS / 100%)
        shares[0] = 5000; // 50%
        shares[1] = 3000; // 30%
        shares[2] = 2000; // 20%

        // Start recording transactions to be sent to the blockchain (uses the deployer's private key)
        vm.startBroadcast();
        
        // Deploy the PaymentSplitter contract with the specified recipients and shares
        PaymentSplitter splitter = new PaymentSplitter(recipients, shares);
        
        // Stop recording transactions
        vm.stopBroadcast();

        // Log the deployed contract address to the console for easy reference
        console2.log("PaymentSplitter deployed at:", address(splitter));
    }
}
