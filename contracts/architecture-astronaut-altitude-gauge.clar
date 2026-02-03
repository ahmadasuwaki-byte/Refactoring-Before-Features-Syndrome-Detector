;; title: architecture-astronaut-altitude-gauge
;; version: 1.0.0
;; summary: Monitors abstraction complexity in software projects
;; description: Tracks abstraction layers and evaluates if complexity matches requirements

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-unauthorized (err u104))

;; Complexity thresholds
(define-constant simple-project-max-layers u3)
(define-constant medium-project-max-layers u6)
(define-constant complex-project-max-layers u10)

;; Project size categories
(define-constant size-small u1)
(define-constant size-medium u2)
(define-constant size-large u3)
(define-constant size-enterprise u4)

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var total-projects-tracked uint u0)
(define-data-var over-engineered-projects uint u0)

;; Data Maps

;; Stores project architecture details
(define-map projects
  { project-id: uint }
  {
    owner: principal,
    project-name: (string-ascii 64),
    abstraction-layers: uint,
    project-size: uint,
    requirements-count: uint,
    actual-features: uint,
    design-patterns-used: uint,
    lines-of-code: uint,
    created-at: uint,
    last-updated: uint,
    is-active: bool
  }
)

;; Tracks abstraction layer details for each project
(define-map abstraction-details
  { project-id: uint, layer-number: uint }
  {
    layer-name: (string-ascii 32),
    complexity-score: uint,
    is-necessary: bool,
    added-at: uint
  }
)

;; Tracks developer/team metrics
(define-map developer-metrics
  { developer: principal }
  {
    total-projects: uint,
    over-engineered-count: uint,
    well-designed-count: uint,
    average-complexity: uint
  }
)

;; Recommendations for simplification
(define-map simplification-recommendations
  { project-id: uint }
  {
    recommended-layers: uint,
    unnecessary-layers: uint,
    complexity-score: uint,
    recommendation-text: (string-ascii 128)
  }
)

;; Public Functions

;; Register a new project
(define-public (register-project
    (project-name (string-ascii 64))
    (abstraction-layers uint)
    (project-size uint)
    (requirements-count uint)
    (actual-features uint)
    (design-patterns-used uint)
    (lines-of-code uint))
  (let
    (
      (project-id (+ (var-get project-counter) u1))
      (owner tx-sender)
      (current-time stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (> abstraction-layers u0) err-invalid-input)
    (asserts! (and (>= project-size size-small) (<= project-size size-enterprise)) err-invalid-input)
    (asserts! (> requirements-count u0) err-invalid-input)
    
    ;; Create project
    (map-set projects
      { project-id: project-id }
      {
        owner: owner,
        project-name: project-name,
        abstraction-layers: abstraction-layers,
        project-size: project-size,
        requirements-count: requirements-count,
        actual-features: actual-features,
        design-patterns-used: design-patterns-used,
        lines-of-code: lines-of-code,
        created-at: current-time,
        last-updated: current-time,
        is-active: true
      }
    )
    
    ;; Update counters
    (var-set project-counter project-id)
    (var-set total-projects-tracked (+ (var-get total-projects-tracked) u1))
    
    ;; Check if over-engineered
    (if (is-over-engineered-internal project-id)
      (var-set over-engineered-projects (+ (var-get over-engineered-projects) u1))
      true
    )
    
    ;; Update developer metrics
    (update-developer-metrics owner project-id)
    
    ;; Generate recommendations
    (generate-recommendations project-id)
    
    (ok project-id)
  )
)

;; Add abstraction layer details
(define-public (add-abstraction-layer
    (project-id uint)
    (layer-number uint)
    (layer-name (string-ascii 32))
    (complexity-score uint)
    (is-necessary bool))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (current-time stacks-block-height)
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (<= layer-number (get abstraction-layers project)) err-invalid-input)
    
    (map-set abstraction-details
      { project-id: project-id, layer-number: layer-number }
      {
        layer-name: layer-name,
        complexity-score: complexity-score,
        is-necessary: is-necessary,
        added-at: current-time
      }
    )
    (ok true)
  )
)

