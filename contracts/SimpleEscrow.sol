// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract SimpleEscrow is ReentrancyGuard {
    // 取引の状態を管理
    enum State { AWAITING_PAYMENT, AWAITING_DELIVERY, COMPLETE, REFUNDED }
    
    // 取引データ構造
    struct Transaction {
        address payable buyer;      // 買い手
        address payable seller;     // 売り手
        address arbiter;            // 仲裁者
        uint256 amount;             // 取引金額
        State state;                // 現在の状態
    }
    
    // 取引ID => 取引データ
    mapping(uint256 => Transaction) public transactions;
    uint256 public transactionCount;
    
    // イベント定義
    event TransactionCreated(uint256 indexed txId, address buyer, address seller, address arbiter, uint256 amount);
    event PaymentDeposited(uint256 indexed txId, address buyer, uint256 amount);
    event TransactionCompleted(uint256 indexed txId);
    event TransactionRefunded(uint256 indexed txId);
    
    // 修飾子：買い手のみ
    modifier onlyBuyer(uint256 _txId) {
        require(msg.sender == transactions[_txId].buyer, "Only buyer can call this");
        _;
    }
    
    // 修飾子：売り手のみ
    modifier onlySeller(uint256 _txId) {
        require(msg.sender == transactions[_txId].seller, "Only seller can call this");
        _;
    }
    
    // 修飾子：仲裁者のみ
    modifier onlyArbiter(uint256 _txId) {
        require(msg.sender == transactions[_txId].arbiter, "Only arbiter can call this");
        _;
    }
    
    // 修飾子：特定の状態でのみ実行可能
    modifier inState(uint256 _txId, State _state) {
        require(transactions[_txId].state == _state, "Invalid state");
        _;
    }

    // 取引作成機能
    function createTransaction(
        address payable _seller,
        address _arbiter
    ) external payable returns (uint256) {
        require(msg.value > 0, "Amount must be greater than 0");
        require(_seller != address(0), "Invalid seller address");
        require(_arbiter != address(0), "Invalid arbiter address");
        require(msg.sender != _seller, "Buyer and seller must be different");
        
        uint256 txId = transactionCount;
        
        transactions[txId] = Transaction({
            buyer: payable(msg.sender),
            seller: _seller,
            arbiter: _arbiter,
            amount: msg.value,
            state: State.AWAITING_DELIVERY
        });
        
        transactionCount++;
        
        emit TransactionCreated(txId, msg.sender, _seller, _arbiter, msg.value);
        emit PaymentDeposited(txId, msg.sender, msg.value);
        
        return txId;
    }

    // 取引完了機能（買い手が承認）
    function completeTransaction(uint256 _txId) 
        external 
        onlyBuyer(_txId) 
        inState(_txId, State.AWAITING_DELIVERY)
        nonReentrant 
    {
        Transaction storage txn = transactions[_txId];
        txn.state = State.COMPLETE;
        
        // 売り手に送金
        (bool success, ) = txn.seller.call{value: txn.amount}("");
        require(success, "Transfer to seller failed");
        
        emit TransactionCompleted(_txId);
    }
    
    // 返金機能（仲裁者が判断）
    function refundTransaction(uint256 _txId) 
        external 
        onlyArbiter(_txId) 
        nonReentrant 
    {
        Transaction storage txn = transactions[_txId];
        require(txn.state != State.COMPLETE, "Transaction already completed");
        require(txn.state != State.REFUNDED, "Transaction already refunded");
        
        txn.state = State.REFUNDED;
        
        // 買い手に返金
        (bool success, ) = txn.buyer.call{value: txn.amount}("");
        require(success, "Refund to buyer failed");
        
        emit TransactionRefunded(_txId);
    }
    
    // 取引情報取得
    function getTransaction(uint256 _txId) 
        external 
        view 
        returns (
            address buyer,
            address seller,
            address arbiter,
            uint256 amount,
            State state
        ) 
    {
        Transaction memory txn = transactions[_txId];
        return (txn.buyer, txn.seller, txn.arbiter, txn.amount, txn.state);
    }
}