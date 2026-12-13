// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract TourPackageEscrow {
    // State variables must be inside the contract
    address public owner;
    address public tourist;

    struct Service {
        address payable merchant;
        uint256 paymentAmount;
        bool paid;
        bool completed;
    }

    Service[] public services;
    uint256 public totalDeposit;
    bool public initialized;
    bool public finalized;

    constructor() {
        owner = msg.sender;
    }
    
    // Initialize contract with merchant addresses and nominal payment
    function setPackage(address[] memory _merchants, uint256[] memory _amounts, address _tourist) public payable {
        require(!initialized, "Already initialized");
        require(msg.value > 0, "Deposit required");
        require(_merchants.length == _amounts.length, "Invalid input");
        totalDeposit = msg.value;
        tourist = _tourist;
        for(uint i=0; i<_merchants.length; i++){
            services.push(Service(payable(_merchants[i]), _amounts[i], false, false));
        }
        initialized = true;
    }
    
    // Handler to simulate event, mark as completed, then pay merchant
    function completeActivity(uint serviceIdx) public {
        require(msg.sender == tourist, "Only tourist can trigger");
        require(serviceIdx < services.length, "Invalid service");
        Service storage svc = services[serviceIdx];
        require(!svc.completed, "Already completed");
        svc.completed = true;
        svc.paid = true;
        (bool sent, ) = svc.merchant.call{value: svc.paymentAmount}("");
        require(sent, "Failed to send");
    }
    
    // Finalize: tourist finishes journey; reward logic or refund left over
    function finalizeJourney() public {
        require(msg.sender == tourist, "Only tourist");
        finalized = true;
        // Optionally send remaining funds if ada
        uint256 remain = address(this).balance;
        if(remain > 0) {
            (bool sent, ) = tourist.call{value: remain}("");
            require(sent, "Refund failed");
        }
    }
    
    // Lihat layanan & status untuk check via dApp
    function getService(uint idx) public view returns (address merchant, uint amt, bool paid, bool done) {
        Service storage svc = services[idx];
        return (svc.merchant, svc.paymentAmount, svc.paid, svc.completed);
    }
}
