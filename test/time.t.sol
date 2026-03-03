// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import  "../src/time.sol";

contract TestTime is Test{
    TimeProject vault;

    address user1 = address(1);
    address user2 = address(2);
    uint constant DEPOSIT = 1 ether;

    function setUp() public{
        vault = new TimeProject();
        vm.deal(user1,10 ether);
        vm.deal(user2, 10 ether);

    }

    function testDepositStoresBalance() public{
        vm.prank(user1);
        vault.deposit{value:DEPOSIT}();
        assertEq(vault.users(user1),DEPOSIT);
        assertEq(address(vault).balance , DEPOSIT);
    }

    function testWithdrawBefore7Days() public{
        vm.prank(user1);
        vault.deposit{value:DEPOSIT}();
        
        vm.prank(user1);
        vm.expectRevert("Minimum Time not reached");
        vault.withdraw(DEPOSIT);
    }

    function testWithdrawAfter7Days() public{
        vm.prank(user1);
        vault.deposit{value:DEPOSIT}();
        vm.warp(block.timestamp + 7 days);

        uint balanceBefore = user1.balance;

        vm.prank(user1);
        vault.withdraw(DEPOSIT);

        assertEq(vault.users(user1),0);
        assertEq(user1.balance , balanceBefore+DEPOSIT);
        assertEq(address(vault).balance,0);
    }

    function testCannotWithdrawMoreThanBalance() public{
        vm.prank(user1);
        vault.deposit{value:DEPOSIT}();

        vm.warp(block.timestamp+7 days);

        vm.prank(user1);
        vm.expectRevert("Insufficient balance");
        vault.withdraw(2 ether);
    }




}
