// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/EventTicket.sol";

contract EventTicketTest is Test {
    EventTicket t;

    address admin  = address(0xA11CE);
    address minter = address(0xBEEF);
    address checkin = address(0xCAFE);

    address alice = address(0xD00D);
    address bob   = address(0xF00D);

    function setUp() public {
        t = new EventTicket("Nairobi Web3 Meetup", "NWT", 2, admin, minter, checkin);
    }

    function testMinterCanMint() public {
        bytes32 oid = keccak256("order-1");
        vm.prank(minter);
        uint256 tokenId = t.mintFromOrder(alice, oid);

        assertEq(tokenId, 1);
        assertEq(t.ownerOf(1), alice);
        assertTrue(t.orderUsed(oid));
        assertFalse(t.used(1));
    }

    function testNonMinterCannotMint() public {
        bytes32 oid = keccak256("order-1");
        vm.prank(alice);
        vm.expectRevert(); // AccessControl revert
        t.mintFromOrder(alice, oid);
    }

    function testOrderCannotMintTwice() public {
        bytes32 oid = keccak256("order-1");

        vm.startPrank(minter);
        t.mintFromOrder(alice, oid);
        vm.expectRevert(EventTicket.OrderAlreadyUsed.selector);
        t.mintFromOrder(bob, oid);
        vm.stopPrank();
    }

    function testCannotExceedSupply() public {
        vm.startPrank(minter);
        t.mintFromOrder(alice, keccak256("order-1"));
        t.mintFromOrder(bob, keccak256("order-2"));

        vm.expectRevert(EventTicket.SoldOut.selector);
        t.mintFromOrder(alice, keccak256("order-3"));
        vm.stopPrank();
    }

    function testCheckinCanMarkUsed() public {
        vm.prank(minter);
        t.mintFromOrder(alice, keccak256("order-1"));

        vm.prank(checkin);
        t.markUsed(1);

        assertTrue(t.used(1));
    }

    function testNonCheckinCannotMarkUsed() public {
        vm.prank(minter);
        t.mintFromOrder(alice, keccak256("order-1"));

        vm.prank(alice);
        vm.expectRevert(); // AccessControl revert
        t.markUsed(1);
    }

    function testCannotMarkUsedTwice() public {
        vm.prank(minter);
        t.mintFromOrder(alice, keccak256("order-1"));

        vm.startPrank(checkin);
        t.markUsed(1);

        vm.expectRevert(EventTicket.AlreadyUsed.selector);
        t.markUsed(1);
        vm.stopPrank();
    }
}