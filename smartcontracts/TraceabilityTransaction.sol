// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TraceabilityTransaction {

    struct TransactionRecord {
        uint256 id;
        address sender;
        string transactionType;
        string referenceNode;
        uint256 amount;
        string metadataHash;
        uint256 timestamp;
    }

    uint256 public transactionCount;

    mapping(uint256 => TransactionRecord) public transactions;

    event TransactionRecorded(
        uint256 indexed id,
        address indexed sender,
        string transactionType,
        string referenceNode,
        uint256 amount
    );

    function recordTransaction(
        string memory _transactionType,
        string memory _referenceNode,
        uint256 _amount,
        string memory _metadataHash
    ) public {

        transactionCount++;

        transactions[transactionCount] = TransactionRecord({
            id: transactionCount,
            sender: msg.sender,
            transactionType: _transactionType,
            referenceNode: _referenceNode,
            amount: _amount,
            metadataHash: _metadataHash,
            timestamp: block.timestamp
        });

        emit TransactionRecorded(
            transactionCount,
            msg.sender,
            _transactionType,
            _referenceNode,
            _amount
        );
    }

    function getTransaction(uint256 _id)
        public
        view
        returns (
            uint256,
            address,
            string memory,
            string memory,
            uint256,
            string memory,
            uint256
        )
    {
        TransactionRecord memory trx = transactions[_id];

        return (
            trx.id,
            trx.sender,
            trx.transactionType,
            trx.referenceNode,
            trx.amount,
            trx.metadataHash,
            trx.timestamp
        );
    }
}
