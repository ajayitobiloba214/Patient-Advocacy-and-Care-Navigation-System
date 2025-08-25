;; Care Coordination and Monitoring Contract
;; Handles treatment coordination, decision support, quality monitoring, and outcome tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u400))
(define-constant ERR-CARE-TEAM-NOT-FOUND (err u401))
(define-constant ERR-TREATMENT-PLAN-NOT-FOUND (err u402))
(define-constant ERR-INVALID-INPUT (err u403))
(define-constant ERR-OUTCOME-NOT-FOUND (err u404))
(define-constant ERR-QUALITY-METRIC-NOT-FOUND (err u405))
(define-constant ERR-COORDINATION-REQUEST-NOT-FOUND (err u406))
(define-constant ERR-ALREADY-MEMBER (err u407))
(define-constant ERR-NOT-TEAM-MEMBER (err u408))

;; Data Variables
(define-data-var next-care-team-id uint u1)
(define-data-var next-treatment-plan-id uint u1)
(define-data-var next-outcome-id uint u1)
(define-data-var next-quality-metric-id uint u1)
(define-data-var next-coordination-request-id uint u1)

;; Data Maps
(define-map care-teams
  { care-team-id: uint }
  {
    patient-id: uint,
    primary-provider-id: uint,
    team-name: (string-ascii 100),
    created-by: principal,
    created-date: uint,
    is-active: bool,
    last-updated: uint
  }
)

(define-map care-team-members
  { care-team-id: uint, provider-id: uint }
  {
    role: (string-ascii 50),
    specialization: (string-ascii 100),
    added-date: uint,
    added-by: principal,
    is-active: bool
  }
)

(define-map patient-care-teams
  { patient-id: uint }
  { care-team-id: uint }
)

(define-map treatment-plans
  { treatment-plan-id: uint }
  {
    patient-id: uint,
    care-team-id: uint,
    plan-name: (string-ascii 100),
    description: (string-ascii 1000),
    primary-diagnosis: (string-ascii 200),
    treatment-goals: (string-ascii 500),
    estimated-duration: uint,
    priority-level: uint,
    status: (string-ascii 20),
    created-by: principal,
    created-date: uint,
    start-date: uint,
    target-completion: uint,
    last-updated: uint
  }
)

(define-map treatment-plan-steps
  { treatment-plan-id: uint, step-index: uint }
  {
    step-description: (string-ascii 500),
    assigned-provider-id: uint,
    estimated-duration: uint,
    dependencies: (string-ascii 200),
    status: (string-ascii 20),
    completion-date: (optional uint),
    notes: (string-ascii 500)
  }
)

(define-map treatment-plan-step-count
  { treatment-plan-id: uint }
  { count: uint }
)

(define-map patient-treatment-plans
  { patient-id: uint, plan-index: uint }
  { treatment-plan-id: uint }
)

(define-map patient-treatment-plan-count
  { patient-id: uint }
  { count: uint }
)

(define-map treatment-outcomes
  { outcome-id: uint }
  {
    treatment-plan-id: uint,
    patient-id: uint,
    outcome-type: (string-ascii 50),
    measurement: (string-ascii 100),
    value: uint,
    unit: (string-ascii 20),
    recorded-date: uint,
    recorded-by: principal,
    provider-id: uint,
    notes: (string-ascii 500)
  }
)

(define-map treatment-plan-outcomes
  { treatment-plan-id: uint, outcome-index: uint }
  { outcome-id: uint }
)

(define-map treatment-plan-outcome-count
  { treatment-plan-id: uint }
  { count: uint }
)

(define-map quality-metrics
  { quality-metric-id: uint }
  {
    patient-id: uint,
    provider-id: uint,
    metric-type: (string-ascii 50),
    metric-name: (string-ascii 100),
    target-value: uint,
    actual-value: uint,
    measurement-date: uint,
    reporting-period: (string-ascii 20),
    compliance-status: (string-ascii 20),
    improvement-needed: bool,
    notes: (string-ascii 500)
  }
)

(define-map patient-quality-metrics
  { patient-id: uint, metric-index: uint }
  { quality-metric-id: uint }
)

(define-map patient-quality-metric-count
  { patient-id: uint }
  { count: uint }
)

(define-map coordination-requests
  { coordination-request-id: uint }
  {
    patient-id: uint,
    requesting-provider-id: uint,
    target-provider-id: uint,
    request-type: (string-ascii 50),
    urgency-level: uint,
    description: (string-ascii 500),
    clinical-context: (string-ascii 1000),
    requested-action: (string-ascii 200),
    status: (string-ascii 20),
    response: (string-ascii 500),
    created-date: uint,
    response-date: (optional uint),
    created-by: principal
  }
)

(define-map provider-coordination-requests
  { provider-id: uint, request-index: uint }
  { coordination-request-id: uint }
)

