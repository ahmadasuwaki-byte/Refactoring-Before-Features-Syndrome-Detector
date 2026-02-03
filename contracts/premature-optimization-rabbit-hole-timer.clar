;; title: premature-optimization-rabbit-hole-timer
;; version: 1.0.0
;; summary: Tracks time spent on premature optimizations
;; description: Measures hours spent micro-optimizing code that runs infrequently

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Minimum performance improvement threshold (in percentage)
(define-constant min-improvement-threshold u5)

;; Data Variables
(define-data-var session-counter uint u0)
(define-data-var total-optimization-hours uint u0)

;; Data Maps

;; Stores optimization session details
(define-map optimization-sessions
  { session-id: uint }
  {
    developer: principal,
    code-module: (string-ascii 64),
    hours-spent: uint,
    performance-before: uint,
    performance-after: uint,
    usage-frequency: uint,
    timestamp: uint,
    is-active: bool
  }
)

;; Tracks developer statistics
(define-map developer-stats
  { developer: principal }
  {
    total-sessions: uint,
    total-hours: uint,
    efficient-optimizations: uint,
    wasteful-optimizations: uint
  }
)

;; Tracks code module optimization history
(define-map module-history
  { module-name: (string-ascii 64) }
  {
    optimization-count: uint,
    total-hours-spent: uint,
    last-optimized: uint
  }
)

;; Public Functions

;; Start a new optimization session
(define-public (start-optimization-session 
    (code-module (string-ascii 64))
    (hours-spent uint)
    (performance-before uint)
    (performance-after uint)
    (usage-frequency uint))
  (let
    (
      (session-id (+ (var-get session-counter) u1))
      (developer tx-sender)
      (current-time stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (> hours-spent u0) err-invalid-input)
    (asserts! (> performance-before u0) err-invalid-input)
    (asserts! (>= performance-after u0) err-invalid-input)
    
    ;; Create session
    (map-set optimization-sessions
      { session-id: session-id }
      {
        developer: developer,
        code-module: code-module,
        hours-spent: hours-spent,
        performance-before: performance-before,
        performance-after: performance-after,
        usage-frequency: usage-frequency,
        timestamp: current-time,
        is-active: true
      }
    )
    
    ;; Update counters
    (var-set session-counter session-id)
    (var-set total-optimization-hours (+ (var-get total-optimization-hours) hours-spent))
    
    ;; Update developer stats
    (update-developer-stats developer hours-spent performance-before performance-after)
    
    ;; Update module history
    (update-module-history code-module hours-spent current-time)
    
    (ok session-id)
  )
)

;; Close an optimization session
(define-public (close-session (session-id uint))
  (let
    (
      (session (unwrap! (map-get? optimization-sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get developer session)) err-unauthorized)
    (asserts! (get is-active session) err-invalid-input)
    
    (map-set optimization-sessions
      { session-id: session-id }
      (merge session { is-active: false })
    )
    (ok true)
  )
)

;; Update session details
(define-public (update-session
    (session-id uint)
    (hours-spent uint)
    (performance-after uint))
  (let
    (
      (session (unwrap! (map-get? optimization-sessions { session-id: session-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get developer session)) err-unauthorized)
    (asserts! (get is-active session) err-invalid-input)
    (asserts! (> hours-spent u0) err-invalid-input)
    
    (map-set optimization-sessions
      { session-id: session-id }
      (merge session { 
        hours-spent: hours-spent,
        performance-after: performance-after
      })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get session details
(define-read-only (get-session (session-id uint))
  (ok (map-get? optimization-sessions { session-id: session-id }))
)

;; Get developer statistics
(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-stats { developer: developer }))
)

;; Get module history
(define-read-only (get-module-history (module-name (string-ascii 64)))
  (ok (map-get? module-history { module-name: module-name }))
)

;; Calculate optimization efficiency
(define-read-only (calculate-efficiency (session-id uint))
  (let
    (
      (session (unwrap! (map-get? optimization-sessions { session-id: session-id }) err-not-found))
      (perf-before (get performance-before session))
      (perf-after (get performance-after session))
      (hours (get hours-spent session))
    )
    (if (is-eq perf-before u0)
      (ok u0)
      (let
        (
          (improvement (if (> perf-after perf-before)
            (/ (* (- perf-after perf-before) u100) perf-before)
            u0
          ))
        )
        (ok improvement)
      )
    )
  )
)

;; Check if optimization was worthwhile
(define-read-only (is-worthwhile-optimization (session-id uint))
  (let
    (
      (session (unwrap! (map-get? optimization-sessions { session-id: session-id }) err-not-found))
      (efficiency (unwrap-panic (calculate-efficiency session-id)))
      (usage-freq (get usage-frequency session))
    )
    (ok (and 
      (>= efficiency min-improvement-threshold)
      (> usage-freq u10)
    ))
  )
)

;; Get total optimization hours
(define-read-only (get-total-hours)
  (ok (var-get total-optimization-hours))
)

;; Get session count
(define-read-only (get-session-count)
  (ok (var-get session-counter))
)

;; Private Functions

;; Update developer statistics
(define-private (update-developer-stats 
    (developer principal)
    (hours uint)
    (perf-before uint)
    (perf-after uint))
  (let
    (
      (current-stats (default-to 
        { total-sessions: u0, total-hours: u0, efficient-optimizations: u0, wasteful-optimizations: u0 }
        (map-get? developer-stats { developer: developer })
      ))
      (is-efficient (and 
        (> perf-after perf-before)
        (>= (/ (* (- perf-after perf-before) u100) perf-before) min-improvement-threshold)
      ))
    )
    (map-set developer-stats
      { developer: developer }
      {
        total-sessions: (+ (get total-sessions current-stats) u1),
        total-hours: (+ (get total-hours current-stats) hours),
        efficient-optimizations: (if is-efficient 
          (+ (get efficient-optimizations current-stats) u1)
          (get efficient-optimizations current-stats)
        ),
        wasteful-optimizations: (if is-efficient
          (get wasteful-optimizations current-stats)
          (+ (get wasteful-optimizations current-stats) u1)
        )
      }
    )
  )
)

;; Update module optimization history
(define-private (update-module-history
    (module-name (string-ascii 64))
    (hours uint)
    (timestamp uint))
  (let
    (
      (current-history (default-to
        { optimization-count: u0, total-hours-spent: u0, last-optimized: u0 }
        (map-get? module-history { module-name: module-name })
      ))
    )
    (map-set module-history
      { module-name: module-name }
      {
        optimization-count: (+ (get optimization-count current-history) u1),
        total-hours-spent: (+ (get total-hours-spent current-history) hours),
        last-optimized: timestamp
      }
    )
  )
)

