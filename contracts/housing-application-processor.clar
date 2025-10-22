;; title: housing-application-processor
;; version: 1.0.0
;; summary: Public housing application system with eligibility screening and waitlist management
;; description: Manages housing applications, eligibility verification, waitlist tracking, and unit assignment

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-eligible (err u105))
(define-constant err-not-on-waitlist (err u106))

;; Status constants
(define-constant status-pending u1)
(define-constant status-approved u2)
(define-constant status-denied u3)
(define-constant status-assigned u4)

;; Data Variables
(define-data-var application-counter uint u0)
(define-data-var waitlist-counter uint u0)

;; Data Maps
(define-map applications
    { application-id: (string-ascii 50) }
    {
        applicant: principal,
        applicant-name: (string-utf8 200),
        household-size: uint,
        annual-income: uint,
        submitted-at: uint,
        status: uint,
        reviewed-by: (optional principal),
        reviewed-at: (optional uint)
    }
)

(define-map waitlist
    { application-id: (string-ascii 50) }
    {
        position: uint,
        added-at: uint,
        priority-score: uint
    }
)

(define-map unit-assignments
    { application-id: (string-ascii 50) }
    {
        unit-id: (string-ascii 50),
        assigned-at: uint,
        assigned-by: principal
    }
)

(define-map authorized-officials
    { official: principal }
    { authorized: bool, added-at: uint }
)

(define-map waitlist-positions
    { position: uint }
    { application-id: (string-ascii 50) }
)

;; Private Functions
(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-official (official principal))
    (default-to false (get authorized (map-get? authorized-officials { official: official })))
)

(define-private (calculate-priority-score (household-size uint) (income uint))
    (let (
        (size-score (* household-size u10))
        (income-score (if (<= income u30000) u50 (if (<= income u50000) u30 u10)))
    )
        (+ size-score income-score)
    )
)

;; Public Functions
(define-public (submit-application
    (application-id (string-ascii 50))
    (applicant-name (string-utf8 200))
    (household-size uint)
    (annual-income uint))
    (begin
        (asserts! (is-none (map-get? applications { application-id: application-id })) err-already-exists)
        (map-set applications
            { application-id: application-id }
            {
                applicant: tx-sender,
                applicant-name: applicant-name,
                household-size: household-size,
                annual-income: annual-income,
                submitted-at: block-height,
                status: status-pending,
                reviewed-by: none,
                reviewed-at: none
            }
        )
        (var-set application-counter (+ (var-get application-counter) u1))
        (ok true)
    )
)

(define-public (approve-application (application-id (string-ascii 50)))
    (let ((application (unwrap! (map-get? applications { application-id: application-id }) err-not-found)))
        (asserts! (is-authorized-official tx-sender) err-unauthorized)
        (map-set applications
            { application-id: application-id }
            (merge application {
                status: status-approved,
                reviewed-by: (some tx-sender),
                reviewed-at: (some block-height)
            })
        )
        (ok true)
    )
)

(define-public (deny-application (application-id (string-ascii 50)))
    (let ((application (unwrap! (map-get? applications { application-id: application-id }) err-not-found)))
        (asserts! (is-authorized-official tx-sender) err-unauthorized)
        (map-set applications
            { application-id: application-id }
            (merge application {
                status: status-denied,
                reviewed-by: (some tx-sender),
                reviewed-at: (some block-height)
            })
        )
        (ok true)
    )
)

(define-public (add-to-waitlist (application-id (string-ascii 50)))
    (let (
        (application (unwrap! (map-get? applications { application-id: application-id }) err-not-found))
        (position (+ (var-get waitlist-counter) u1))
        (priority (calculate-priority-score (get household-size application) (get annual-income application)))
    )
        (asserts! (is-authorized-official tx-sender) err-unauthorized)
        (asserts! (is-eq (get status application) status-approved) err-not-eligible)
        (map-set waitlist
            { application-id: application-id }
            {
                position: position,
                added-at: block-height,
                priority-score: priority
            }
        )
        (map-set waitlist-positions
            { position: position }
            { application-id: application-id }
        )
        (var-set waitlist-counter position)
        (ok position)
    )
)

(define-public (assign-unit
    (application-id (string-ascii 50))
    (unit-id (string-ascii 50)))
    (let (
        (application (unwrap! (map-get? applications { application-id: application-id }) err-not-found))
        (waitlist-entry (unwrap! (map-get? waitlist { application-id: application-id }) err-not-on-waitlist))
    )
        (asserts! (is-authorized-official tx-sender) err-unauthorized)
        (asserts! (is-eq (get status application) status-approved) err-not-eligible)
        (map-set applications
            { application-id: application-id }
            (merge application { status: status-assigned })
        )
        (map-set unit-assignments
            { application-id: application-id }
            {
                unit-id: unit-id,
                assigned-at: block-height,
                assigned-by: tx-sender
            }
        )
        (ok true)
    )
)

(define-public (authorize-official (official principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-officials
            { official: official }
            { authorized: true, added-at: block-height }
        )
        (ok true)
    )
)

(define-public (revoke-official (official principal))
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (map-set authorized-officials
            { official: official }
            { authorized: false, added-at: block-height }
        )
        (ok true)
    )
)

;; Read-Only Functions
(define-read-only (get-application-info (application-id (string-ascii 50)))
    (ok (unwrap! (map-get? applications { application-id: application-id }) err-not-found))
)

(define-read-only (get-waitlist-position (application-id (string-ascii 50)))
    (ok (unwrap! (map-get? waitlist { application-id: application-id }) err-not-found))
)

(define-read-only (get-unit-assignment (application-id (string-ascii 50)))
    (ok (unwrap! (map-get? unit-assignments { application-id: application-id }) err-not-found))
)

(define-read-only (is-official-authorized (official principal))
    (ok (is-authorized-official official))
)

(define-read-only (get-total-applications)
    (ok (var-get application-counter))
)

(define-read-only (get-waitlist-length)
    (ok (var-get waitlist-counter))
)

(define-read-only (get-application-by-position (position uint))
    (ok (unwrap! (map-get? waitlist-positions { position: position }) err-not-found))
)

