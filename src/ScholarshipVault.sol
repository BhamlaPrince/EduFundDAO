// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.18;

import {EduFundDAO} from "./EduFundDAO.sol";

contract ScholarshipVault {
    string name;
    uint256 amountNeeded;
    uint256 grades;
    string description;
    bool funded;
    address userAddress;

    constructor(string memory _name, uint256 _amount, uint256 _grades, string memory _des, address _addr) {
        name = _name;
        amountNeeded = _amount;
        grades = _grades;
        description = _des;
        funded = false;
        userAddress = _addr;
    }
}
