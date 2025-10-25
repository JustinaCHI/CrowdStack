;; CrowdStack - Quadratic Funding Platform
;; A decentralized quadratic funding protocol on Stacks

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-round-not-active (err u104))
(define-constant err-round-ended (err u105))
(define-constant err-already-funded (err u106))
(define-constant err-unauthorized (err u107))

;; Data Variables
(define-data-var round-counter uint u0)
(define-data-var protocol-fee-rate uint u200) ;; 2% (in basis points)

;; Data Maps
(define-map grant-rounds
  uint
  {
    name: (string-ascii 50),
    description: (string-ascii 500),
    organizer: principal,
    matching-pool: uint,
    total-funded: uint,
    start-block: uint,
    end-block: uint,
    is-active: bool,
    is-finalized: bool
  }
)

(define-map initiatives
  { round-id: uint, initiative-id: uint }
  {
    beneficiary: principal,
    name: (string-ascii 50),
    description: (string-ascii 500),
    funds-received: uint,
    supporter-count: uint,
    is-active: bool
  }
)

(define-map initiative-counter
  uint
  uint
)

(define-map funding-records
  { round-id: uint, initiative-id: uint, supporter: principal }
  {
    amount: uint,
    block-height: uint
  }
)

(define-map initiative-supporters
  { round-id: uint, initiative-id: uint }
  (list 1000 principal)
)

;; Read-only functions
(define-read-only (get-grant-round (round-id uint))
  (map-get? grant-rounds round-id)
)

(define-read-only (get-initiative (round-id uint) (initiative-id uint))
  (map-get? initiatives { round-id: round-id, initiative-id: initiative-id })
)

(define-read-only (get-funding-record (round-id uint) (initiative-id uint) (supporter principal))
  (map-get? funding-records { round-id: round-id, initiative-id: initiative-id, supporter: supporter })
)

(define-read-only (get-round-counter)
  (var-get round-counter)
)

(define-read-only (get-initiative-count (round-id uint))
  (default-to u0 (map-get? initiative-counter round-id))
)

