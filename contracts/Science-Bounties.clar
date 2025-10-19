;; Citizen Science Bounties Contract
;; Pays users for collecting verifiable real-world data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-already-submitted (err u105))

;; Data Variables
(define-data-var next-bounty-id uint u0)
(define-data-var next-submission-id uint u0)

;; Data Maps
(define-map bounties
  { bounty-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    reward-amount: uint,
    data-type: (string-ascii 50),
    location: (string-ascii 100),
    deadline: uint,
    creator: principal,
    is-active: bool,
    total-funded: uint
  }
)

(define-map submissions
  { submission-id: uint }
  {
    bounty-id: uint,
    submitter: principal,
    data-hash: (string-ascii 64),
    data-description: (string-ascii 300),
    location: (string-ascii 100),
    timestamp: uint,
    is-verified: bool,
    is-paid: bool
  }
)

(define-map user-submissions
  { bounty-id: uint, submitter: principal }
  { submission-id: uint }
)

;; Create a new bounty
(define-public (create-bounty 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (reward-amount uint)
  (data-type (string-ascii 50))
  (location (string-ascii 100))
  (deadline uint))
  (let ((bounty-id (var-get next-bounty-id)))
    (asserts! (> (len title) u0) err-invalid-data)
    (asserts! (> (len description) u0) err-invalid-data)
    (asserts! (> reward-amount u0) err-invalid-data)
    (asserts! (> (len data-type) u0) err-invalid-data)
    (asserts! (> (len location) u0) err-invalid-data)
    (asserts! (> deadline block-height) err-invalid-data)

    (try! (stx-transfer? reward-amount tx-sender (as-contract tx-sender)))
    (map-set bounties
      { bounty-id: bounty-id }
      {
        title: title,
        description: description,
        reward-amount: reward-amount,
        data-type: data-type,
        location: location,
        deadline: deadline,
        creator: tx-sender,
        is-active: true,
        total-funded: reward-amount
      }
    )
    (var-set next-bounty-id (+ bounty-id u1))
    (ok bounty-id)
  )
)

;; Submit data for a bounty
(define-public (submit-data
  (bounty-id uint)
  (data-hash (string-ascii 64))
  (data-description (string-ascii 300))
  (location (string-ascii 100)))
  (let (
    (bounty (unwrap! (map-get? bounties { bounty-id: bounty-id }) err-not-found))
    (submission-id (var-get next-submission-id))
  )
    (asserts! (< bounty-id (var-get next-bounty-id)) err-not-found)
    (asserts! (> (len data-hash) u0) err-invalid-data)
    (asserts! (> (len data-description) u0) err-invalid-data)
    (asserts! (> (len location) u0) err-invalid-data)
    (asserts! (get is-active bounty) err-not-found)
    (asserts! (<= block-height (get deadline bounty)) err-not-found)
    (asserts! (is-none (map-get? user-submissions { bounty-id: bounty-id, submitter: tx-sender })) err-already-submitted)

    (map-set submissions
      { submission-id: submission-id }
      {
        bounty-id: bounty-id,
        submitter: tx-sender,
        data-hash: data-hash,
        data-description: data-description,
        location: location,
        timestamp: block-height,
        is-verified: false,
        is-paid: false
      }
    )

    (map-set user-submissions
      { bounty-id: bounty-id, submitter: tx-sender }
      { submission-id: submission-id }
    )

    (var-set next-submission-id (+ submission-id u1))
    (ok submission-id)
  )
)

;; Verify and pay for a submission (only bounty creator or contract owner)
(define-public (verify-and-pay-submission (submission-id uint))
  (let (
    (submission (unwrap! (map-get? submissions { submission-id: submission-id }) err-not-found))
    (bounty (unwrap! (map-get? bounties { bounty-id: (get bounty-id submission) }) err-not-found))
  )
    (asserts! (< submission-id (var-get next-submission-id)) err-not-found)
    (asserts! (or (is-eq tx-sender (get creator bounty)) (is-eq tx-sender contract-owner)) err-owner-only)
    (asserts! (not (get is-paid submission)) err-already-exists)

    (try! (as-contract (stx-transfer? (get reward-amount bounty) tx-sender (get submitter submission))))

    (map-set submissions
      { submission-id: submission-id }
      (merge submission { is-verified: true, is-paid: true })
    )

    (ok true)
  )
)

;; Deactivate a bounty (only creator or contract owner)
(define-public (deactivate-bounty (bounty-id uint))
  (let ((bounty (unwrap! (map-get? bounties { bounty-id: bounty-id }) err-not-found)))
    (asserts! (< bounty-id (var-get next-bounty-id)) err-not-found)
    (asserts! (or (is-eq tx-sender (get creator bounty)) (is-eq tx-sender contract-owner)) err-owner-only)

    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty { is-active: false })
    )

    (ok true)
  )
)

;; Add additional funding to a bounty
(define-public (add-funding (bounty-id uint) (amount uint))
  (let ((bounty (unwrap! (map-get? bounties { bounty-id: bounty-id }) err-not-found)))
    (asserts! (< bounty-id (var-get next-bounty-id)) err-not-found)
    (asserts! (> amount u0) err-invalid-data)
    (asserts! (get is-active bounty) err-not-found)

    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))

    (map-set bounties
      { bounty-id: bounty-id }
      (merge bounty { 
        total-funded: (+ (get total-funded bounty) amount),
        reward-amount: (+ (get reward-amount bounty) amount)
      })
    )

    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-bounty (bounty-id uint))
  (map-get? bounties { bounty-id: bounty-id })
)

(define-read-only (get-submission (submission-id uint))
  (map-get? submissions { submission-id: submission-id })
)

(define-read-only (get-user-submission (bounty-id uint) (user principal))
  (map-get? user-submissions { bounty-id: bounty-id, submitter: user })
)

(define-read-only (get-next-bounty-id)
  (var-get next-bounty-id)
)

(define-read-only (get-next-submission-id)
  (var-get next-submission-id)
)

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)