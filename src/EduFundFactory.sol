// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.18;

error EduFundFactory__SendMoreEthToDonate();
error EduFundFactory__OnlyStudentCanCall();
error EduFundFactory__YourRequestIsNotApprovedYet();

import {ScholarshipVault} from "./ScholarshipVault.sol";
import {EduFundDAO} from "./EduFundDAO.sol";
import {TimeLockFund} from "./TimeLockedFund.sol";

contract EduFundFactory {
    EduFundDAO private DAO;
    TimeLockFund private Locker;
    uint256 private vaultId;
    address[] vaults;

    mapping(address => bool) isUser;
    mapping(uint256 vaultId => address vaultaddress) private userVault;
    mapping(uint256 vaultId => address user) private user;
    mapping(address vaultId => uint256 ID) private userToVaultId;
    mapping(uint256 => address) private userTimeLock;

    constructor(address _Dao, address _timeLock) {
        DAO = EduFundDAO(_Dao);
        Locker = TimeLockFund(_timeLock);
    }

    modifier onlyStudent() {
        if (isUser[msg.sender] != true) {
            revert EduFundFactory__OnlyStudentCanCall();
        }
        _;
    }

    function createVault(string memory _name, uint256 _amountNeeded, uint256 _grades, string memory _des) public {
        vaultId++;
        ScholarshipVault vault = new ScholarshipVault(_name, _amountNeeded, _grades, _des, msg.sender);
        vaults.push(address(vault));
        userVault[vaultId] = address(vault);
        user[vaultId] = msg.sender;
        userToVaultId[msg.sender] = vaultId;

        DAO.createPropsal(user[vaultId], _name, _des, _grades);
    }

    function fundStudent(uint256 _id, uint256 _amount) public {
        address userVaultAddress = userVault[_id];
        if (_amount < 0) {
            revert EduFundFactory__SendMoreEthToDonate();
        }
        Locker.lockFunds(_amount, userVaultAddress);
    }

    function withdraw() public onlyStudent {
        if (!DAO.getApprovedUser(msg.sender)) {
            revert EduFundFactory__YourRequestIsNotApprovedYet();
        }
        uint256 userVaultId = userToVaultId[msg.sender];
        address userVault = userVault[userVaultId];
        Locker.withdraw(userVault);

        (bool success,) = msg.sender.call{value: address(userVault).balance}("");
        require(success, "Transfer Failed");
    }
}
