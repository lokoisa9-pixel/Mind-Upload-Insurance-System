;; Neural Mapping Oracle Contract
;; Monitor completeness and accuracy of neural pathway mapping during upload
;; Provides real-time validation of consciousness transfer procedures

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_INVALID_MAPPING (err u402))
(define-constant ERR_PROCEDURE_NOT_FOUND (err u403))
(define-constant ERR_ALREADY_VALIDATED (err u404))
(define-constant ERR_INSUFFICIENT_COVERAGE (err u405))
(define-constant ERR_INVALID_PARAMETERS (err u406))

;; Data structures
(define-map neural-procedures
  { procedure-id: uint }
  {
    patient-id: principal,
    facility-id: principal,
    neural-pathways-mapped: uint,
    total-pathways-expected: uint,
    mapping-accuracy: uint,
    synaptic-connections: uint,
    procedure-status: (string-ascii 20),
    timestamp: uint,
    coverage-amount: uint,
    is-validated: bool
  }
)

(define-map facility-certifications
  { facility-id: principal }
  {
    certification-level: uint,
    equipment-rating: uint,
    success-rate: uint,
    is-active: bool
  }
)

(define-map neural-metrics
  { procedure-id: uint }
  {
    cortex-mapping: uint,
    hippocampus-integrity: uint,
    neural-plasticity: uint,
    synapse-density: uint,
    connectivity-matrix: uint,
    baseline-established: bool
  }
)

(define-map insurance-policies
  { policy-id: uint }
  {
    patient-id: principal,
    coverage-type: (string-ascii 20),
    premium-paid: uint,
    coverage-limit: uint,
    deductible: uint,
    active-until: uint
  }
)

;; Data variables
(define-data-var next-procedure-id uint u1)
(define-data-var next-policy-id uint u1)
(define-data-var minimum-mapping-threshold uint u85)
(define-data-var oracle-fee uint u100)

;; Public functions

;; Register a new consciousness transfer procedure
(define-public (register-procedure 
    (patient-id principal)
    (facility-id principal)
    (expected-pathways uint)
    (coverage-amount uint)
  )
  (let
    (
      (procedure-id (var-get next-procedure-id))
      (current-time stacks-block-height)
    )
    (asserts! (> expected-pathways u0) ERR_INVALID_PARAMETERS)
    (asserts! (> coverage-amount u0) ERR_INVALID_PARAMETERS)
    (asserts! (is-facility-certified facility-id) ERR_UNAUTHORIZED)
    
    (map-set neural-procedures
      { procedure-id: procedure-id }
      {
        patient-id: patient-id,
        facility-id: facility-id,
        neural-pathways-mapped: u0,
        total-pathways-expected: expected-pathways,
        mapping-accuracy: u0,
        synaptic-connections: u0,
        procedure-status: "registered",
        timestamp: current-time,
        coverage-amount: coverage-amount,
        is-validated: false
      }
    )
    
    (var-set next-procedure-id (+ procedure-id u1))
    (ok procedure-id)
  )
)

