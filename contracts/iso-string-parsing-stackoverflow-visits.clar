;; title: iso-string-parsing-stackoverflow-visits
;; version: 1.0.0
;; summary: Monitors repeated visits to date-parsing Stack Overflow questions
;; description: A smart contract that tracks how many times developers return to the same
;;              Stack Overflow questions about ISO string parsing and date handling issues.
;;              Quantifies persistence patterns and common debugging cycles.

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-QUESTION-NOT-FOUND (err u201))
(define-constant ERR-INVALID-URL (err u202))
(define-constant ERR-INVALID-INPUT (err u203))
(define-constant ERR-VISIT-ALREADY-RECORDED (err u204))

;; Data variables
(define-data-var total-visits uint u0)
(define-data-var total-unique-questions uint u0)
(define-data-var visit-counter uint u0)
(define-data-var question-counter uint u0)

;; Question data structure
(define-map questions
  { question-id: uint }
  {
    url: (string-ascii 512),
    first-visitor: principal,
    total-visits: uint,
    unique-visitors: uint,
    created-block: uint
  }
)

;; Map URL to question ID for lookups
(define-map url-to-question
  { url: (string-ascii 512) }
  { question-id: uint }
)

;; Visit tracking
(define-map visits
  { visit-id: uint }
  {
    question-id: uint,
    visitor: principal,
    visit-block: uint,
    visit-count-at-time: uint
  }
)

;; Track visits per developer per question
(define-map developer-question-visits
  { developer: principal, question-id: uint }
  {
    visit-count: uint,
    first-visit-block: uint,
    last-visit-block: uint,
    is-repeat-visitor: bool
  }
)

;; Track developer overall statistics
(define-map developer-stats
  { developer: principal }
  {
    total-visits: uint,
    unique-questions: uint,
    repeat-visit-count: uint,
    last-visit-id: uint
  }
)

;; Helper function to validate URL format
(define-private (is-valid-url (url (string-ascii 512)))
  (and 
    (> (len url) u0)
    (<= (len url) u512)
  )
)

;; Record a visit to a Stack Overflow question
(define-public (record-visit (question-url (string-ascii 512)))
  (let
    (
      (caller tx-sender)
      (current-block stacks-block-height)
      (existing-question (map-get? url-to-question { url: question-url }))
    )
    ;; Validate URL
    (asserts! (is-valid-url question-url) ERR-INVALID-URL)
    
    (match existing-question
      question-data
        ;; Question exists, record visit
        (handle-existing-question-visit (get question-id question-data) question-url caller current-block)
      ;; New question, create and record visit
      (handle-new-question-visit question-url caller current-block)
    )
  )
)

;; Handle visit to existing question
(define-private (handle-existing-question-visit (q-id uint) (url (string-ascii 512)) (visitor principal) (block uint))
  (let
    (
      (question (unwrap! (map-get? questions { question-id: q-id }) ERR-QUESTION-NOT-FOUND))
      (dev-q-visits (default-to
        { visit-count: u0, first-visit-block: block, last-visit-block: block, is-repeat-visitor: false }
        (map-get? developer-question-visits { developer: visitor, question-id: q-id })
      ))
      (dev-stats (default-to
        { total-visits: u0, unique-questions: u0, repeat-visit-count: u0, last-visit-id: u0 }
        (map-get? developer-stats { developer: visitor })
      ))
      (new-visit-id (+ (var-get visit-counter) u1))
      (is-first-visit (is-eq (get visit-count dev-q-visits) u0))
      (new-visit-count (+ (get visit-count dev-q-visits) u1))
    )
    ;; Update visit counter
    (var-set visit-counter new-visit-id)
    
    ;; Record the visit
    (map-set visits
      { visit-id: new-visit-id }
      {
        question-id: q-id,
        visitor: visitor,
        visit-block: block,
        visit-count-at-time: new-visit-count
      }
    )
    
    ;; Update developer-question visit data
    (map-set developer-question-visits
      { developer: visitor, question-id: q-id }
      {
        visit-count: new-visit-count,
        first-visit-block: (if is-first-visit block (get first-visit-block dev-q-visits)),
        last-visit-block: block,
        is-repeat-visitor: (> new-visit-count u1)
      }
    )
    
    ;; Update question data
    (map-set questions
      { question-id: q-id }
      (merge question {
        total-visits: (+ (get total-visits question) u1),
        unique-visitors: (if is-first-visit (+ (get unique-visitors question) u1) (get unique-visitors question))
      })
    )
    
    ;; Update developer stats
    (map-set developer-stats
      { developer: visitor }
      {
        total-visits: (+ (get total-visits dev-stats) u1),
        unique-questions: (if is-first-visit (+ (get unique-questions dev-stats) u1) (get unique-questions dev-stats)),
        repeat-visit-count: (if is-first-visit (get repeat-visit-count dev-stats) (+ (get repeat-visit-count dev-stats) u1)),
        last-visit-id: new-visit-id
      }
    )
    
    ;; Update global counters
    (var-set total-visits (+ (var-get total-visits) u1))
    
    (ok new-visit-id)
  )
)

