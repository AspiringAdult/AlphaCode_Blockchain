// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract PollingSystem {

    struct Poll {
        uint256 id;
        address creator;
        string  title;
        string[] options;
        uint256[] voteCounts;
        uint256 deadline;
        bool    exists;
    }

    uint256 public nextPollId;

    mapping(uint256 => Poll) private polls;

    mapping(uint256 => mapping(address => bool)) private hasVoted;

    event PollCreated(
        uint256 indexed pollId,
        address indexed creator,
        string  title,
        uint256 deadline
    );

    event VoteCast(
        uint256 indexed pollId,
        address indexed voter,
        uint256 optionIndex
    );

    function createPoll(
        string  calldata title,
        string[] calldata options,
        uint256 durationSeconds
    ) external returns (uint256 pollId) {

        require(options.length >= 2, "Poll must have at least 2 options");
        require(bytes(title).length > 0, "Poll title cannot be empty");
        require(durationSeconds > 0, "Duration must be greater than zero");

        pollId = nextPollId;
        nextPollId++;

        uint256 deadline = block.timestamp + durationSeconds;
        uint256[] memory initialCounts = new uint256[](options.length);

        polls[pollId] = Poll({
            id:         pollId,
            creator:    msg.sender,
            title:      title,
            options:    options,
            voteCounts: initialCounts,
            deadline:   deadline,
            exists:     true
        });

        emit PollCreated(pollId, msg.sender, title, deadline);
        return pollId;
    }

    function vote(uint256 pollId, uint256 optionIndex) external {

        require(polls[pollId].exists, "Poll does not exist");

        Poll storage poll = polls[pollId];

        require(block.timestamp <= poll.deadline, "Voting period has ended");
        require(!hasVoted[pollId][msg.sender], "You have already voted");
        require(optionIndex < poll.options.length, "Invalid option index");

        hasVoted[pollId][msg.sender] = true;
        poll.voteCounts[optionIndex] += 1;

        emit VoteCast(pollId, msg.sender, optionIndex);
    }

    function getWinner(uint256 pollId)
        external
        view
        returns (
            uint256 winnerIndex,
            string memory winnerOption,
            uint256 winnerVotes,
            bool isTie
        )
    {
        require(polls[pollId].exists, "Poll does not exist");

        Poll storage poll = polls[pollId];

        require(block.timestamp > poll.deadline, "Poll is still ongoing");

        uint256 totalVotes = 0;
        for (uint256 i = 0; i < poll.voteCounts.length; i++) {
            totalVotes += poll.voteCounts[i];
        }
        require(totalVotes > 0, "No votes were cast");

        uint256 highestVotes = 0;
        winnerIndex = 0;

        for (uint256 i = 0; i < poll.voteCounts.length; i++) {
            if (poll.voteCounts[i] > highestVotes) {
                highestVotes = poll.voteCounts[i];
                winnerIndex  = i;
            }
        }

        uint256 tieCount = 0;
        for (uint256 i = 0; i < poll.voteCounts.length; i++) {
            if (poll.voteCounts[i] == highestVotes) {
                tieCount++;
            }
        }
        isTie = (tieCount > 1);

        winnerVotes  = highestVotes;
        winnerOption = poll.options[winnerIndex];

        return (winnerIndex, winnerOption, winnerVotes, isTie);
    }

    function getPollInfo(uint256 pollId)
        external
        view
        returns (
            string memory title,
            address creator,
            uint256 deadline,
            bool isOpen,
            string[] memory options
        )
    {
        require(polls[pollId].exists, "Poll does not exist");
        Poll storage poll = polls[pollId];

        return (
            poll.title,
            poll.creator,
            poll.deadline,
            block.timestamp <= poll.deadline,
            poll.options
        );
    }

    function getVoteCounts(uint256 pollId)
        external
        view
        returns (uint256[] memory)
    {
        require(polls[pollId].exists, "Poll does not exist");
        return polls[pollId].voteCounts;
    }

    function checkHasVoted(uint256 pollId, address voter)
        external
        view
        returns (bool)
    {
        require(polls[pollId].exists, "Poll does not exist");
        return hasVoted[pollId][voter];
    }
}