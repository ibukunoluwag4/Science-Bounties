🧪 Citizen Science Bounties Smart Contract

Overview

The Citizen Science Bounties contract is a Clarity smart contract that enables individuals or organizations to create, fund, and manage bounties for collecting verifiable real-world data. Participants can submit data entries to earn STX rewards once their submissions are verified by bounty creators or the contract owner.

This contract provides a decentralized and transparent mechanism for incentivizing citizen-driven data collection efforts such as environmental observations, urban data mapping, or community research.

🚀 Core Features
1. Bounty Creation

Creators can post new bounties with key details such as:

Title, Description, and Data Type

Reward Amount (in STX)

Location and Deadline

The reward amount is transferred to the contract upon bounty creation to ensure funds are available for payouts.

2. Data Submission

Participants (submitters) can submit data to any active bounty before its deadline. Each submission includes:

A data hash (for verifiable proof),

A data description, and

A location (for context).

Each user can submit only once per bounty to prevent spam or duplicate entries.

3. Verification & Payment

Only the bounty creator or the contract owner can verify and pay a submission.
Once verified:

The reward is transferred to the submitter.

The submission is marked as verified and paid, ensuring no double payments.

4. Bounty Management

Creators or the contract owner can:

Deactivate a bounty (stop accepting submissions).

Add additional funding to increase total rewards or replenish funds.

5. Transparency & Auditing

Anyone can view:

Bounty details

Submission details

User-specific submissions

Contract’s STX balance

Current counters for bounties and submissions

🛠️ Contract Functions
Public Functions
Function	Description
create-bounty(title, description, reward-amount, data-type, location, deadline)	Creates a new bounty and funds it with STX.
submit-data(bounty-id, data-hash, data-description, location)	Allows users to submit verified data for a bounty.
verify-and-pay-submission(submission-id)	Verifies a submission and pays the submitter. Restricted to the bounty creator or contract owner.
deactivate-bounty(bounty-id)	Deactivates a bounty to stop future submissions.
add-funding(bounty-id, amount)	Adds extra STX funding to a bounty’s reward pool.

Read-Only Functions
Function	Description
get-bounty(bounty-id)	Retrieves bounty details.
get-submission(submission-id)	Retrieves submission details.
get-user-submission(bounty-id, user)	Checks if a user has already submitted data for a bounty.
get-next-bounty-id()	Returns the ID for the next bounty.
get-next-submission-id()	Returns the ID for the next submission.
get-contract-balance()	Shows the STX balance held by the contract.

⚙️ Error Handling
Error Code	Meaning
u100	Operation restricted to owner or bounty creator.
u101	Record not found.
u102	Item already exists.
u103	Insufficient funds.
u104	Invalid input data.
u105	User has already submitted to this bounty.

💰 Workflow Example

Create a Bounty
A project owner funds and publishes a bounty.

Participants Submit Data
Users submit their data before the deadline.

Verification and Payment
The bounty creator reviews and verifies submissions.
Verified participants receive their STX rewards.

Deactivation (Optional)
Once complete, the creator can deactivate the bounty to close submissions.

🧩 Contract Design Principles

Transparency – All actions and funds are traceable on-chain.

Security – Funds are held in-contract to prevent unpaid bounties.

Fairness – Each participant can submit only once per bounty.

Flexibility – Creators can add funding or deactivate bounties anytime.

🔒 Permissions Summary
Role	Capabilities
Contract Owner	Full admin privileges, including verifying submissions and deactivating bounties.
Bounty Creator	Can verify and pay submissions for their own bounties, add funds, or deactivate them.
Submitter	Can submit data once per bounty and receive rewards upon verification.

🧠 Notes

All timestamps use block height for reliability.

All STX transfers are handled safely using stx-transfer?.

The contract enforces input validation for all user data.

📜 License
MIT License — freely usable and extensible with attribution.