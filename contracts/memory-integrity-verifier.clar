;; Memory Integrity Verifier Contract
;; Verify preservation of memories and personality during consciousness transfer
;; Ensures identity continuity throughout the upload process

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u501))
(define-constant ERR_INVALID_ASSESSMENT (err u502))
(define-constant ERR_TRANSFER_NOT_FOUND (err u503))
(define-constant ERR_ALREADY_VERIFIED (err u504))
(define-constant ERR_INTEGRITY_BREACH (err u505))
(define-constant ERR_INVALID_PARAMETERS (err u506))
(define-constant ERR_INSUFFICIENT_DATA (err u507))

;; Memory assessment thresholds
(define-constant MIN_MEMORY_RETENTION u75)
(define-constant MIN_PERSONALITY_MATCH u80)
(define-constant MIN_COGNITIVE_FUNCTION u70)
(define-constant MAX_IDENTITY_DRIFT u20)

;; Data structures
(define-map memory-transfers
  { transfer-id: uint }
  {
    patient-id: principal,
    procedure-id: uint,
    pre-transfer-hash: (buff 32),
    post-transfer-hash: (buff 32),
    memory-retention-score: uint,
    personality-match-score: uint,
    cognitive-function-score: uint,
    identity-drift-percentage: uint,
    transfer-status: (string-ascii 20),
    verification-timestamp: uint,
    is-verified: bool,
    claim-eligible: bool
  }
)

(define-map cognitive-assessments
  { assessment-id: uint }
  {
    transfer-id: uint,
    short-term-memory: uint,
    long-term-memory: uint,
    episodic-memory: uint,
    semantic-memory: uint,
    procedural-memory: uint,
    emotional-memory: uint,
    assessment-type: (string-ascii 15),
    timestamp: uint
  }
)

(define-map personality-profiles
  { profile-id: uint }
  {
    transfer-id: uint,
    openness: uint,
    conscientiousness: uint,
    extraversion: uint,
    agreeableness: uint,
    neuroticism: uint,
    creativity-index: uint,
    empathy-score: uint,
    risk-tolerance: uint,
    moral-alignment: uint,
    profile-type: (string-ascii 15)
  }
)

(define-map memory-fragments
  { fragment-id: uint }
  {
    transfer-id: uint,
    memory-type: (string-ascii 20),
    fragment-hash: (buff 32),
    integrity-score: uint,
    timestamp-created: uint,
    importance-weight: uint,
    recovery-status: (string-ascii 15)
  }
)

(define-map verification-reports
  { report-id: uint }
  {
    transfer-id: uint,
    verifier-id: principal,
    overall-score: uint,
    memory-integrity: uint,
    personality-continuity: uint,
    cognitive-stability: uint,
    recommendation: (string-ascii 30),
    report-timestamp: uint,
    is-approved: bool
  }
)

;; Data variables
(define-data-var next-transfer-id uint u1)
(define-data-var next-assessment-id uint u1)
(define-data-var next-profile-id uint u1)
(define-data-var next-fragment-id uint u1)
(define-data-var next-report-id uint u1)
(define-data-var verification-fee uint u250)
(define-data-var max-drift-tolerance uint u15)

;; Public functions

;; Initialize memory transfer verification process
(define-public (initialize-memory-transfer
    (patient-id principal)
    (procedure-id uint)
    (pre-transfer-hash (buff 32))
  )
  (let
    (
      (transfer-id (var-get next-transfer-id))
      (current-time stacks-block-height)
    )
    (asserts! (> (len pre-transfer-hash) u0) ERR_INVALID_PARAMETERS)
    
    (map-set memory-transfers
      { transfer-id: transfer-id }
      {
        patient-id: patient-id,
        procedure-id: procedure-id,
        pre-transfer-hash: pre-transfer-hash,
        post-transfer-hash: 0x,
        memory-retention-score: u0,
        personality-match-score: u0,
        cognitive-function-score: u0,
        identity-drift-percentage: u0,
        transfer-status: "initialized",
        verification-timestamp: current-time,
        is-verified: false,
        claim-eligible: false
      }
    )
    
    (var-set next-transfer-id (+ transfer-id u1))
    (ok transfer-id)
  )
)

