// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity 0.8.18;

error EduFundDAO__OnlyMemberCanCallTheFunction();
error EduFundDAO__OnlyOwnerCanCallTheFunction();
error EduFundDAO__ProposalAlreadyCreated();
error EduFundDAO__MemberAlreadyExists();
error EduFundDAO__RequireMoreVotes();
error EduFundDAO__YouAlreadyVoted();
error EduFundDAO__AlredyExecuted();

contract EduFundDAO {
    address immutable i_owner;
    uint256 private proposalId;
    uint256 public VOTE_THRESHOLD = 5;

    struct proposal {
        address user;
        string name;
        string description;
        uint256 grade;
        uint256 votes;
        bool executed;
    }

    mapping(uint256 => proposal) proposalName;
    mapping(address => bool) isMember;
    mapping(address => bool) proposalOwner;
    mapping(address => mapping(uint256 id => bool)) private hasVoted;
    mapping(address => bool) isApproved;

    constructor() {
        i_owner = msg.sender;
    }

    modifier onlyOwner() {
        if (msg.sender != i_owner) {
            revert EduFundDAO__OnlyOwnerCanCallTheFunction();
        }
        _;
    }

    modifier OnlyMember() {
        if (isMember[msg.sender] != true) {
            revert EduFundDAO__OnlyMemberCanCallTheFunction();
        }
        _;
    }

    function joinDAO() public {
        if (isMember[msg.sender]) {
            revert EduFundDAO__MemberAlreadyExists();
        }
        isMember[msg.sender] = true;
    }

    function createPropsal(address user, string memory _name, string memory _des, uint256 _grade) external {
        if (proposalOwner[user] == true) {
            revert EduFundDAO__ProposalAlreadyCreated();
        }

        proposalOwner[user] = true;
        proposalId++;

        proposalName[proposalId] = proposal(user, _name, _des, _grade, 0, false);
    }

    function voting(uint256 _id) external OnlyMember {
        if (hasVoted[msg.sender][_id]) {
            revert EduFundDAO__YouAlreadyVoted();
        }
        hasVoted[msg.sender][_id] = true;

        proposalName[_id].votes += 1;
    }

    function executeProposal(uint256 _id) external {
        if (proposalName[_id].executed) {
            revert EduFundDAO__AlredyExecuted();
        }

        if (proposalName[_id].votes < VOTE_THRESHOLD) {
            revert EduFundDAO__RequireMoreVotes();
        }

        proposalName[_id].executed = true;
        isApproved[proposalName[_id].user] = true;
    }

    function getApprovedUser(address user) external view returns (bool) {
        return isApproved[user];
    }
}
