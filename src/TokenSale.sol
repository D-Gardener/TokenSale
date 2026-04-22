//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import "lib/src/interfaces/IERC20.sol";

contract TokenSale {
    IERC20 public tokenContract;
    uint256 public price;
    address owner;

    uint256 public tokenSold;

    event Sold(address buyer, uint256 amount);

    constructor(uint256 _price) {
        price = _price;
        owner = msg.sender;
    }

    function buyToken(uint256 _numberOfToken) public payable {
        uint256 amount = safeMultiply(price, _numberOfToken);

        require(msg.value >= amount);

        uint256 scaledAmount = safeMultiply(_numberOfToken, 10 ** tokenContract.decimals());

        require(tokenContract.balanceOf(this) >= scaledAmount);

        emit Sold(msg.sender, _numberOfToken);

        tokenSold += _numberOfToken;

        require(tokenContract.transfer(msg.sender, scaledAmount));
    }

    function endSale() {
        require(msg.sender == owner);

        require(tokenContract.transfer(owner, tokenContract.balanceOf(this)));

        (bool sent, ) = msg.sender.call{value: address(this).balance}("");
        require(sent);
    }
}