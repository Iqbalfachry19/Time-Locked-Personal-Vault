// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/PersonalVault.sol";

contract PersonalVaultTest is Test {
    PersonalVault private vault;
    address private owner = address(0xA11CE);
    address private other = address(0xB0B);

    function setUp() public {
        vm.deal(owner, 10 ether);
        vm.deal(other, 10 ether);
        uint256 unlockTime = block.timestamp + 5 minutes;
        vm.prank(owner);
        vault = new PersonalVault(unlockTime);
    }

    function testDepositEmitsEvent() public {
        vm.prank(owner);
        vm.expectEmit(true, false, false, true);
        emit PersonalVault.Deposit(owner, 1 ether);
        vault.deposit{value: 1 ether}();
        assertEq(address(vault).balance, 1 ether);
    }

    function testDepositNonOwnerReverts() public {
        vm.prank(other);
        vm.expectRevert(PersonalVault.NotOwner.selector);
        vault.deposit{value: 1 ether}();
    }

    function testEarlyWithdrawReverts() public {
        vm.prank(owner);
        vault.deposit{value: 1 ether}();
        vm.prank(owner);
        vm.expectRevert(PersonalVault.FundsLocked.selector);
        vault.withdraw();
    }

    function testExtendLock() public {
        uint256 newUnlock = block.timestamp + 10 minutes;
        vm.prank(owner);
        vm.expectEmit(false, false, false, true);
        emit PersonalVault.LockExtended(newUnlock);
        vault.extendLock(newUnlock);
        assertEq(vault.unlockTime(), newUnlock);
    }

    function testExtendLockCannotReduce() public {
        uint256 earlier = block.timestamp + 3 minutes;
        vm.prank(owner);
        vm.expectRevert(PersonalVault.InvalidUnlockTime.selector);
        vault.extendLock(earlier);
    }

    function testWithdrawAfterUnlock() public {
        vm.prank(owner);
        vault.deposit{value: 2 ether}();
        vm.warp(block.timestamp + 6 minutes);
        uint256 ownerBefore = owner.balance;
        vm.prank(owner);
        vm.expectEmit(false, false, false, true);
        emit PersonalVault.Withdrawal(2 ether, block.timestamp);
        vault.withdraw();
        assertEq(address(vault).balance, 0);
        assertEq(owner.balance, ownerBefore + 2 ether);
    }

    function testWithdrawNoBalanceReverts() public {
        vm.warp(block.timestamp + 6 minutes);
        vm.prank(owner);
        vm.expectRevert(PersonalVault.NoBalance.selector);
        vault.withdraw();
    }
}
