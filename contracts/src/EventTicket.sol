// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;


import "openzeppelin-contracts/contracts/token/ERC721/ERC721.sol"; // we use ERC721 because it provides functionality (ownership tracking,transfers) that we can leverage for our event ticketing system. Each ticket is represented as a unique token, and ERC721 provides the necessary functions to manage these tokens effectively. 
import "openzeppelin-contracts/contracts/access/AccessControl.sol"; //provides role based pernissions to restrict access to certain functions (like minting and check-in) to specific roles (minter and check-in staff). This helps ensure that only authorized users can perform sensitive operations, enhancing the security of our event ticketing system.

// contract definition for our event ticketing system, inheriting from ERC721 for token management and AccessControl for role-based access control.

contract  EventTicket is ERC721, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER=ROLE"); // ROLES - only your backend can mint tickets after Mpesa confrims payment
    bytes32 public constant CHECKIN_ROLE = keccak256("CHECKIN_ROLE"); //only your check-in staff can mark tickets as used at the event entrance

// why bytes? we use bytes32 for roles because it is a fixed-size data type that can efficiently store and compare role identifiers. By using keccak256 to hash role names, we can create unique and consistent identifiers for each role, which can be easily managed and checked within the AccessControl framework. This approach also helps prevent collisions and ensures that role checks are efficient in terms of gas usage.


// supply variables - we need to track how many tickets have been minted and enforce a maximum supply to prevent overselling. The totalMinted variable keeps track of how many tickets have been minted so far, while maxSupply defines the maximum number of tickets that can be sold for the event. This ensures that we do not exceed the venue capacity or the number of tickets allocated for the event.
    
    uint256 public immutable maxSupply; // fixed cap.set once and can never be changed 
    uint256 public totalMinted; // how many tickets have been minted so far


    //orderId => minted?
    mapping(bytes32 => bool) public orderUsed; // anti-double mint shield

    //tokenId => used at check-in?
    mapping (uint256 => bool) public used; // to track whether a ticket has been used for check-in. This allows us to prevent the same ticket from being used multiple times, ensuring that each ticket can only be checked in once at the event entrance.

    event TicketMinted(address indexed to, uint256 indexed tokenId, bytes32 indexed orderIdHash);
    event TicketUsed(uint256 indexed tokenId, address indexed operator);


    error SoldOut();
    error OrderAlreadyUsed();
    error AlreadyUsed();


    constructor(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        address admin,
        address minter,
        address checkin
    ) ERC721(name_,symbol_){
        maxSupply =maxSupply_;

        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, minter);
        _grantRole(CHECKIN_ROLE, checkin);

    }


    function mintFromOrder(address to, bytes32 orderIdHash)
        external
        onlyRole(MINTER_ROLE)
        returns (uint256 tokenId)

    {
        if (totalMinted >= maxSupply) revert SoldOut();
        if (orderUsed[orderIdHash]) revert OrderAlreadyUsed();

        orderUsed[orderIdHash] = true;

        tokenId = ++totalMinted;
        _safeMint(to,tokenId);

        emit TicketMinted(to, tokenId, orderIdHash);

 
   }

   function markUsed(uint256 tokenId)external onlyRole(CHECKIN_ROLE){
       if (used[tokenId]) revert AlreadyUsed();
       used[tokenId] = true;
       emit TicketUsed(tokenId, msg.sender);
   }

   function supportsInterface(bytes4 interfaceId)
    public
    view
    override(ERC721, AccessControl)
    returns (bool)
{
    return super.supportsInterface(interfaceId);
}


}

    