(define-map provider-coordination-count
  { provider-id: uint }
  { count: uint }
)

;; Read-only functions

(define-read-only (get-care-team (care-team-id uint))
  (map-get? care-teams { care-team-id: care-team-id })
)

(define-read-only (get-patient-care-team (patient-id uint))
  (match (map-get? patient-care-teams { patient-id: patient-id })
    team-ref (get-care-team (get care-team-id team-ref))
    none
  )
)

(define-read-only (get-care-team-member (care-team-id uint) (provider-id uint))
  (map-get? care-team-members { care-team-id: care-team-id, provider-id: provider-id })
)

(define-read-only (get-treatment-plan (treatment-plan-id uint))
  (map-get? treatment-plans { treatment-plan-id: treatment-plan-id })
)

(define-read-only (get-patient-treatment-plan (patient-id uint) (plan-index uint))
  (match (map-get? patient-treatment-plans { patient-id: patient-id, plan-index: plan-index })
    plan-ref (get-treatment-plan (get treatment-plan-id plan-ref))
    none
  )
)

(define-read-only (get-treatment-plan-step (treatment-plan-id uint) (step-index uint))
  (map-get? treatment-plan-steps { treatment-plan-id: treatment-plan-id, step-index: step-index })
)

(define-read-only (get-treatment-plan-step-count (treatment-plan-id uint))
  (default-to u0 (get count (map-get? treatment-plan-step-count { treatment-plan-id: treatment-plan-id })))
)

(define-read-only (get-treatment-outcome (outcome-id uint))
  (map-get? treatment-outcomes { outcome-id: outcome-id })
)

(define-read-only (get-treatment-plan-outcome (treatment-plan-id uint) (outcome-index uint))
  (match (map-get? treatment-plan-outcomes { treatment-plan-id: treatment-plan-id, outcome-index: outcome-index })
    outcome-ref (get-treatment-outcome (get outcome-id outcome-ref))
    none
  )
)

(define-read-only (get-quality-metric (quality-metric-id uint))
  (map-get? quality-metrics { quality-metric-id: quality-metric-id })
)

(define-read-only (get-patient-quality-metric (patient-id uint) (metric-index uint))
  (match (map-get? patient-quality-metrics { patient-id: patient-id, metric-index: metric-index })
    metric-ref (get-quality-metric (get quality-metric-id metric-ref))
    none
  )
)

(define-read-only (get-coordination-request (coordination-request-id uint))
  (map-get? coordination-requests { coordination-request-id: coordination-request-id })
)

(define-read-only (get-provider-coordination-request (provider-id uint) (request-index uint))
  (match (map-get? provider-coordination-requests { provider-id: provider-id, request-index: request-index })
    request-ref (get-coordination-request (get coordination-request-id request-ref))
    none
  )
)

;; Public functions

