// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;


import "openzeppelin-contracts/contracts/token/ERC721/ERC721.sol";
import "openzeppelin-contracts/contracts/access/AccessControl.sol";


contract  EventTicket is ERC721, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER=ROLE");
    bytes32 public constant CHECKIN_ROLE = keccak256("CHECKIN_ROLE");

    uint256 public immutable maxSupply;
    uint256 public totalMinted;


    //orderId => minted?
    mapping(bytes32 => bool) public orderUsed;

    //tokenId => used at check-in?
    mapping (uint256 => bool) public used;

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

    