;; Update neural mapping progress during procedure
(define-public (update-mapping-progress
    (procedure-id uint)
    (pathways-mapped uint)
    (accuracy-score uint)
    (synaptic-count uint)
  )
  (let
    (
      (procedure (unwrap! (map-get? neural-procedures { procedure-id: procedure-id }) ERR_PROCEDURE_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender (get facility-id procedure)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    (asserts! (<= pathways-mapped (get total-pathways-expected procedure)) ERR_INVALID_MAPPING)
    (asserts! (<= accuracy-score u100) ERR_INVALID_PARAMETERS)
    
    (map-set neural-procedures
      { procedure-id: procedure-id }
      (merge procedure {
        neural-pathways-mapped: pathways-mapped,
        mapping-accuracy: accuracy-score,
        synaptic-connections: synaptic-count,
        procedure-status: (if (is-eq pathways-mapped (get total-pathways-expected procedure)) 
                            "completed" 
                            "in-progress")
      })
    )
    
    (ok true)
  )
)

;; Validate neural mapping completeness and quality
(define-public (validate-neural-mapping (procedure-id uint))
  (let
    (
      (procedure (unwrap! (map-get? neural-procedures { procedure-id: procedure-id }) ERR_PROCEDURE_NOT_FOUND))
      (completion-rate (* (/ (get neural-pathways-mapped procedure) (get total-pathways-expected procedure)) u100))
    )
    (asserts! (not (get is-validated procedure)) ERR_ALREADY_VALIDATED)
    (asserts! (or (is-eq tx-sender (get facility-id procedure)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    
    (let
      (
        (validation-result (and 
          (>= completion-rate (var-get minimum-mapping-threshold))
          (>= (get mapping-accuracy procedure) (var-get minimum-mapping-threshold))
        ))
      )
      (map-set neural-procedures
        { procedure-id: procedure-id }
        (merge procedure {
          is-validated: true,
          procedure-status: (if validation-result "validated" "failed")
        })
      )
      
      (ok validation-result)
    )
  )
)

;; Record detailed neural metrics
(define-public (record-neural-metrics
    (procedure-id uint)
    (cortex uint)
    (hippocampus uint)
    (plasticity uint)
    (density uint)
    (connectivity uint)
  )
  (let
    (
      (procedure (unwrap! (map-get? neural-procedures { procedure-id: procedure-id }) ERR_PROCEDURE_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender (get facility-id procedure)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    
    (map-set neural-metrics
      { procedure-id: procedure-id }
      {
        cortex-mapping: cortex,
        hippocampus-integrity: hippocampus,
        neural-plasticity: plasticity,
        synapse-density: density,
        connectivity-matrix: connectivity,
        baseline-established: true
      }
    )
    
    (ok true)
  )
)

;; Register medical facility certification
(define-public (register-facility
    (facility-id principal)
    (cert-level uint)
    (equipment-rating uint)
    (success-rate uint)
  )
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= cert-level u5) ERR_INVALID_PARAMETERS)
    (asserts! (<= equipment-rating u10) ERR_INVALID_PARAMETERS)
    (asserts! (<= success-rate u100) ERR_INVALID_PARAMETERS)
    
    (map-set facility-certifications
      { facility-id: facility-id }
      {
        certification-level: cert-level,
        equipment-rating: equipment-rating,
        success-rate: success-rate,
        is-active: true
      }
    )
    
    (ok true)
  )
)

;; Create insurance policy for neural procedures
(define-public (create-insurance-policy
    (patient-id principal)
    (coverage-type (string-ascii 20))
    (coverage-limit uint)
    (premium uint)
    (duration-blocks uint)
  )
  (let
    (
      (policy-id (var-get next-policy-id))
      (current-block stacks-block-height)
    )
    (asserts! (> coverage-limit u0) ERR_INVALID_PARAMETERS)
    (asserts! (> premium u0) ERR_INVALID_PARAMETERS)
    
    (map-set insurance-policies
      { policy-id: policy-id }
      {
        patient-id: patient-id,
        coverage-type: coverage-type,
        premium-paid: premium,
        coverage-limit: coverage-limit,
        deductible: (/ coverage-limit u10),
        active-until: (+ current-block duration-blocks)
      }
    )
    
    (var-set next-policy-id (+ policy-id u1))
    (ok policy-id)
  )
)

;; Read-only functions

;; Get procedure details
(define-read-only (get-procedure (procedure-id uint))
  (map-get? neural-procedures { procedure-id: procedure-id })
)

;; Get neural metrics for a procedure
(define-read-only (get-neural-metrics (procedure-id uint))
  (map-get? neural-metrics { procedure-id: procedure-id })
)

;; Get facility certification status
(define-read-only (get-facility-certification (facility-id principal))
  (map-get? facility-certifications { facility-id: facility-id })
)

;; Check if facility is certified
(define-read-only (is-facility-certified (facility-id principal))
  (match (map-get? facility-certifications { facility-id: facility-id })
    facility (get is-active facility)
    false
  )
)

;; Get insurance policy details
(define-read-only (get-insurance-policy (policy-id uint))
  (map-get? insurance-policies { policy-id: policy-id })
)

;; Calculate procedure completion percentage
(define-read-only (get-completion-percentage (procedure-id uint))
  (match (map-get? neural-procedures { procedure-id: procedure-id })
    procedure
    (ok (* (/ (get neural-pathways-mapped procedure) (get total-pathways-expected procedure)) u100))
    ERR_PROCEDURE_NOT_FOUND
  )
)

;; Assess procedure risk level
(define-read-only (assess-procedure-risk (procedure-id uint))
  (match (map-get? neural-procedures { procedure-id: procedure-id })
    procedure
    (let
      (
        (facility-cert (unwrap! (map-get? facility-certifications { facility-id: (get facility-id procedure) }) ERR_PROCEDURE_NOT_FOUND))
        (completion-rate (unwrap! (get-completion-percentage procedure-id) ERR_PROCEDURE_NOT_FOUND))
      )
      (ok
        (if (and (>= completion-rate u90) (>= (get certification-level facility-cert) u4))
          "low"
          (if (and (>= completion-rate u70) (>= (get certification-level facility-cert) u3))
            "medium"
            "high"
          )
        )
      )
    )
    ERR_PROCEDURE_NOT_FOUND
  )
)

;; Administrative functions

;; Update minimum mapping threshold (only owner)
(define-public (update-mapping-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= new-threshold u100) ERR_INVALID_PARAMETERS)
    (var-set minimum-mapping-threshold new-threshold)
    (ok true)
  )
)

;; Emergency procedure halt
(define-public (emergency-halt-procedure (procedure-id uint))
  (let
    (
      (procedure (unwrap! (map-get? neural-procedures { procedure-id: procedure-id }) ERR_PROCEDURE_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set neural-procedures
      { procedure-id: procedure-id }
      (merge procedure { procedure-status: "halted" })
    )
    
    (ok true)
  )
)

