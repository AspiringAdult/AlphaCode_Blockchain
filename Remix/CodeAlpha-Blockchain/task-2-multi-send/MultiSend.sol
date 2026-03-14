// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSend {

    event EtherDistributed(
        address indexed sender,
        uint256 recipientCount,
        uint256 amountPerRecipient,
        uint256 remainder
    );

    event TransferSent(address indexed recipient, uint256 amount);

    function multiSend(address[] calldata recipients) external payable {

        require(recipients.length > 0, "No recipients provided");

        require(msg.value > 0, "Must send Ether");

        require(
            msg.value >= recipients.length,
            "Not enough Ether to split across all recipients"
        );

        uint256 amountPerRecipient = msg.value / recipients.length;
        uint256 remainder = msg.value % recipients.length;

        for (uint256 i = 0; i < recipients.length; i++) {

            require(
                recipients[i] != address(0),
                "Invalid recipient: zero address"
            );

            (bool success, ) = recipients[i].call{value: amountPerRecipient}("");

            require(success, "Transfer failed");

            emit TransferSent(recipients[i], amountPerRecipient);
        }

        if (remainder > 0) {
            (bool refundSuccess, ) = msg.sender.call{value: remainder}("");
            require(refundSuccess, "Refund failed");
        }

        emit EtherDistributed(msg.sender, recipients.length, amountPerRecipient, remainder);
    }

    receive() external payable {
        revert("Use multiSend() to send Ether");
    }
}