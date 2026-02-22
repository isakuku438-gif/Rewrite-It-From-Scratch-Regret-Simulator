;; Hidden Complexity Rediscovery Rate Contract
;; Measures "oh THAT'S why it was coded that way" realizations per week
;; Tracks the learning curve of rediscovering architectural decisions

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-ALREADY-EXISTS (err u201))
(define-constant ERR-NOT-FOUND (err u202))
(define-constant ERR-INVALID-VALUE (err u203))
(define-constant ERR-INVALID-COMPLEXITY (err u204))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Complexity severity levels
(define-constant COMPLEXITY-TRIVIAL u1)
(define-constant COMPLEXITY-MODERATE u2)
(define-constant COMPLEXITY-SIGNIFICANT u3)
(define-constant COMPLEXITY-CRITICAL u4)
(define-constant COMPLEXITY-ARCHITECTURAL u5)

;; Discovery impact types
(define-constant IMPACT-MINOR-REFACTOR u1)
(define-constant IMPACT-MAJOR-REFACTOR u2)
(define-constant IMPACT-DESIGN-CHANGE u3)
(define-constant IMPACT-ROLLBACK u4)

;; Data variables
(define-data-var total-discoveries uint u0)
(define-data-var total-projects uint u0)
(define-data-var cumulative-complexity-score uint u0)
(define-data-var average-weekly-discovery-rate uint u0)

;; Project tracking
(define-map project-registry
  { project-id: uint }
  {
    project-name: (string-ascii 128),
    lead-developer: principal,
    start-block: uint,
    total-discoveries: uint,
    complexity-score: uint,
    weeks-elapsed: uint,
    status: (string-ascii 32)
  }
)

;; Complexity discoveries
(define-map complexity-discoveries
  { discovery-id: uint }
  {
    project-id: uint,
    discoverer: principal,
    feature-name: (string-ascii 256),
    complexity-level: uint,
    impact-type: uint,
    discovered-at-block: uint,
    time-to-discover-weeks: uint,
    original-assumption: (string-ascii 256),
    actual-reason: (string-ascii 256)
  }
)

;; Weekly statistics per project
(define-map weekly-stats
  { project-id: uint, week-number: uint }
  {
    discoveries-count: uint,
    total-complexity: uint,
    high-impact-count: uint,
    rollback-count: uint
  }
)

;; Developer learning curves
(define-map developer-learning
  { developer: principal, project-id: uint }
  {
    discoveries-made: uint,
    learning-velocity: uint,
    humility-score: uint,
    aha-moments: uint
  }
)

;; Feature complexity catalog
(define-map feature-complexity-catalog
  { project-id: uint, feature-hash: (buff 32) }
  {
    feature-name: (string-ascii 256),
    initial-estimate: uint,
    actual-complexity: uint,
    estimation-error: int
  }
)

;; Read-only functions

(define-read-only (get-project-info (project-id uint))
  (map-get? project-registry { project-id: project-id })
)

(define-read-only (get-discovery (discovery-id uint))
  (map-get? complexity-discoveries { discovery-id: discovery-id })
)

(define-read-only (get-weekly-stats (project-id uint) (week-number uint))
  (map-get? weekly-stats { project-id: project-id, week-number: week-number })
)

(define-read-only (get-developer-learning (developer principal) (project-id uint))
  (map-get? developer-learning { developer: developer, project-id: project-id })
)

(define-read-only (get-feature-complexity (project-id uint) (feature-hash (buff 32)))
  (map-get? feature-complexity-catalog { project-id: project-id, feature-hash: feature-hash })
)

(define-read-only (get-total-discoveries)
  (ok (var-get total-discoveries))
)

(define-read-only (get-total-projects)
  (ok (var-get total-projects))
)

(define-read-only (get-average-weekly-rate)
  (ok (var-get average-weekly-discovery-rate))
)

(define-read-only (calculate-project-rediscovery-rate (project-id uint))
  (let
    (
      (project-data (unwrap! (get-project-info project-id) ERR-NOT-FOUND))
      (discoveries (get total-discoveries project-data))
      (weeks (get weeks-elapsed project-data))
    )
    (if (is-eq weeks u0)
      (ok u0)
      (ok (/ discoveries weeks))
    )
  )
)

(define-read-only (calculate-complexity-average (project-id uint))
  (let
    (
      (project-data (unwrap! (get-project-info project-id) ERR-NOT-FOUND))
      (total-complexity (get complexity-score project-data))
      (discoveries (get total-discoveries project-data))
    )
    (if (is-eq discoveries u0)
      (ok u0)
      (ok (/ total-complexity discoveries))
    )
  )
)

;; Public functions

(define-public (register-project (project-id uint) (project-name (string-ascii 128)))
  (let
    (
      (existing (get-project-info project-id))
    )
    (asserts! (is-none existing) ERR-ALREADY-EXISTS)
    (map-set project-registry
      { project-id: project-id }
      {
        project-name: project-name,
        lead-developer: tx-sender,
        start-block: stacks-block-height,
        total-discoveries: u0,
        complexity-score: u0,
        weeks-elapsed: u0,
        status: "active"
      }
    )
    (var-set total-projects (+ (var-get total-projects) u1))
    (ok true)
  )
)

