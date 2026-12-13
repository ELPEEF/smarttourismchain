// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

abstract contract TourEscrow {
    struct Service { address merchant; uint amount; bool paid; }
    mapping(uint => Service) public services;
    address public tourist;
    uint public totalPaid;
    uint public maxServices;  // <-- Added missing variable
    uint public tripEndTime;  // <-- Added missing variable

    // Mark functions as `virtual` for overriding
    function triggerEvent(uint serviceIdx) public virtual {
        require(serviceIdx < maxServices, "Invalid service index");
        Service storage service = services[serviceIdx];
        require(!service.paid, "Already paid");
        service.paid = true;
        payable(service.merchant).transfer(service.amount);
    }

    function finalize() public virtual {
        require(block.timestamp > tripEndTime, "Too early to finalize");
        payable(tourist).transfer(address(this).balance);
    }

    // Optional: Mark unimplemented functions as `abstract` (if needed)
    // function bookPackage(...) public payable virtual;
}

contract MyTourEscrow is TourEscrow {
    // Override with `override` keyword
    function triggerEvent(uint serviceIdx) public override {
        // Custom implementation
        super.triggerEvent(serviceIdx); // Optional: Call parent logic
    }

    function finalize() public override {
        // Custom implementation
        super.finalize(); // Optional: Call parent logic
    }
}