
;; title: GreenInitiative
;; version: 1.0.0
;; summary: A transparent voting platform for sustainability programs and eco-friendly policy adoption
;; description: This contract enables the creation and voting on green initiatives and sustainability proposals

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-VOTING-ENDED (err u103))
(define-constant ERR-INVALID-VOTING-PERIOD (err u104))
(define-constant ERR-PROPOSAL-ALREADY-EXISTS (err u105))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Data variables
(define-data-var proposal-counter uint u0)

;; Data structures
(define-map proposals
  { proposal-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    votes-for: uint,
    votes-against: uint,
    voting-end-block: uint,
    is-active: bool,
    proposal-type: (string-ascii 50)
  }
)

(define-map user-votes
  { proposal-id: uint, voter: principal }
  { vote: bool, block-voted: uint }
)

(define-map voter-registry
  { voter: principal }
  { is-registered: bool, registration-block: uint }
)

;; Public functions

;; Register as a voter
(define-public (register-voter)
  (let ((caller tx-sender))
    (map-set voter-registry
      { voter: caller }
      { is-registered: true, registration-block: block-height }
    )
    (ok true)
  )
)

;; Create a new green initiative proposal
(define-public (create-proposal
  (title (string-ascii 100))
  (description (string-ascii 500))
  (voting-duration uint)
  (proposal-type (string-ascii 50))
)
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
      (voting-end (+ block-height voting-duration))
    )
    (asserts! (> voting-duration u0) ERR-INVALID-VOTING-PERIOD)
    (asserts! (is-none (map-get? proposals { proposal-id: proposal-id })) ERR-PROPOSAL-ALREADY-EXISTS)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        votes-for: u0,
        votes-against: u0,
        voting-end-block: voting-end,
        is-active: true,
        proposal-type: proposal-type
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (caller tx-sender)
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (voter-info (map-get? voter-registry { voter: caller }))
    )
    ;; Check if voter is registered
    (asserts! (is-some voter-info) ERR-NOT-AUTHORIZED)
    (asserts! (get is-registered (unwrap-panic voter-info)) ERR-NOT-AUTHORIZED)

    ;; Check if proposal is active and voting period hasn't ended
    (asserts! (get is-active proposal) ERR-VOTING-ENDED)
    (asserts! (<= block-height (get voting-end-block proposal)) ERR-VOTING-ENDED)

    ;; Check if user hasn't voted yet
    (asserts! (is-none (map-get? user-votes { proposal-id: proposal-id, voter: caller })) ERR-ALREADY-VOTED)

    ;; Record the vote
    (map-set user-votes
      { proposal-id: proposal-id, voter: caller }
      { vote: vote-for, block-voted: block-height }
    )

    ;; Update vote counts
    (if vote-for
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-for: (+ (get votes-for proposal) u1) })
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge proposal { votes-against: (+ (get votes-against proposal) u1) })
      )
    )
    (ok true)
  )
)

;; Close voting on a proposal (can be called by anyone after voting period ends)
(define-public (close-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    )
    (asserts! (> block-height (get voting-end-block proposal)) ERR-VOTING-ENDED)
    (asserts! (get is-active proposal) ERR-VOTING-ENDED)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { is-active: false })
    )
    (ok true)
  )
)

;; Read-only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get user's vote on a specific proposal
(define-read-only (get-user-vote (proposal-id uint) (voter principal))
  (map-get? user-votes { proposal-id: proposal-id, voter: voter })
)

;; Check if user is registered to vote
(define-read-only (is-registered-voter (voter principal))
  (default-to false (get is-registered (map-get? voter-registry { voter: voter })))
)

;; Get current proposal counter
(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

;; Get proposal results (votes for vs against)
(define-read-only (get-proposal-results (proposal-id uint))
  (let
    (
      (proposal (map-get? proposals { proposal-id: proposal-id }))
    )
    (match proposal
      proposal-data
        (some {
          votes-for: (get votes-for proposal-data),
          votes-against: (get votes-against proposal-data),
          total-votes: (+ (get votes-for proposal-data) (get votes-against proposal-data)),
          is-active: (get is-active proposal-data),
          voting-end-block: (get voting-end-block proposal-data)
        })
      none
    )
  )
)

;; Check if proposal has passed (simple majority)
(define-read-only (has-proposal-passed (proposal-id uint))
  (let
    (
      (proposal (map-get? proposals { proposal-id: proposal-id }))
    )
    (match proposal
      proposal-data
        (let
          (
            (votes-for (get votes-for proposal-data))
            (votes-against (get votes-against proposal-data))
            (is-active (get is-active proposal-data))
          )
          (and
            (not is-active)
            (> votes-for votes-against)
            (> votes-for u0)
          )
        )
      false
    )
  )
)