(define-public (create-care-team
  (patient-id uint)
  (primary-provider-id uint)
  (team-name (string-ascii 100))
)
  (let
    (
      (care-team-id (var-get next-care-team-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Validate input
    (asserts! (> (len team-name) u0) ERR-INVALID-INPUT)

    ;; Create care team
    (map-set care-teams
      { care-team-id: care-team-id }
      {
        patient-id: patient-id,
        primary-provider-id: primary-provider-id,
        team-name: team-name,
        created-by: tx-sender,
        created-date: current-time,
        is-active: true,
        last-updated: current-time
      }
    )

    ;; Link to patient
    (map-set patient-care-teams
      { patient-id: patient-id }
      { care-team-id: care-team-id }
    )

    ;; Add primary provider as team member
    (map-set care-team-members
      { care-team-id: care-team-id, provider-id: primary-provider-id }
      {
        role: "Primary Care Provider",
        specialization: "Primary Care",
        added-date: current-time,
        added-by: tx-sender,
        is-active: true
      }
    )

    ;; Increment next care team ID
    (var-set next-care-team-id (+ care-team-id u1))

    (ok care-team-id)
  )
)

(define-public (add-team-member
  (care-team-id uint)
  (provider-id uint)
  (role (string-ascii 50))
  (specialization (string-ascii 100))
)
  (let
    (
      (care-team-data (unwrap! (get-care-team care-team-id) ERR-CARE-TEAM-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Check authorization
    (asserts! (or
      (is-eq tx-sender (get created-by care-team-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)

    ;; Check if provider is already a member
    (asserts! (is-none (get-care-team-member care-team-id provider-id)) ERR-ALREADY-MEMBER)

    ;; Validate input
    (asserts! (> (len role) u0) ERR-INVALID-INPUT)
    (asserts! (> (len specialization) u0) ERR-INVALID-INPUT)

    ;; Add team member
    (map-set care-team-members
      { care-team-id: care-team-id, provider-id: provider-id }
      {
        role: role,
        specialization: specialization,
        added-date: current-time,
        added-by: tx-sender,
        is-active: true
      }
    )

    ;; Update team last updated time
    (map-set care-teams
      { care-team-id: care-team-id }
      (merge care-team-data { last-updated: current-time })
    )

    (ok true)
  )
)

(define-public (create-treatment-plan
  (patient-id uint)
  (care-team-id uint)
  (plan-name (string-ascii 100))
  (description (string-ascii 1000))
  (primary-diagnosis (string-ascii 200))
  (treatment-goals (string-ascii 500))
  (estimated-duration uint)
  (priority-level uint)
  (start-date uint)
  (target-completion uint)
)
  (let
    (
      (treatment-plan-id (var-get next-treatment-plan-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (patient-plan-count (default-to u0 (get count (map-get? patient-treatment-plan-count { patient-id: patient-id }))))
    )
    ;; Validate input
    (asserts! (> (len plan-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> (len primary-diagnosis) u0) ERR-INVALID-INPUT)
    (asserts! (<= priority-level u5) ERR-INVALID-INPUT)
    (asserts! (< start-date target-completion) ERR-INVALID-INPUT)

    ;; Create treatment plan
    (map-set treatment-plans
      { treatment-plan-id: treatment-plan-id }
      {
        patient-id: patient-id,
        care-team-id: care-team-id,
        plan-name: plan-name,
        description: description,
        primary-diagnosis: primary-diagnosis,
        treatment-goals: treatment-goals,
        estimated-duration: estimated-duration,
        priority-level: priority-level,
        status: "active",
        created-by: tx-sender,
        created-date: current-time,
        start-date: start-date,
        target-completion: target-completion,
        last-updated: current-time
      }
    )

    ;; Link to patient
    (map-set patient-treatment-plans
      { patient-id: patient-id, plan-index: patient-plan-count }
      { treatment-plan-id: treatment-plan-id }
    )

    ;; Initialize counters
    (map-set patient-treatment-plan-count { patient-id: patient-id } { count: (+ patient-plan-count u1) })
    (map-set treatment-plan-step-count { treatment-plan-id: treatment-plan-id } { count: u0 })
    (map-set treatment-plan-outcome-count { treatment-plan-id: treatment-plan-id } { count: u0 })

    ;; Increment next treatment plan ID
    (var-set next-treatment-plan-id (+ treatment-plan-id u1))

    (ok treatment-plan-id)
  )
)

(define-public (add-treatment-step
  (treatment-plan-id uint)
  (step-description (string-ascii 500))
  (assigned-provider-id uint)
  (estimated-duration uint)
  (dependencies (string-ascii 200))
)
  (let
    (
      (treatment-plan-data (unwrap! (get-treatment-plan treatment-plan-id) ERR-TREATMENT-PLAN-NOT-FOUND))
      (step-count (get-treatment-plan-step-count treatment-plan-id))
    )
    ;; Check authorization
    (asserts! (or
      (is-eq tx-sender (get created-by treatment-plan-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)

    ;; Validate input
    (asserts! (> (len step-description) u0) ERR-INVALID-INPUT)
    (asserts! (> estimated-duration u0) ERR-INVALID-INPUT)

    ;; Add treatment step
    (map-set treatment-plan-steps
      { treatment-plan-id: treatment-plan-id, step-index: step-count }
      {
        step-description: step-description,
        assigned-provider-id: assigned-provider-id,
        estimated-duration: estimated-duration,
        dependencies: dependencies,
        status: "pending",
        completion-date: none,
        notes: ""
      }
    )

    ;; Update step count
    (map-set treatment-plan-step-count
      { treatment-plan-id: treatment-plan-id }
      { count: (+ step-count u1) }
    )

    (ok step-count)
  )
)

(define-public (record-treatment-outcome
  (treatment-plan-id uint)
  (outcome-type (string-ascii 50))
  (measurement (string-ascii 100))
  (value uint)
  (unit (string-ascii 20))
  (provider-id uint)
  (notes (string-ascii 500))
)
  (let
    (
      (outcome-id (var-get next-outcome-id))
      (treatment-plan-data (unwrap! (get-treatment-plan treatment-plan-id) ERR-TREATMENT-PLAN-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (outcome-count (default-to u0 (get count (map-get? treatment-plan-outcome-count { treatment-plan-id: treatment-plan-id }))))
    )
    ;; Validate input
    (asserts! (> (len outcome-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len measurement) u0) ERR-INVALID-INPUT)
    (asserts! (> (len unit) u0) ERR-INVALID-INPUT)

    ;; Record outcome
    (map-set treatment-outcomes
      { outcome-id: outcome-id }
      {
        treatment-plan-id: treatment-plan-id,
        patient-id: (get patient-id treatment-plan-data),
        outcome-type: outcome-type,
        measurement: measurement,
        value: value,
        unit: unit,
        recorded-date: current-time,
        recorded-by: tx-sender,
        provider-id: provider-id,
        notes: notes
      }
    )

    ;; Link to treatment plan
    (map-set treatment-plan-outcomes
      { treatment-plan-id: treatment-plan-id, outcome-index: outcome-count }
      { outcome-id: outcome-id }
    )

    ;; Update outcome count
    (map-set treatment-plan-outcome-count
      { treatment-plan-id: treatment-plan-id }
      { count: (+ outcome-count u1) }
    )

    ;; Increment next outcome ID
    (var-set next-outcome-id (+ outcome-id u1))

    (ok outcome-id)
  )
)

(define-public (record-quality-metric
  (patient-id uint)
  (provider-id uint)
  (metric-type (string-ascii 50))
  (metric-name (string-ascii 100))
  (target-value uint)
  (actual-value uint)
  (reporting-period (string-ascii 20))
  (notes (string-ascii 500))
)
  (let
    (
      (quality-metric-id (var-get next-quality-metric-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (metric-count (default-to u0 (get count (map-get? patient-quality-metric-count { patient-id: patient-id }))))
      (compliance-status (if (>= actual-value target-value) "compliant" "non-compliant"))
      (improvement-needed (< actual-value target-value))
    )
    ;; Validate input
    (asserts! (> (len metric-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len metric-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len reporting-period) u0) ERR-INVALID-INPUT)

    ;; Record quality metric
    (map-set quality-metrics
      { quality-metric-id: quality-metric-id }
      {
        patient-id: patient-id,
        provider-id: provider-id,
        metric-type: metric-type,
        metric-name: metric-name,
        target-value: target-value,
        actual-value: actual-value,
        measurement-date: current-time,
        reporting-period: reporting-period,
        compliance-status: compliance-status,
        improvement-needed: improvement-needed,
        notes: notes
      }
    )

    ;; Link to patient
    (map-set patient-quality-metrics
      { patient-id: patient-id, metric-index: metric-count }
      { quality-metric-id: quality-metric-id }
    )

    ;; Update metric count
    (map-set patient-quality-metric-count
      { patient-id: patient-id }
      { count: (+ metric-count u1) }
    )

    ;; Increment next quality metric ID
    (var-set next-quality-metric-id (+ quality-metric-id u1))

    (ok quality-metric-id)
  )
)

(define-public (create-coordination-request
  (patient-id uint)
  (target-provider-id uint)
  (request-type (string-ascii 50))
  (urgency-level uint)
  (description (string-ascii 500))
  (clinical-context (string-ascii 1000))
  (requested-action (string-ascii 200))
)
  (let
    (
      (coordination-request-id (var-get next-coordination-request-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (provider-request-count (default-to u0 (get count (map-get? provider-coordination-count { provider-id: target-provider-id }))))
    )
    ;; Validate input
    (asserts! (> (len request-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (> (len requested-action) u0) ERR-INVALID-INPUT)
    (asserts! (<= urgency-level u5) ERR-INVALID-INPUT)

    ;; Create coordination request
    (map-set coordination-requests
      { coordination-request-id: coordination-request-id }
      {
        patient-id: patient-id,
        requesting-provider-id: u0,
        target-provider-id: target-provider-id,
        request-type: request-type,
        urgency-level: urgency-level,
        description: description,
        clinical-context: clinical-context,
        requested-action: requested-action,
        status: "pending",
        response: "",
        created-date: current-time,
        response-date: none,
        created-by: tx-sender
      }
    )

    ;; Link to target provider
    (map-set provider-coordination-requests
      { provider-id: target-provider-id, request-index: provider-request-count }
      { coordination-request-id: coordination-request-id }
    )

    ;; Update provider request count
    (map-set provider-coordination-count
      { provider-id: target-provider-id }
      { count: (+ provider-request-count u1) }
    )

    ;; Increment next coordination request ID
    (var-set next-coordination-request-id (+ coordination-request-id u1))

    (ok coordination-request-id)
  )
)

(define-public (respond-to-coordination-request
  (coordination-request-id uint)
  (response (string-ascii 500))
  (new-status (string-ascii 20))
)
  (let
    (
      (request-data (unwrap! (get-coordination-request coordination-request-id) ERR-COORDINATION-REQUEST-NOT-FOUND))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Validate status
    (asserts! (or
      (is-eq new-status "accepted")
      (is-eq new-status "declined")
      (is-eq new-status "completed")
    ) ERR-INVALID-INPUT)

    ;; Update coordination request
    (map-set coordination-requests
      { coordination-request-id: coordination-request-id }
      (merge request-data {
        status: new-status,
        response: response,
        response-date: (some current-time)
      })
    )

    (ok true)
  )
)
