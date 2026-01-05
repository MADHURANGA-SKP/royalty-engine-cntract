// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

/// @title PaymentSplitter
/// @notice Production-grade ETH splitter using pull payments
/// @dev Uses cumulative accounting to avoid rounding exploits

/// This system uses a running total for calculations involving 
/// money or other sensitive values, which prevents small rounding 
/// errors from adding up over time to create an exploit.

contract PaymentSplitter{
    /*//////////////////////////////////////////////////////////////
                                ERRORS
    //////////////////////////////////////////////////////////////*/
    error InvalidShares();    
    error NothingToWithdraw();  
    error NotAuthorized();

    /*//////////////////////////////////////////////////////////////
                                EVENTS
    //////////////////////////////////////////////////////////////*/
    event PaymentReceived(address indexed from, uint256 amount);
    event Withdrawn(address indexed to, uint256 amount); 

    /*//////////////////////////////////////////////////////////////
                                STORAGE
    //////////////////////////////////////////////////////////////*/
    
    // In Solidity, there is no native support for floating-point numbers
    // To handle values like "0.01%" or "5.5%", we instead
    // use Basis Points (BPS) to work with integers instead
    /// ex- // To find 5% of an amount:
    /// uint256 fee = (amount * 500) / BPS;
    /// Always multiply before dividing in Solidity to avoid precision loss (rounding down to zero)
    uint256 public constant BPS = 10_000;

    address[] public recipients;
    mapping(address => uint256) public shares; // in basis points
    mapping(address => uint256) public released;

    uint256 public totalReceived;
    uint256 public totalReleased;     

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/


    /// ShareholderSplitter ' title' not allowed for constructor
    /// @notice Initializes the contract with recipients and their corresponding shares.
    /// @dev The total sum of shares must equal the BPS constant (10_000, representing 100%).
    /// @param _recipients An array of addresses that will receive a portion of the funds.
    /// @param _shares An array of uint256 values representing the proportion of shares for each recipient.
    constructor(address[] memory _recipients, uint256[] memory _shares) {
        // Ensure that there is at least one recipient and that both arrays have the same length.
        if (_recipients.length == 0 || _recipients.length != _shares.length) {
            revert InvalidShares(); // Reverts if the inputs are invalid.
        }

        uint256 sum; // Variable to accumulate the total sum of all shares.

        // Iterate through all provided recipients and shares to validate and store them.
        for (uint256 i = 0; i < _shares.length; i++) {
            // Ensure no recipient address is the zero address (0x00...00).
            if (_recipients[i] == address(0)) revert InvalidShares();

            sum += _shares[i]; // Add the current share to the running total.

            // Store the recipient address in a dynamic array (used for iteration/indexing).
            recipients.push(_recipients[i]); 
            // Store the share amount associated with the recipient's address in a mapping.
            shares[_recipients[i]] = _shares[i]; 
        }

        // Final check: the accumulated sum of all shares must exactly equal the BPS constant (100%).
        if (sum != BPS) revert InvalidShares(); 
    }

    /*//////////////////////////////////////////////////////////////
                              RECEIVE
    //////////////////////////////////////////////////////////////*/
    receive() external payable {
        totalReceived += msg.value;
        emit PaymentReceived(msg.sender, msg.value);
    } 

    /*//////////////////////////////////////////////////////////////
                              WITHDRAW
    //////////////////////////////////////////////////////////////*/
    function withdraw() external {
        uint256 payment = _pending(msg.sender);
        if (payment == 0) revert NothingToWithdraw();

        released[msg.sender] += payment;
        totalReleased += payment;

        (bool ok, ) = msg.sender.call{value: payment}("");
        require(ok, "ETH_TRANSFER_FAILED");

        emit Withdrawn(msg.sender, payment);
    }  

    /*//////////////////////////////////////////////////////////////
                              VIEW
    //////////////////////////////////////////////////////////////*/
    function pending(address account) external view returns (uint256) {
        return _pending(account);
    }

    function _pending(address account) internal view returns (uint256) {
        uint256 share = shares[account];
        if (share == 0) return 0;

        uint256 entitled = (totalReceived * share) / BPS;
        return entitled - released[account];
    }     
}