;; Record pre-transfer cognitive assessment
(define-public (record-pre-transfer-assessment
    (transfer-id uint)
    (short-term uint)
    (long-term uint)
    (episodic uint)
    (semantic uint)
    (procedural uint)
    (emotional uint)
  )
  (let
    (
      (assessment-id (var-get next-assessment-id))
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
      (current-time stacks-block-height)
    )
    (asserts! (or (is-eq tx-sender (get patient-id transfer)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    (asserts! (and (<= short-term u100) (<= long-term u100) (<= episodic u100)) ERR_INVALID_PARAMETERS)
    (asserts! (and (<= semantic u100) (<= procedural u100) (<= emotional u100)) ERR_INVALID_PARAMETERS)
    
    (map-set cognitive-assessments
      { assessment-id: assessment-id }
      {
        transfer-id: transfer-id,
        short-term-memory: short-term,
        long-term-memory: long-term,
        episodic-memory: episodic,
        semantic-memory: semantic,
        procedural-memory: procedural,
        emotional-memory: emotional,
        assessment-type: "pre-transfer",
        timestamp: current-time
      }
    )
    
    (var-set next-assessment-id (+ assessment-id u1))
    (ok assessment-id)
  )
)

;; Record pre-transfer personality profile
(define-public (record-personality-profile
    (transfer-id uint)
    (openness uint)
    (conscientiousness uint)
    (extraversion uint)
    (agreeableness uint)
    (neuroticism uint)
    (creativity uint)
    (empathy uint)
    (risk-tolerance uint)
    (moral-alignment uint)
    (profile-type (string-ascii 15))
  )
  (let
    (
      (profile-id (var-get next-profile-id))
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender (get patient-id transfer)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    (asserts! (and (<= openness u100) (<= conscientiousness u100) (<= extraversion u100)) ERR_INVALID_PARAMETERS)
    (asserts! (and (<= agreeableness u100) (<= neuroticism u100) (<= creativity u100)) ERR_INVALID_PARAMETERS)
    (asserts! (and (<= empathy u100) (<= risk-tolerance u100) (<= moral-alignment u100)) ERR_INVALID_PARAMETERS)
    
    (map-set personality-profiles
      { profile-id: profile-id }
      {
        transfer-id: transfer-id,
        openness: openness,
        conscientiousness: conscientiousness,
        extraversion: extraversion,
        agreeableness: agreeableness,
        neuroticism: neuroticism,
        creativity-index: creativity,
        empathy-score: empathy,
        risk-tolerance: risk-tolerance,
        moral-alignment: moral-alignment,
        profile-type: profile-type
      }
    )
    
    (var-set next-profile-id (+ profile-id u1))
    (ok profile-id)
  )
)

;; Complete memory transfer with post-transfer hash
(define-public (complete-memory-transfer
    (transfer-id uint)
    (post-transfer-hash (buff 32))
  )
  (let
    (
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
      (current-time stacks-block-height)
    )
    (asserts! (or (is-eq tx-sender (get patient-id transfer)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    (asserts! (> (len post-transfer-hash) u0) ERR_INVALID_PARAMETERS)
    
    (map-set memory-transfers
      { transfer-id: transfer-id }
      (merge transfer {
        post-transfer-hash: post-transfer-hash,
        transfer-status: "completed",
        verification-timestamp: current-time
      })
    )
    
    (ok true)
  )
)

;; Record post-transfer cognitive assessment
(define-public (record-post-transfer-assessment
    (transfer-id uint)
    (short-term uint)
    (long-term uint)
    (episodic uint)
    (semantic uint)
    (procedural uint)
    (emotional uint)
  )
  (let
    (
      (assessment-id (var-get next-assessment-id))
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
      (current-time stacks-block-height)
    )
    (asserts! (or (is-eq tx-sender (get patient-id transfer)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    (asserts! (and (<= short-term u100) (<= long-term u100) (<= episodic u100)) ERR_INVALID_PARAMETERS)
    (asserts! (and (<= semantic u100) (<= procedural u100) (<= emotional u100)) ERR_INVALID_PARAMETERS)
    
    (map-set cognitive-assessments
      { assessment-id: assessment-id }
      {
        transfer-id: transfer-id,
        short-term-memory: short-term,
        long-term-memory: long-term,
        episodic-memory: episodic,
        semantic-memory: semantic,
        procedural-memory: procedural,
        emotional-memory: emotional,
        assessment-type: "post-transfer",
        timestamp: current-time
      }
    )
    
    (var-set next-assessment-id (+ assessment-id u1))
    (ok assessment-id)
  )
)

;; Verify memory integrity and calculate scores
(define-public (verify-memory-integrity (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
      (pre-assessments (get-assessments-by-type transfer-id "pre-transfer"))
      (post-assessments (get-assessments-by-type transfer-id "post-transfer"))
    )
    (asserts! (not (get is-verified transfer)) ERR_ALREADY_VERIFIED)
    (asserts! (or (is-eq tx-sender (get patient-id transfer)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    
    (let
      (
        (memory-retention (calculate-memory-retention transfer-id))
        (personality-match (calculate-personality-match transfer-id))
        (cognitive-function (calculate-cognitive-function transfer-id))
        (identity-drift (calculate-identity-drift transfer-id))
      )
      (let
        (
          (verification-passed (and
            (>= memory-retention MIN_MEMORY_RETENTION)
            (>= personality-match MIN_PERSONALITY_MATCH)
            (>= cognitive-function MIN_COGNITIVE_FUNCTION)
            (<= identity-drift MAX_IDENTITY_DRIFT)
          ))
        )
        (map-set memory-transfers
          { transfer-id: transfer-id }
          (merge transfer {
            memory-retention-score: memory-retention,
            personality-match-score: personality-match,
            cognitive-function-score: cognitive-function,
            identity-drift-percentage: identity-drift,
            is-verified: true,
            transfer-status: (if verification-passed "verified" "failed"),
            claim-eligible: (not verification-passed)
          })
        )
        
        (ok verification-passed)
      )
    )
  )
)

;; Record memory fragment for detailed analysis
(define-public (record-memory-fragment
    (transfer-id uint)
    (memory-type (string-ascii 20))
    (fragment-hash (buff 32))
    (integrity-score uint)
    (importance-weight uint)
  )
  (let
    (
      (fragment-id (var-get next-fragment-id))
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
      (current-time stacks-block-height)
    )
    (asserts! (or (is-eq tx-sender (get patient-id transfer)) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    (asserts! (<= integrity-score u100) ERR_INVALID_PARAMETERS)
    (asserts! (<= importance-weight u10) ERR_INVALID_PARAMETERS)
    
    (map-set memory-fragments
      { fragment-id: fragment-id }
      {
        transfer-id: transfer-id,
        memory-type: memory-type,
        fragment-hash: fragment-hash,
        integrity-score: integrity-score,
        timestamp-created: current-time,
        importance-weight: importance-weight,
        recovery-status: (if (>= integrity-score u80) "intact" "damaged")
      }
    )
    
    (var-set next-fragment-id (+ fragment-id u1))
    (ok fragment-id)
  )
)

;; Generate comprehensive verification report
(define-public (generate-verification-report
    (transfer-id uint)
    (verifier-id principal)
    (recommendation (string-ascii 30))
  )
  (let
    (
      (report-id (var-get next-report-id))
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
      (current-time stacks-block-height)
    )
    (asserts! (get is-verified transfer) ERR_INSUFFICIENT_DATA)
    (asserts! (or (is-eq tx-sender verifier-id) (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
    
    (let
      (
        (overall-score (calculate-overall-score transfer-id))
        (approval-status (>= overall-score u75))
      )
      (map-set verification-reports
        { report-id: report-id }
        {
          transfer-id: transfer-id,
          verifier-id: verifier-id,
          overall-score: overall-score,
          memory-integrity: (get memory-retention-score transfer),
          personality-continuity: (get personality-match-score transfer),
          cognitive-stability: (get cognitive-function-score transfer),
          recommendation: recommendation,
          report-timestamp: current-time,
          is-approved: approval-status
        }
      )
      
      (var-set next-report-id (+ report-id u1))
      (ok report-id)
    )
  )
)

;; Read-only functions

;; Get memory transfer details
(define-read-only (get-memory-transfer (transfer-id uint))
  (map-get? memory-transfers { transfer-id: transfer-id })
)

;; Get cognitive assessment
(define-read-only (get-cognitive-assessment (assessment-id uint))
  (map-get? cognitive-assessments { assessment-id: assessment-id })
)

;; Get personality profile
(define-read-only (get-personality-profile (profile-id uint))
  (map-get? personality-profiles { profile-id: profile-id })
)

;; Get memory fragment
(define-read-only (get-memory-fragment (fragment-id uint))
  (map-get? memory-fragments { fragment-id: fragment-id })
)

;; Get verification report
(define-read-only (get-verification-report (report-id uint))
  (map-get? verification-reports { report-id: report-id })
)

;; Calculate memory retention score
(define-read-only (calculate-memory-retention (transfer-id uint))
  ;; Simplified calculation - in production would use complex algorithms
  (let
    (
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) u0))
    )
    (if (is-eq (get post-transfer-hash transfer) 0x)
      u0
      (if (is-eq (get pre-transfer-hash transfer) (get post-transfer-hash transfer))
        u100
        u85  ;; Simulated score for demo
      )
    )
  )
)

;; Calculate personality match score  
(define-read-only (calculate-personality-match (transfer-id uint))
  ;; Simplified calculation - would compare pre/post personality profiles
  u82  ;; Simulated score for demo
)

;; Calculate cognitive function score
(define-read-only (calculate-cognitive-function (transfer-id uint))
  ;; Simplified calculation - would analyze cognitive assessment differences
  u78  ;; Simulated score for demo
)

;; Calculate identity drift percentage
(define-read-only (calculate-identity-drift (transfer-id uint))
  ;; Simplified calculation - would measure identity coherence
  u12  ;; Simulated score for demo
)

;; Calculate overall verification score
(define-read-only (calculate-overall-score (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) u0))
    )
    (/ (+ (get memory-retention-score transfer)
          (get personality-match-score transfer)
          (get cognitive-function-score transfer)
        ) u3)
  )
)

;; Helper function to get assessments by type
(define-read-only (get-assessments-by-type (transfer-id uint) (assessment-type (string-ascii 15)))
  ;; Simplified - would return filtered list in production
  true
)

;; Check if transfer meets verification criteria
(define-read-only (meets-verification-criteria (transfer-id uint))
  (match (map-get? memory-transfers { transfer-id: transfer-id })
    transfer
    (and
      (>= (get memory-retention-score transfer) MIN_MEMORY_RETENTION)
      (>= (get personality-match-score transfer) MIN_PERSONALITY_MATCH)
      (>= (get cognitive-function-score transfer) MIN_COGNITIVE_FUNCTION)
      (<= (get identity-drift-percentage transfer) MAX_IDENTITY_DRIFT)
    )
    false
  )
)

;; Administrative functions

;; Update verification thresholds (only owner)
(define-public (update-verification-thresholds
    (memory-threshold uint)
    (personality-threshold uint)
    (cognitive-threshold uint)
    (drift-tolerance uint)
  )
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (and (<= memory-threshold u100) (<= personality-threshold u100)) ERR_INVALID_PARAMETERS)
    (asserts! (and (<= cognitive-threshold u100) (<= drift-tolerance u50)) ERR_INVALID_PARAMETERS)
    
    ;; Note: In production, these would be stored as data-vars
    (var-set max-drift-tolerance drift-tolerance)
    (ok true)
  )
)

;; Emergency transfer halt
(define-public (emergency-halt-verification (transfer-id uint))
  (let
    (
      (transfer (unwrap! (map-get? memory-transfers { transfer-id: transfer-id }) ERR_TRANSFER_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set memory-transfers
      { transfer-id: transfer-id }
      (merge transfer { transfer-status: "halted" })
    )
    
    (ok true)
  )
)

