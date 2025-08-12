// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract DecentralizedLottery {
    address public manager;
    address[] public players;
    uint public ticketPrice;
    bool public lotteryOpen;

    event TicketPurchased(address indexed player);
    event WinnerSelected(address indexed winner, uint prizeAmount);
    event LotteryReset();

    constructor(uint _ticketPrice) {
        manager = msg.sender;
        ticketPrice = _ticketPrice;
        lotteryOpen = true;
    }

    modifier onlyManager() {
        require(msg.sender == manager, "Only manager can perform this action.");
        _;
    }

    modifier isLotteryOpen() {
        require(lotteryOpen == true, "Lottery is closed.");
        _;
    }

    function buyTicket() public payable isLotteryOpen {
        require(msg.value == ticketPrice, "Incorrect ETH amount sent.");
        require(msg.sender != manager, "Manager cannot participate.");
        players.push(msg.sender);
        emit TicketPurchased(msg.sender);
    }

    function getPlayers() public view returns (address[] memory) {
        return players;
    }

    function getContractBalance() public view returns (uint) {
        return address(this).balance;
    }

    // Updated for PoS Ethereum compatibility
    function random() private view returns (uint) {
        return uint(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, players.length)));
    }

    function selectWinner() public onlyManager {
        require(players.length > 0, "No players in this round.");
        lotteryOpen = false; // prevent entries during payout

        uint index = random() % players.length;
        address payable winner = payable(players[index]);
        uint prizeAmount = address(this).balance;

        winner.transfer(prizeAmount);
        emit WinnerSelected(winner, prizeAmount);

        // Reset lottery
        delete players;
        lotteryOpen = true;
        emit LotteryReset();
    }
}
