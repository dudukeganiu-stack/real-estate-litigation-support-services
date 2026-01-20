(define-constant err-invalid-amount (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-case-not-found (err u102))

(define-data-var case-counter uint u0)

(define-map litigation-cases
  { case-id: uint }
  {
    expert: principal,
    case-name: (string-ascii 50),
    property-address: (string-ascii 60),
    case-status: (string-ascii 20),
    valuation-amount: uint
  }
)

(define-map case-analysis
  { case-id: uint, analysis-id: uint }
  {
    analysis-type: (string-ascii 30),
    analysis-date: uint,
    findings: (string-ascii 100),
    conclusion: (string-ascii 80)
  }
)

(define-map valuation-opinions
  { case-id: uint, valuation-id: uint }
  {
    valuation-date: uint,
    market-value: uint,
    fair-value: uint,
    supporting-evidence: (string-ascii 80)
  }
)

(define-map deposition-preparation
  { case-id: uint, deposition-id: uint }
  {
    deposition-date: uint,
    preparation-status: (string-ascii 20),
    key-points: (string-ascii 100),
    expected-duration: uint
  }
)

(define-map testimony-coordination
  { case-id: uint, testimony-id: uint }
  {
    testimony-date: uint,
    testimony-type: (string-ascii 30),
    court-name: (string-ascii 50),
    hearing-outcome: (string-ascii 20)
  }
)

(define-public (register-case
  (case-name (string-ascii 50))
  (property-address (string-ascii 60)))
  (let ((case-id (var-get case-counter)))
    (map-set litigation-cases
      { case-id: case-id }
      {
        expert: tx-sender,
        case-name: case-name,
        property-address: property-address,
        case-status: "initiated",
        valuation-amount: u0
      }
    )
    (var-set case-counter (+ case-id u1))
    (ok case-id)
  )
)

(define-public (perform-analysis
  (case-id uint)
  (analysis-id uint)
  (analysis-type (string-ascii 30))
  (findings (string-ascii 100))
  (conclusion (string-ascii 80)))
  (let ((case-data (map-get? litigation-cases { case-id: case-id })))
    (asserts! (is-some case-data) err-case-not-found)
    (asserts! (is-eq tx-sender (get expert (unwrap-panic case-data))) err-unauthorized)
    (map-set case-analysis
      { case-id: case-id, analysis-id: analysis-id }
      {
        analysis-type: analysis-type,
        analysis-date: burn-block-height,
        findings: findings,
        conclusion: conclusion
      }
    )
    (ok true)
  )
)

(define-public (provide-valuation
  (case-id uint)
  (valuation-id uint)
  (market-val uint)
  (fair-val uint)
  (evidence (string-ascii 80)))
  (let ((case-data (map-get? litigation-cases { case-id: case-id })))
    (asserts! (is-some case-data) err-case-not-found)
    (asserts! (is-eq tx-sender (get expert (unwrap-panic case-data))) err-unauthorized)
    (map-set valuation-opinions
      { case-id: case-id, valuation-id: valuation-id }
      {
        valuation-date: burn-block-height,
        market-value: market-val,
        fair-value: fair-val,
        supporting-evidence: evidence
      }
    )
    (map-set litigation-cases
      { case-id: case-id }
      (merge (unwrap-panic case-data) { valuation-amount: market-val })
    )
    (ok true)
  )
)

(define-public (prepare-deposition
  (case-id uint)
  (deposition-id uint)
  (deposition-date uint)
  (key-points (string-ascii 100))
  (duration uint))
  (let ((case-data (map-get? litigation-cases { case-id: case-id })))
    (asserts! (is-some case-data) err-case-not-found)
    (asserts! (is-eq tx-sender (get expert (unwrap-panic case-data))) err-unauthorized)
    (map-set deposition-preparation
      { case-id: case-id, deposition-id: deposition-id }
      {
        deposition-date: deposition-date,
        preparation-status: "ready",
        key-points: key-points,
        expected-duration: duration
      }
    )
    (ok true)
  )
)

(define-public (coordinate-testimony
  (case-id uint)
  (testimony-id uint)
  (testimony-date uint)
  (testimony-type (string-ascii 30))
  (court-name (string-ascii 50)))
  (let ((case-data (map-get? litigation-cases { case-id: case-id })))
    (asserts! (is-some case-data) err-case-not-found)
    (asserts! (is-eq tx-sender (get expert (unwrap-panic case-data))) err-unauthorized)
    (map-set testimony-coordination
      { case-id: case-id, testimony-id: testimony-id }
      {
        testimony-date: testimony-date,
        testimony-type: testimony-type,
        court-name: court-name,
        hearing-outcome: "scheduled"
      }
    )
    (ok true)
  )
)

(define-read-only (get-case (case-id uint))
  (map-get? litigation-cases { case-id: case-id })
)

(define-read-only (get-analysis (case-id uint) (analysis-id uint))
  (map-get? case-analysis { case-id: case-id, analysis-id: analysis-id })
)

(define-read-only (get-valuation (case-id uint) (valuation-id uint))
  (map-get? valuation-opinions { case-id: case-id, valuation-id: valuation-id })
)
