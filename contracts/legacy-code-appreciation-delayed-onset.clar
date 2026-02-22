;; Legacy Code Appreciation Delayed Onset Contract
;; Tracks how long until developers miss the "messy" old code that actually worked
;; Measures the inevitable regret cycle when teams rewrite from scratch

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-EXISTS (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INVALID-VALUE (err u103))
(define-constant ERR-INVALID-PHASE (err u104))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Appreciation phases
(define-constant PHASE-OPTIMISTIC u1)
(define-constant PHASE-REALITY-CHECK u2)
(define-constant PHASE-REGRET u3)
(define-constant PHASE-NOSTALGIA u4)

;; Data variables
(define-data-var total-developers uint u0)
(define-data-var total-appreciation-events uint u0)
(define-data-var average-onset-days uint u0)

;; Developer appreciation tracking
(define-map developer-appreciation
  { developer: principal }
  {
    rewrite-start-block: uint,
    appreciation-onset-block: uint,
    days-elapsed: uint,
    current-phase: uint,
    regret-intensity: uint,
    edge-cases-rediscovered: uint,
    old-bugs-missed: uint,
    new-bugs-introduced: uint
  }
)

;; Appreciation events log
(define-map appreciation-events
  { event-id: uint }
  {
    developer: principal,
    timestamp: uint,
    days-elapsed: uint,
    phase: uint,
    trigger-reason: (string-ascii 256)
  }
)

;; Phase statistics
(define-map phase-statistics
  { phase: uint }
  {
    total-entries: uint,
    average-duration: uint,
    min-duration: uint,
    max-duration: uint
  }
)

;; Edge case discoveries
(define-map edge-case-registry
  { developer: principal, case-id: uint }
  {
    description: (string-ascii 256),
    discovered-at-block: uint,
    severity: uint
  }
)

;; Read-only functions

(define-read-only (get-developer-appreciation (developer principal))
  (map-get? developer-appreciation { developer: developer })
)

(define-read-only (get-appreciation-event (event-id uint))
  (map-get? appreciation-events { event-id: event-id })
)

(define-read-only (get-phase-statistics (phase uint))
  (map-get? phase-statistics { phase: phase })
)

(define-read-only (get-total-developers)
  (ok (var-get total-developers))
)

(define-read-only (get-total-events)
  (ok (var-get total-appreciation-events))
)

(define-read-only (get-average-onset-days)
  (ok (var-get average-onset-days))
)

(define-read-only (get-edge-case (developer principal) (case-id uint))
  (map-get? edge-case-registry { developer: developer, case-id: case-id })
)

(define-read-only (calculate-regret-score (developer principal))
  (let
    (
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (edge-cases (get edge-cases-rediscovered appreciation-data))
      (old-bugs (get old-bugs-missed appreciation-data))
      (new-bugs (get new-bugs-introduced appreciation-data))
      (intensity (get regret-intensity appreciation-data))
    )
    (ok (* (+ edge-cases old-bugs new-bugs) intensity))
  )
)

;; Public functions

(define-public (register-rewrite-start)
  (let
    (
      (developer tx-sender)
      (existing (get-developer-appreciation developer))
    )
    (asserts! (is-none existing) ERR-ALREADY-EXISTS)
    (map-set developer-appreciation
      { developer: developer }
      {
        rewrite-start-block: stacks-block-height,
        appreciation-onset-block: u0,
        days-elapsed: u0,
        current-phase: PHASE-OPTIMISTIC,
        regret-intensity: u0,
        edge-cases-rediscovered: u0,
        old-bugs-missed: u0,
        new-bugs-introduced: u0
      }
    )
    (var-set total-developers (+ (var-get total-developers) u1))
    (ok true)
  )
)

