// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TimeProject{
    mapping(address=>uint) public users;
    mapping(address=>uint) public unlockdates;

    function deposit() public payable{
        require(msg.value>0,"Must send Ether");
        users[msg.sender]+= msg.value;
        unlockdates[msg.sender] = block.timestamp + 7 days;
    }

    function withdraw(uint amount) public{
        require(block.timestamp>=unlockdates[msg.sender], "Minimum Time not reached");
        require(amount<=users[msg.sender],"Insufficient Balance");

        users[msg.sender] -= amount;
        (bool success,) = msg.sender.call{value:amount}("");
        require(success,"Withdraw failed");
    }

    function getBalance() public view returns(uint){
        return address(this).balance;
    }
}