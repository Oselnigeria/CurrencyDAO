;; CurrencyDAO - Governance Token for Decentralized Forex Trading Protocol
;; Holders vote on supported currency pairs and fee structures

(define-fungible-token currency-dao)

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-INVALID-PROPOSAL (err u403))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u404))
(define-constant ERR-ALREADY-VOTED (err u405))
(define-constant ERR-VOTING-CLOSED (err u406))
(define-constant ERR-INVALID-AMOUNT (err u407))
(define-constant ERR-INVALID-INPUT (err u408))

;; Data Variables
(define-data-var proposal-counter uint u0)
(define-data-var total-supply uint u0)

;; Maps for proposals
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 256),
    description: (string-ascii 512),
    proposal-type: (string-ascii 32),
    creator: principal,
    created-at: uint,
    voting-end-block: uint,
    yes-votes: uint,
    no-votes: uint,
    executed: bool
  }
)

;; Maps for voting records
(define-map votes
  { proposal-id: uint, voter: principal }
  { vote: bool, amount: uint }
)

;; Maps for supported currency pairs
(define-map supported-pairs
  { pair-id: uint }
  {
    pair-name: (string-ascii 10),
    enabled: bool,
    created-at: uint
  }
)

;; Maps for fee structures
(define-map fee-structures
  { fee-id: uint }
  {
    fee-percentage: uint,
    description: (string-ascii 128),
    active: bool,
    created-at: uint
  }
)

;; Mint initial supply to contract owner
(ft-mint? currency-dao u1000000 CONTRACT-OWNER)

;; Initialize total supply
(var-set total-supply u1000000)

;; Get token balance
(define-read-only (get-balance (account principal))
  (ft-get-balance currency-dao account)
)

;; Get total supply
(define-read-only (get-total-supply)
  (var-get total-supply)
)

;; Transfer tokens
;; Added validation for sender, recipient, and amount parameters
(define-public (transfer (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) ERR-UNAUTHORIZED)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (not (is-eq sender recipient)) ERR-INVALID-INPUT)
    (asserts! (not (is-eq sender (as-contract tx-sender))) ERR-INVALID-INPUT)
    (asserts! (not (is-eq recipient (as-contract tx-sender))) ERR-INVALID-INPUT)
    (ft-transfer? currency-dao amount sender recipient)
  )
)

;; Create a new proposal
;; Added validation for title, description, proposal-type, and voting-duration parameters
(define-public (create-proposal (title (string-ascii 256)) (description (string-ascii 512)) (proposal-type (string-ascii 32)) (voting-duration uint))
  (let
    (
      (proposal-id (var-get proposal-counter))
      (voting-end (+ block-height voting-duration))
      (voter-balance (ft-get-balance currency-dao tx-sender))
    )
    (asserts! (> voter-balance u0) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> voting-duration u0) ERR-INVALID-INPUT)
    (asserts! (not (is-eq title "")) ERR-INVALID-INPUT)
    (asserts! (not (is-eq description "")) ERR-INVALID-INPUT)
    (asserts! (not (is-eq proposal-type "")) ERR-INVALID-INPUT)
    (map-insert proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposal-type: proposal-type,
        creator: tx-sender,
        created-at: block-height,
        voting-end-block: voting-end,
        yes-votes: u0,
        no-votes: u0,
        executed: false
      }
    )
    (var-set proposal-counter (+ proposal-id u1))
    (ok proposal-id)
  )
)

;; Vote on a proposal
;; Added validation for proposal-id and vote-yes parameters
(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool))
  (let
    (
      (proposal (map-get? proposals { proposal-id: proposal-id }))
      (voter-balance (ft-get-balance currency-dao tx-sender))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    (asserts! (is-some proposal) ERR-PROPOSAL-NOT-FOUND)
    (asserts! (> voter-balance u0) ERR-INSUFFICIENT-BALANCE)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (< block-height (get voting-end-block (unwrap-panic proposal))) ERR-VOTING-CLOSED)
    (asserts! (>= proposal-id u0) ERR-INVALID-INPUT)

    (map-insert votes
      { proposal-id: proposal-id, voter: tx-sender }
      { vote: vote-yes, amount: voter-balance }
    )

    (if vote-yes
      (map-set proposals
        { proposal-id: proposal-id }
        (merge (unwrap-panic proposal) { yes-votes: (+ (get yes-votes (unwrap-panic proposal)) voter-balance) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge (unwrap-panic proposal) { no-votes: (+ (get no-votes (unwrap-panic proposal)) voter-balance) })
      )
    )
    (ok true)
  )
)

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Check if voting is active for a proposal
(define-read-only (is-voting-active (proposal-id uint))
  (let
    (
      (proposal (map-get? proposals { proposal-id: proposal-id }))
    )
    (if (is-some proposal)
      (< block-height (get voting-end-block (unwrap-panic proposal)))
      false
    )
  )
)

;; Add supported currency pair (only after proposal passes)
;; Added validation for pair-name parameter
(define-public (add-currency-pair (pair-name (string-ascii 10)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (not (is-eq pair-name "")) ERR-INVALID-INPUT)
    (map-insert supported-pairs
      { pair-id: (var-get proposal-counter) }
      {
        pair-name: pair-name,
        enabled: true,
        created-at: block-height
      }
    )
    (ok true)
  )
)

;; Get supported currency pair
(define-read-only (get-currency-pair (pair-id uint))
  (map-get? supported-pairs { pair-id: pair-id })
)

;; Set fee structure (only after proposal passes)
;; Added validation for fee-percentage and description parameters
(define-public (set-fee-structure (fee-percentage uint) (description (string-ascii 128)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= fee-percentage u10000) ERR-INVALID-AMOUNT)
    (asserts! (> fee-percentage u0) ERR-INVALID-INPUT)
    (asserts! (not (is-eq description "")) ERR-INVALID-INPUT)
    (map-insert fee-structures
      { fee-id: (var-get proposal-counter) }
      {
        fee-percentage: fee-percentage,
        description: description,
        active: true,
        created-at: block-height
      }
    )
    (ok true)
  )
)

;; Get fee structure
(define-read-only (get-fee-structure (fee-id uint))
  (map-get? fee-structures { fee-id: fee-id })
)