;; Update project metrics
(define-public (update-project
    (project-id uint)
    (abstraction-layers uint)
    (actual-features uint)
    (lines-of-code uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (current-time stacks-block-height)
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    (asserts! (get is-active project) err-invalid-input)
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        abstraction-layers: abstraction-layers,
        actual-features: actual-features,
        lines-of-code: lines-of-code,
        last-updated: current-time
      })
    )
    
    ;; Regenerate recommendations
    (generate-recommendations project-id)
    
    (ok true)
  )
)

;; Archive a project
(define-public (archive-project (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner project)) err-unauthorized)
    
    (map-set projects
      { project-id: project-id }
      (merge project { is-active: false })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get project details
(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

;; Get abstraction layer details
(define-read-only (get-layer-details (project-id uint) (layer-number uint))
  (ok (map-get? abstraction-details { project-id: project-id, layer-number: layer-number }))
)

;; Get developer metrics
(define-read-only (get-developer-metrics (developer principal))
  (ok (map-get? developer-metrics { developer: developer }))
)

;; Get recommendations
(define-read-only (get-recommendations (project-id uint))
  (ok (map-get? simplification-recommendations { project-id: project-id }))
)

;; Check if project is over-engineered
(define-read-only (is-over-engineered (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (layers (get abstraction-layers project))
      (size (get project-size project))
      (features (get actual-features project))
      (requirements (get requirements-count project))
    )
    (ok (or
      ;; Too many layers for project size
      (and (is-eq size size-small) (> layers simple-project-max-layers))
      (and (is-eq size size-medium) (> layers medium-project-max-layers))
      ;; More patterns than features
      (> (get design-patterns-used project) features)
      ;; Features don't match requirements
      (< features (/ requirements u2))
    ))
  )
)

;; Calculate complexity ratio
(define-read-only (calculate-complexity-ratio (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (layers (get abstraction-layers project))
      (features (get actual-features project))
    )
    (if (is-eq features u0)
      (ok u0)
      (ok (/ (* layers u100) features))
    )
  )
)

;; Get total statistics
(define-read-only (get-total-stats)
  (ok {
    total-projects: (var-get total-projects-tracked),
    over-engineered: (var-get over-engineered-projects),
    project-counter: (var-get project-counter)
  })
)

;; Get recommended layer count
(define-read-only (get-recommended-layers (project-id uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (size (get project-size project))
      (features (get actual-features project))
    )
    (ok 
      (if (is-eq size size-small)
        (if (< features u5) u2 u3)
        (if (is-eq size size-medium)
          (if (< features u15) u4 u6)
          (if (is-eq size size-large)
            (if (< features u50) u7 u9)
            u10
          )
        )
      )
    )
  )
)

;; Private Functions

;; Internal check for over-engineering
(define-private (is-over-engineered-internal (project-id uint))
  (unwrap! (is-over-engineered project-id) false)
)

;; Update developer metrics
(define-private (update-developer-metrics (developer principal) (project-id uint))
  (let
    (
      (current-metrics (default-to
        { total-projects: u0, over-engineered-count: u0, well-designed-count: u0, average-complexity: u0 }
        (map-get? developer-metrics { developer: developer })
      ))
      (is-over-eng (is-over-engineered-internal project-id))
    )
    (map-set developer-metrics
      { developer: developer }
      {
        total-projects: (+ (get total-projects current-metrics) u1),
        over-engineered-count: (if is-over-eng
          (+ (get over-engineered-count current-metrics) u1)
          (get over-engineered-count current-metrics)
        ),
        well-designed-count: (if is-over-eng
          (get well-designed-count current-metrics)
          (+ (get well-designed-count current-metrics) u1)
        ),
        average-complexity: u0
      }
    )
  )
)

;; Generate simplification recommendations
(define-private (generate-recommendations (project-id uint))
  (let
    (
      (project (unwrap-panic (map-get? projects { project-id: project-id })))
      (current-layers (get abstraction-layers project))
      (recommended (unwrap-panic (get-recommended-layers project-id)))
      (unnecessary (if (> current-layers recommended) (- current-layers recommended) u0))
    )
    (map-set simplification-recommendations
      { project-id: project-id }
      {
        recommended-layers: recommended,
        unnecessary-layers: unnecessary,
        complexity-score: (/ (* current-layers u100) (get actual-features project)),
        recommendation-text: "Consider simplifying architecture"
      }
    )
  )
)

