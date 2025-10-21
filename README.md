 CurrencyDAO  Governance Token for Decentralized Forex Trading

CurrencyDAO is a governance token smart contract built on the Stacks blockchain using Clarity. It enables holders to vote on supported currency pairs and fee structures for a decentralized forex trading protocol.

 Features

 Fungible Token: ERC20 style token with transfer capabilities
 Governance Voting: Token holders can create and vote on proposals
 Currency Pair Management: Vote on which forex pairs are supported
 Fee Structure Governance: Vote on trading fee percentages
 Voting Records: Track all votes with voter balance snapshots
 Proposal Tracking: Complete proposal lifecycle management

 Token Details

 Total Supply: 1,000,000 CDAO tokens
 Decimals: 8 (standard for Stacks)
 Initial Owner: Contract deployer receives full initial supply

 Core Functions

 Token Operations
 getbalance(account)  Get token balance for an account
 gettotalsupply()  Get total token supply
 transfer(amount, sender, recipient)  Transfer tokens between accounts

 Governance
 createproposal(title, description, proposaltype, votingduration)  Create a new governance proposal
 voteonproposal(proposalid, voteyes)  Vote on an active proposal
 getproposal(proposalid)  Retrieve proposal details
 isvotingactive(proposalid)  Check if voting is still open

 Currency Pairs
 addcurrencypair(pairname)  Add a new supported currency pair
 getcurrencypair(pairid)  Retrieve currency pair details

 Fee Structures
 setfeestructure(feepercentage, description)  Set trading fee structure
 getfeestructure(feeid)  Retrieve fee structure details

 Proposal Types

Proposals can be of the following types:
 "currencypair"  Vote on adding new forex pairs
 "feestructure"  Vote on trading fee changes
 "governance"  General governance proposals

 Voting Mechanism

1. Token holders with a balance > 0 can create proposals
2. Voting duration is specified in blocks (approximately 10 minutes per block on Stacks)
3. Each token holder can vote once per proposal with their full balance
4. Votes are weighted by token balance at voting time
5. Voting closes after the specified duration

 Error Codes

 u401  Unauthorized (insufficient permissions)
 u402  Insufficient balance
 u403  Invalid proposal
 u404  Proposal not found
 u405  Already voted on this proposal
 u406  Voting period closed
 u407  Invalid amount

 Deployment

bash
clarinet check
clarinet test
clarinet deployment generate testnet


 Security Considerations

 Only token holders can vote
 One vote per holder per proposal
 Voting weight based on token balance
 Contract owner controls currency pair and fee structure execution
 All state changes are immutable once recorded

 License MIT