(define-public (log-complexity-discovery 
  (project-id uint)
  (feature-name (string-ascii 256))
  (complexity-level uint)
  (impact-type uint)
  (time-weeks uint)
  (original-assumption (string-ascii 256))
  (actual-reason (string-ascii 256))
)
  (let
    (
      (discovery-id (var-get total-discoveries))
      (project-data (unwrap! (get-project-info project-id) ERR-NOT-FOUND))
      (developer tx-sender)
    )
    (asserts! (and (>= complexity-level u1) (<= complexity-level u5)) ERR-INVALID-COMPLEXITY)
    (asserts! (and (>= impact-type u1) (<= impact-type u4)) ERR-INVALID-VALUE)
    
    ;; Record the discovery
    (map-set complexity-discoveries
      { discovery-id: discovery-id }
      {
        project-id: project-id,
        discoverer: developer,
        feature-name: feature-name,
        complexity-level: complexity-level,
        impact-type: impact-type,
        discovered-at-block: stacks-block-height,
        time-to-discover-weeks: time-weeks,
        original-assumption: original-assumption,
        actual-reason: actual-reason
      }
    )
    
    ;; Update project statistics
    (map-set project-registry
      { project-id: project-id }
      (merge project-data {
        total-discoveries: (+ (get total-discoveries project-data) u1),
        complexity-score: (+ (get complexity-score project-data) complexity-level),
        weeks-elapsed: time-weeks
      })
    )
    
    ;; Update global statistics
    (var-set total-discoveries (+ discovery-id u1))
    (var-set cumulative-complexity-score (+ (var-get cumulative-complexity-score) complexity-level))
    
    ;; Update weekly stats
    (unwrap-panic (update-weekly-stats project-id time-weeks complexity-level impact-type))
    
    ;; Update developer learning
    (unwrap-panic (update-developer-learning developer project-id complexity-level))
    
    (ok discovery-id)
  )
)

(define-public (record-aha-moment (project-id uint))
  (let
    (
      (developer tx-sender)
      (learning-data (default-to
        { discoveries-made: u0, learning-velocity: u0, humility-score: u0, aha-moments: u0 }
        (get-developer-learning developer project-id)
      ))
    )
    (map-set developer-learning
      { developer: developer, project-id: project-id }
      (merge learning-data { aha-moments: (+ (get aha-moments learning-data) u1) })
    )
    (ok (+ (get aha-moments learning-data) u1))
  )
)

(define-public (update-feature-estimate 
  (project-id uint)
  (feature-hash (buff 32))
  (feature-name (string-ascii 256))
  (initial-estimate uint)
  (actual-complexity uint)
)
  (let
    (
      (estimation-error (- (to-int actual-complexity) (to-int initial-estimate)))
    )
    (asserts! (> actual-complexity u0) ERR-INVALID-VALUE)
    (asserts! (> initial-estimate u0) ERR-INVALID-VALUE)
    
    (map-set feature-complexity-catalog
      { project-id: project-id, feature-hash: feature-hash }
      {
        feature-name: feature-name,
        initial-estimate: initial-estimate,
        actual-complexity: actual-complexity,
        estimation-error: estimation-error
      }
    )
    (ok estimation-error)
  )
)

(define-public (increment-humility-score (project-id uint))
  (let
    (
      (developer tx-sender)
      (learning-data (default-to
        { discoveries-made: u0, learning-velocity: u0, humility-score: u0, aha-moments: u0 }
        (get-developer-learning developer project-id)
      ))
    )
    (map-set developer-learning
      { developer: developer, project-id: project-id }
      (merge learning-data { humility-score: (+ (get humility-score learning-data) u1) })
    )
    (ok (+ (get humility-score learning-data) u1))
  )
)

(define-public (close-project (project-id uint))
  (let
    (
      (project-data (unwrap! (get-project-info project-id) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get lead-developer project-data)) ERR-NOT-AUTHORIZED)
    
    (map-set project-registry
      { project-id: project-id }
      (merge project-data { status: "completed" })
    )
    (ok true)
  )
)

;; Private functions

(define-private (update-weekly-stats (project-id uint) (week-number uint) (complexity uint) (impact uint))
  (let
    (
      (current-stats (default-to
        { discoveries-count: u0, total-complexity: u0, high-impact-count: u0, rollback-count: u0 }
        (get-weekly-stats project-id week-number)
      ))
      (is-high-impact (>= impact IMPACT-DESIGN-CHANGE))
      (is-rollback (is-eq impact IMPACT-ROLLBACK))
    )
    (map-set weekly-stats
      { project-id: project-id, week-number: week-number }
      {
        discoveries-count: (+ (get discoveries-count current-stats) u1),
        total-complexity: (+ (get total-complexity current-stats) complexity),
        high-impact-count: (+ (get high-impact-count current-stats) (if is-high-impact u1 u0)),
        rollback-count: (+ (get rollback-count current-stats) (if is-rollback u1 u0))
      }
    )
    (ok true)
  )
)

(define-private (update-developer-learning (developer principal) (project-id uint) (complexity uint))
  (let
    (
      (current-learning (default-to
        { discoveries-made: u0, learning-velocity: u0, humility-score: u0, aha-moments: u0 }
        (get-developer-learning developer project-id)
      ))
      (discoveries (get discoveries-made current-learning))
      (new-discoveries (+ discoveries u1))
      (new-velocity (if (> new-discoveries u0) (/ complexity new-discoveries) u0))
    )
    (map-set developer-learning
      { developer: developer, project-id: project-id }
      (merge current-learning {
        discoveries-made: new-discoveries,
        learning-velocity: new-velocity
      })
    )
    (ok true)
  )
)

(define-private (calculate-global-weekly-rate)
  (let
    (
      (total-disc (var-get total-discoveries))
      (total-proj (var-get total-projects))
    )
    (if (is-eq total-proj u0)
      u0
      (/ total-disc total-proj)
    )
  )
)