;; Handle visit to new question
(define-private (handle-new-question-visit (url (string-ascii 512)) (visitor principal) (block uint))
  (let
    (
      (new-question-id (+ (var-get question-counter) u1))
      (new-visit-id (+ (var-get visit-counter) u1))
      (dev-stats (default-to
        { total-visits: u0, unique-questions: u0, repeat-visit-count: u0, last-visit-id: u0 }
        (map-get? developer-stats { developer: visitor })
      ))
    )
    ;; Update counters
    (var-set question-counter new-question-id)
    (var-set visit-counter new-visit-id)
    
    ;; Create question entry
    (map-set questions
      { question-id: new-question-id }
      {
        url: url,
        first-visitor: visitor,
        total-visits: u1,
        unique-visitors: u1,
        created-block: block
      }
    )
    
    ;; Map URL to question ID
    (map-set url-to-question
      { url: url }
      { question-id: new-question-id }
    )
    
    ;; Record the visit
    (map-set visits
      { visit-id: new-visit-id }
      {
        question-id: new-question-id,
        visitor: visitor,
        visit-block: block,
        visit-count-at-time: u1
      }
    )
    
    ;; Initialize developer-question visits
    (map-set developer-question-visits
      { developer: visitor, question-id: new-question-id }
      {
        visit-count: u1,
        first-visit-block: block,
        last-visit-block: block,
        is-repeat-visitor: false
      }
    )
    
    ;; Update developer stats
    (map-set developer-stats
      { developer: visitor }
      {
        total-visits: (+ (get total-visits dev-stats) u1),
        unique-questions: (+ (get unique-questions dev-stats) u1),
        repeat-visit-count: (get repeat-visit-count dev-stats),
        last-visit-id: new-visit-id
      }
    )
    
    ;; Update global counters
    (var-set total-visits (+ (var-get total-visits) u1))
    (var-set total-unique-questions (+ (var-get total-unique-questions) u1))
    
    (ok new-visit-id)
  )
)

;; Get question data by ID
(define-read-only (get-question-data (question-id uint))
  (ok (map-get? questions { question-id: question-id }))
)

;; Get question ID by URL
(define-read-only (get-question-by-url (url (string-ascii 512)))
  (ok (map-get? url-to-question { url: url }))
)

;; Get visit count for a specific question by a developer
(define-read-only (get-question-visit-count (developer principal) (question-id uint))
  (ok (map-get? developer-question-visits { developer: developer, question-id: question-id }))
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-stats { developer: developer }))
)

;; Get visit data
(define-read-only (get-visit-data (visit-id uint))
  (ok (map-get? visits { visit-id: visit-id }))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-visits: (var-get total-visits),
    total-unique-questions: (var-get total-unique-questions),
    average-visits-per-question: (if (is-eq (var-get total-unique-questions) u0)
      u0
      (/ (var-get total-visits) (var-get total-unique-questions))
    )
  })
)

;; Get total visits count
(define-read-only (get-total-visits)
  (ok (var-get total-visits))
)

;; Get total unique questions
(define-read-only (get-total-unique-questions)
  (ok (var-get total-unique-questions))
)

;; Check if developer is a repeat visitor for a question
(define-read-only (is-repeat-visitor (developer principal) (question-id uint))
  (match (map-get? developer-question-visits { developer: developer, question-id: question-id })
    visit-data (ok (get is-repeat-visitor visit-data))
    (ok false)
  )
)