;; Helper function for square root using lookup table approach
;; This calculates sqrt for common supporter count values
(define-read-only (compute-sqrt (n uint))
  (if (<= n u1)
    n
    (if (<= n u4)
      u2
      (if (<= n u9)
        u3
        (if (<= n u16)
          u4
          (if (<= n u25)
            u5
            (if (<= n u36)
              u6
              (if (<= n u49)
                u7
                (if (<= n u64)
                  u8
                  (if (<= n u81)
                    u9
                    (if (<= n u100)
                      u10
                      (if (<= n u144)
                        u12
                        (if (<= n u196)
                          u14
                          (if (<= n u256)
                            u16
                            (if (<= n u400)
                              u20
                              (if (<= n u625)
                                u25
                                (if (<= n u900)
                                  u30
                                  (if (<= n u1600)
                                    u40
                                    (if (<= n u2500)
                                      u50
                                      (if (<= n u10000)
                                        u100
                                        (if (<= n u40000)
                                          u200
                                          (if (<= n u90000)
                                            u300
                                            (if (<= n u160000)
                                              u400
                                              (if (<= n u1000000)
                                                u1000
                                                u1000
                                              )
                                            )
                                          )
                                        )
                                      )
                                    )
                                  )
                                )
                              )
                            )
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Calculate matching allocation for an initiative using quadratic formula
(define-read-only (compute-matching-allocation (round-id uint) (initiative-id uint))
  (let
    (
      (round-data (unwrap! (get-grant-round round-id) u0))
      (initiative-data (unwrap! (get-initiative round-id initiative-id) u0))
      (pool-amount (get matching-pool round-data))
      (supporters (get supporter-count initiative-data))
    )
    ;; Quadratic funding formula: sqrt(supporter-count) * base-amount
    ;; In production, calculate sum of sqrt of individual funding amounts
    (if (> supporters u0)
      (* (compute-sqrt supporters) u1000000) ;; 1 STX per sqrt of supporters
      u0
    )
  )
)

;; Public functions

;; Create a new grant round
(define-public (create-grant-round 
  (name (string-ascii 50))
  (description (string-ascii 500))
  (duration-blocks uint))
  (let
    (
      (new-round-id (+ (var-get round-counter) u1))
      (start-block stacks-block-height)
      (end-block (+ stacks-block-height duration-blocks))
    )
    (map-set grant-rounds new-round-id {
      name: name,
      description: description,
      organizer: tx-sender,
      matching-pool: u0,
      total-funded: u0,
      start-block: start-block,
      end-block: end-block,
      is-active: true,
      is-finalized: false
    })
    (var-set round-counter new-round-id)
    (map-set initiative-counter new-round-id u0)
    (ok new-round-id)
  )
)

;; Add funds to matching pool
(define-public (deposit-matching-funds (round-id uint) (amount uint))
  (let
    (
      (round-data (unwrap! (get-grant-round round-id) err-not-found))
    )
    (asserts! (> amount u0) err-invalid-amount)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set grant-rounds round-id
      (merge round-data { matching-pool: (+ (get matching-pool round-data) amount) })
    )
    (ok true)
  )
)

;; Register an initiative to a grant round
(define-public (register-initiative
  (round-id uint)
  (name (string-ascii 50))
  (description (string-ascii 500)))
  (let
    (
      (round-data (unwrap! (get-grant-round round-id) err-not-found))
      (current-initiative-count (get-initiative-count round-id))
      (new-initiative-id (+ current-initiative-count u1))
    )
    (asserts! (get is-active round-data) err-round-not-active)
    (asserts! (< stacks-block-height (get end-block round-data)) err-round-ended)
    
    (map-set initiatives 
      { round-id: round-id, initiative-id: new-initiative-id }
      {
        beneficiary: tx-sender,
        name: name,
        description: description,
        funds-received: u0,
        supporter-count: u0,
        is-active: true
      }
    )
    (map-set initiative-counter round-id new-initiative-id)
    (ok new-initiative-id)
  )
)

;; Fund an initiative
(define-public (fund-initiative (round-id uint) (initiative-id uint) (amount uint))
  (let
    (
      (round-data (unwrap! (get-grant-round round-id) err-not-found))
      (initiative-data (unwrap! (get-initiative round-id initiative-id) err-not-found))
      (existing-funding (get-funding-record round-id initiative-id tx-sender))
    )
    (asserts! (get is-active round-data) err-round-not-active)
    (asserts! (>= stacks-block-height (get start-block round-data)) err-round-not-active)
    (asserts! (< stacks-block-height (get end-block round-data)) err-round-ended)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (is-none existing-funding) err-already-funded)
    
    ;; Transfer STX to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Record funding
    (map-set funding-records
      { round-id: round-id, initiative-id: initiative-id, supporter: tx-sender }
      { amount: amount, block-height: stacks-block-height }
    )
    
    ;; Update initiative stats
    (map-set initiatives
      { round-id: round-id, initiative-id: initiative-id }
      (merge initiative-data {
        funds-received: (+ (get funds-received initiative-data) amount),
        supporter-count: (+ (get supporter-count initiative-data) u1)
      })
    )
    
    ;; Update round stats
    (map-set grant-rounds round-id
      (merge round-data {
        total-funded: (+ (get total-funded round-data) amount)
      })
    )
    
    (ok true)
  )
)

;; Finalize grant round and enable withdrawals
(define-public (finalize-grant-round (round-id uint))
  (let
    (
      (round-data (unwrap! (get-grant-round round-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get organizer round-data)) err-unauthorized)
    (asserts! (>= stacks-block-height (get end-block round-data)) err-round-not-active)
    (asserts! (not (get is-finalized round-data)) err-already-exists)
    
    (map-set grant-rounds round-id
      (merge round-data { is-finalized: true, is-active: false })
    )
    (ok true)
  )
)

;; Withdraw funds (for initiative beneficiaries after round ends)
(define-public (withdraw-funds (round-id uint) (initiative-id uint))
  (let
    (
      (round-data (unwrap! (get-grant-round round-id) err-not-found))
      (initiative-data (unwrap! (get-initiative round-id initiative-id) err-not-found))
      (matching-allocation (compute-matching-allocation round-id initiative-id))
      (total-withdrawal (+ (get funds-received initiative-data) matching-allocation))
    )
    (asserts! (is-eq tx-sender (get beneficiary initiative-data)) err-unauthorized)
    (asserts! (get is-finalized round-data) err-round-not-active)
    
    ;; Transfer funds from contract to initiative beneficiary
    (try! (as-contract (stx-transfer? total-withdrawal tx-sender (get beneficiary initiative-data))))
    
    ;; Mark initiative as inactive
    (map-set initiatives
      { round-id: round-id, initiative-id: initiative-id }
      (merge initiative-data { is-active: false })
    )
    
    (ok total-withdrawal)
  )
)

;; Admin function to update protocol fee
(define-public (update-protocol-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-fee u1000) err-invalid-amount) ;; Max 10%
    (var-set protocol-fee-rate new-fee)
    (ok true)
  )
)