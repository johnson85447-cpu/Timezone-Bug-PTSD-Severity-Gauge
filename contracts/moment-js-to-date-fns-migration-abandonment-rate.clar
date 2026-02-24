;; title: moment-js-to-date-fns-migration-abandonment-rate
;; version: 1.0.0
;; summary: Tracks the lifecycle of date library migration attempts and their abandonment rates
;; description: A smart contract that monitors how many times developers start migrating from moment.js
;;              to date-fns and subsequently abandon the effort. Provides statistical analysis
;;              of migration attempt success/failure patterns.

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-MIGRATION-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-ABANDONED (err u102))
(define-constant ERR-INVALID-INPUT (err u103))
(define-constant ERR-MIGRATION-ALREADY-EXISTS (err u104))

;; Data variables
(define-data-var total-migrations uint u0)
(define-data-var total-abandonments uint u0)
(define-data-var migration-counter uint u0)

;; Migration data structure
(define-map migrations
  { migration-id: uint }
  {
    developer: principal,
    start-block: uint,
    reason: (string-ascii 256),
    is-abandoned: bool,
    abandonment-block: uint,
    abandonment-reason: (string-ascii 256)
  }
)

;; Track migrations per developer
(define-map developer-migrations
  { developer: principal }
  {
    total-attempts: uint,
    abandoned-attempts: uint,
    last-migration-id: uint
  }
)

;; Track migration IDs by developer for enumeration
(define-map developer-migration-list
  { developer: principal, index: uint }
  { migration-id: uint }
)

;; Record a new migration attempt
(define-public (record-migration-attempt (reason (string-ascii 256)))
  (let
    (
      (caller tx-sender)
      (new-migration-id (+ (var-get migration-counter) u1))
      (current-block stacks-block-height)
      (dev-data (default-to 
        { total-attempts: u0, abandoned-attempts: u0, last-migration-id: u0 }
        (map-get? developer-migrations { developer: caller })
      ))
    )
    ;; Validate input
    (asserts! (> (len reason) u0) ERR-INVALID-INPUT)
    
    ;; Update migration counter
    (var-set migration-counter new-migration-id)
    
    ;; Store migration data
    (map-set migrations
      { migration-id: new-migration-id }
      {
        developer: caller,
        start-block: current-block,
        reason: reason,
        is-abandoned: false,
        abandonment-block: u0,
        abandonment-reason: ""
      }
    )
    
    ;; Update developer statistics
    (map-set developer-migrations
      { developer: caller }
      {
        total-attempts: (+ (get total-attempts dev-data) u1),
        abandoned-attempts: (get abandoned-attempts dev-data),
        last-migration-id: new-migration-id
      }
    )
    
    ;; Add to developer migration list
    (map-set developer-migration-list
      { developer: caller, index: (get total-attempts dev-data) }
      { migration-id: new-migration-id }
    )
    
    ;; Update global counter
    (var-set total-migrations (+ (var-get total-migrations) u1))
    
    (ok new-migration-id)
  )
)

;; Record when a migration attempt is abandoned
(define-public (record-abandonment (migration-id uint) (abandonment-reason (string-ascii 256)))
  (let
    (
      (migration (unwrap! (map-get? migrations { migration-id: migration-id }) ERR-MIGRATION-NOT-FOUND))
      (caller tx-sender)
      (current-block stacks-block-height)
      (dev-data (unwrap! (map-get? developer-migrations { developer: caller }) ERR-NOT-AUTHORIZED))
    )
    ;; Verify caller is the migration owner
    (asserts! (is-eq caller (get developer migration)) ERR-NOT-AUTHORIZED)
    
    ;; Check if already abandoned
    (asserts! (not (get is-abandoned migration)) ERR-ALREADY-ABANDONED)
    
    ;; Validate input
    (asserts! (> (len abandonment-reason) u0) ERR-INVALID-INPUT)
    
    ;; Update migration with abandonment data
    (map-set migrations
      { migration-id: migration-id }
      (merge migration {
        is-abandoned: true,
        abandonment-block: current-block,
        abandonment-reason: abandonment-reason
      })
    )
    
    ;; Update developer statistics
    (map-set developer-migrations
      { developer: caller }
      (merge dev-data {
        abandoned-attempts: (+ (get abandoned-attempts dev-data) u1)
      })
    )
    
    ;; Update global abandonment counter
    (var-set total-abandonments (+ (var-get total-abandonments) u1))
    
    (ok true)
  )
)

;; Get migration data by ID
(define-read-only (get-migration-data (migration-id uint))
  (ok (map-get? migrations { migration-id: migration-id }))
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-migrations { developer: developer }))
)

;; Calculate abandonment rate for a specific developer
(define-read-only (get-abandonment-rate (developer principal))
  (let
    (
      (stats (unwrap! (map-get? developer-migrations { developer: developer }) (ok u0)))
      (total (get total-attempts stats))
      (abandoned (get abandoned-attempts stats))
    )
    (if (is-eq total u0)
      (ok u0)
      (ok (* (/ (* abandoned u10000) total) u1)) ;; Return percentage * 100 for precision
    )
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-migrations: (var-get total-migrations),
    total-abandonments: (var-get total-abandonments),
    global-abandonment-rate: (if (is-eq (var-get total-migrations) u0)
      u0
      (* (/ (* (var-get total-abandonments) u10000) (var-get total-migrations)) u1)
    )
  })
)

;; Get total migration attempts
(define-read-only (get-total-attempts)
  (ok (var-get total-migrations))
)

;; Get total abandonments
(define-read-only (get-total-abandonments)
  (ok (var-get total-abandonments))
)

;; Get developer's migration ID by index
(define-read-only (get-developer-migration-by-index (developer principal) (index uint))
  (ok (map-get? developer-migration-list { developer: developer, index: index }))
)

;; Check if a migration exists
(define-read-only (migration-exists (migration-id uint))
  (ok (is-some (map-get? migrations { migration-id: migration-id })))
)

;; Get the current migration counter
(define-read-only (get-migration-counter)
  (ok (var-get migration-counter))
)

