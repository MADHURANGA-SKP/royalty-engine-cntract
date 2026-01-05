// SPDX-License-Identifier: UNKNOWN 
pragma solidity ^0.8.28;

import "forge-std/Test.sol";
import "../src/PaymentSplitter.sol";

contract PaymentSplitterTest is Test {
    PaymentSplitter splitter;

    address alice = address(0xA1);
    address bob   = address(0xB2);
    address carol = address(0xC3);

    /// @notice Initializes the test environment before each test case execution.
    function setUp() public {
        // Initialize an array of addresses to store the recipients of the funds
        address[] memory recipients = new address[](3);

        recipients[0] = alice;
        recipients[1] = bob;
        recipients[2] = carol;

        // Initialize an array of integers to store the shares (in BPS) for each recipient
        uint256[] memory shares = new uint256[](3);
        shares[0] = 5000; // Represents 50%
        shares[1] = 3000; // Represents 30%
        shares[2] = 2000; // Represents 20%

        // Deploy the PaymentSplitter contract with the recipient list and their share distribution
        splitter = new PaymentSplitter(recipients, shares);

        vm.deal(address(this), 10 ether);
    } 

    /// @notice Tests if the contract correctly distributes ETH based on the assigned BPS shares.
    function testSplitCorrectly() public {
        // Send 1 ether to the splitter contract via a low-level call to trigger the receive/fallback function
        (bool ok, ) = address(splitter).call{value: 1 ether}("");
        require(ok, "Transfer to splitter failed");

        // Set the next call's msg.sender to Alice to simulate her interacting with the contract
        vm.prank(alice);
        splitter.withdraw();

        // Verify Alice received 50% (0.5 ether) of the 1 ether total
        assertEq(alice.balance, 0.5 ether);

        // Set the next call's msg.sender to Bob
        vm.prank(bob);
        splitter.withdraw();

        // Verify Bob received 30% (0.3 ether) of the 1 ether total
        assertEq(bob.balance, 0.3 ether);

        // Set the next call's msg.sender to Carol
        vm.prank(carol);
        splitter.withdraw();

        // Verify Carol received 20% (0.2 ether) of the 1 ether total
        assertEq(carol.balance, 0.2 ether);
    } 

    /// @notice Verifies that the contract correctly aggregates multiple incoming payments 
    /// before a recipient performs a withdrawal. 
    function testMultiplePayments() public {
        // Perform the first deposit of 1 ether into the splitter contract
        // Note: address(splitter).call{value: 1 ether}("");
        
        // Perform a second deposit of 2 ether, bringing the total contract balance to 3 ether
        // Note: address(splitter).call{value: 2 ether}("");

        // Note: Return value of low-level calls not used as above,
        // low-level functions in Solidity—such as call, delegatecall, and staticcall—do not 
        // automatically revert the transaction if they fail. Instead, they return a boolean 
        // (true or false) to indicate success.

        // If you do not capture and check this boolean, your contract will continue executing even if the call failed

        // Capture the 'success' boolean and use 'require' to ensure the transfer actually worked
        (bool success1, ) = address(splitter).call{value: 1 ether}("");
        require(success1, "First deposit failed"); // Reverts the transaction if the call failed

        (bool success2, ) = address(splitter).call{value: 2 ether}("");
        require(success2, "Second deposit failed");

        // Set the message sender to Alice for the following call
        vm.prank(alice);
        // Alice withdraws her portion of the total accumulated balance
        splitter.withdraw();

        // Alice's share is 50% (5000 BPS). 50% of the 3 ether total should be 1.5 ether.
        assertEq(alice.balance, 1.5 ether);
    }    
    // Why This is Important,
    // No Automatic Revert: Unlike high-level function calls, low-level calls do not automatically revert the transaction if they fail.
    // Manual Error Handling: Developers must manually check the returned boolean value to determine if the call was successful.
    // Potential for Silent Failures: If the return value is not checked, a failed low-level call can lead to silent failures, where the contract continues executing subsequent code despite the failure

    // Security Best Practice: Always check the return value of low-level calls and handle failures appropriately to ensure the integrity of your contract's logic.
    // Existence Checks 



    /// * @notice Ensures that a recipient cannot withdraw funds twice for the same deposit.
    /// The second attempt should revert with a specific custom error.
    function testDoubleWithdrawFails() public {
        // Send an initial 1 ether deposit to the splitter contract
        (bool ok, ) = address(splitter).call{value: 1 ether}("");
        require(ok, "Initial deposit failed");

        // Simulate Alice performing her first valid withdrawal
        vm.prank(alice);
        splitter.withdraw();

        // Simulate Alice attempting to withdraw again immediately
        vm.prank(alice);
        
        // Instruct the test VM to expect the specific "NothingToWithdraw" error on the next call
        vm.expectRevert(PaymentSplitter.NothingToWithdraw.selector);
        
        // This call is expected to fail/revert because Alice's share of the current balance is now zero
        splitter.withdraw();
    }
}