(define-public (record-appreciation-onset (days-elapsed uint) (trigger-reason (string-ascii 256)))
  (let
    (
      (developer tx-sender)
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (event-id (var-get total-appreciation-events))
    )
    (asserts! (> days-elapsed u0) ERR-INVALID-VALUE)
    (asserts! (is-eq (get appreciation-onset-block appreciation-data) u0) ERR-ALREADY-EXISTS)
    
    ;; Update developer appreciation record
    (map-set developer-appreciation
      { developer: developer }
      (merge appreciation-data {
        appreciation-onset-block: stacks-block-height,
        days-elapsed: days-elapsed,
        current-phase: PHASE-REALITY-CHECK,
        regret-intensity: u1
      })
    )
    
    ;; Log the appreciation event
    (map-set appreciation-events
      { event-id: event-id }
      {
        developer: developer,
        timestamp: stacks-block-height,
        days-elapsed: days-elapsed,
        phase: PHASE-REALITY-CHECK,
        trigger-reason: trigger-reason
      }
    )
    
    (var-set total-appreciation-events (+ event-id u1))
    (unwrap-panic (update-average-onset days-elapsed))
    (unwrap-panic (update-phase-stats PHASE-REALITY-CHECK days-elapsed))
    (ok event-id)
  )
)

(define-public (advance-phase (new-phase uint))
  (let
    (
      (developer tx-sender)
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (current-phase (get current-phase appreciation-data))
    )
    (asserts! (<= new-phase PHASE-NOSTALGIA) ERR-INVALID-PHASE)
    (asserts! (> new-phase current-phase) ERR-INVALID-PHASE)
    
    (map-set developer-appreciation
      { developer: developer }
      (merge appreciation-data { current-phase: new-phase })
    )
    (ok true)
  )
)

(define-public (increment-regret-intensity)
  (let
    (
      (developer tx-sender)
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (current-intensity (get regret-intensity appreciation-data))
    )
    (map-set developer-appreciation
      { developer: developer }
      (merge appreciation-data { regret-intensity: (+ current-intensity u1) })
    )
    (ok (+ current-intensity u1))
  )
)

(define-public (record-edge-case (case-id uint) (description (string-ascii 256)) (severity uint))
  (let
    (
      (developer tx-sender)
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (current-cases (get edge-cases-rediscovered appreciation-data))
    )
    (asserts! (and (>= severity u1) (<= severity u10)) ERR-INVALID-VALUE)
    
    (map-set edge-case-registry
      { developer: developer, case-id: case-id }
      {
        description: description,
        discovered-at-block: stacks-block-height,
        severity: severity
      }
    )
    
    (map-set developer-appreciation
      { developer: developer }
      (merge appreciation-data { edge-cases-rediscovered: (+ current-cases u1) })
    )
    (ok true)
  )
)

(define-public (record-old-bug-missed)
  (let
    (
      (developer tx-sender)
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (current-count (get old-bugs-missed appreciation-data))
    )
    (map-set developer-appreciation
      { developer: developer }
      (merge appreciation-data { old-bugs-missed: (+ current-count u1) })
    )
    (ok (+ current-count u1))
  )
)

(define-public (record-new-bug-introduced)
  (let
    (
      (developer tx-sender)
      (appreciation-data (unwrap! (get-developer-appreciation developer) ERR-NOT-FOUND))
      (current-count (get new-bugs-introduced appreciation-data))
    )
    (map-set developer-appreciation
      { developer: developer }
      (merge appreciation-data { new-bugs-introduced: (+ current-count u1) })
    )
    (ok (+ current-count u1))
  )
)

;; Private functions

(define-private (update-average-onset (new-days uint))
  (let
    (
      (total-events (var-get total-appreciation-events))
      (current-avg (var-get average-onset-days))
      (new-avg (/ (+ (* current-avg total-events) new-days) (+ total-events u1)))
    )
    (var-set average-onset-days new-avg)
    (ok new-avg)
  )
)

(define-private (update-phase-stats (phase uint) (duration uint))
  (let
    (
      (current-stats (default-to 
        { total-entries: u0, average-duration: u0, min-duration: u999999, max-duration: u0 }
        (get-phase-statistics phase)
      ))
      (total-entries (get total-entries current-stats))
      (current-avg (get average-duration current-stats))
      (current-min (get min-duration current-stats))
      (current-max (get max-duration current-stats))
      (new-total (+ total-entries u1))
      (new-avg (/ (+ (* current-avg total-entries) duration) new-total))
      (new-min (if (< duration current-min) duration current-min))
      (new-max (if (> duration current-max) duration current-max))
    )
    (map-set phase-statistics
      { phase: phase }
      {
        total-entries: new-total,
        average-duration: new-avg,
        min-duration: new-min,
        max-duration: new-max
      }
    )
    (ok true)
  )
)

