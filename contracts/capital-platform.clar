(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-NOT-FOUND (err u404))

(define-map debt-sources
  { source-id: uint }
  {
    lender-name: (string-ascii 100),
    loan-amount: uint,
    interest-rate: uint,
    term-months: uint,
    source-date: uint,
    status: (string-ascii 20)
  }
)

(define-map equity-placements
  { placement-id: uint }
  {
    investor-id: principal,
    equity-amount: uint,
    ownership-percent: uint,
    investment-date: uint,
    expected-return: uint
  }
)

(define-map capital-structure
  { deal-id: uint }
  {
    total-debt: uint,
    total-equity: uint,
    debt-to-equity-ratio: uint,
    ltv-ratio: uint,
    optimization-score: uint,
    structured-date: uint
  }
)

(define-map transactions
  { transaction-id: uint }
  {
    transaction-type: (string-ascii 50),
    amount: uint,
    counterparty: principal,
    execution-date: uint,
    status: (string-ascii 20)
  }
)

(define-data-var next-source-id uint u1)
(define-data-var next-placement-id uint u1)
(define-data-var next-deal-id uint u1)
(define-data-var next-transaction-id uint u1)

(define-public (register-debt-source (lender (string-ascii 100)) (amount uint) (rate uint) (term uint))
  (let ((source-id (var-get next-source-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
      (map-set debt-sources
        { source-id: source-id }
        {
          lender-name: lender,
          loan-amount: amount,
          interest-rate: rate,
          term-months: term,
          source-date: u0,
          status: "available"
        }
      )
      (var-set next-source-id (+ source-id u1))
      (ok source-id)
    )
  )
)

(define-public (place-equity (investor principal) (amount uint) (ownership uint) (return-expected uint))
  (let ((placement-id (var-get next-placement-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
      (map-set equity-placements
        { placement-id: placement-id }
        {
          investor-id: investor,
          equity-amount: amount,
          ownership-percent: ownership,
          investment-date: u0,
          expected-return: return-expected
        }
      )
      (var-set next-placement-id (+ placement-id u1))
      (ok placement-id)
    )
  )
)

(define-public (optimize-capital-structure (total-debt uint) (total-equity uint) (debt-ratio uint) (ltv uint) (score uint))
  (let ((deal-id (var-get next-deal-id)))
    (begin
      (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
      (map-set capital-structure
        { deal-id: deal-id }
        {
          total-debt: total-debt,
          total-equity: total-equity,
          debt-to-equity-ratio: debt-ratio,
          ltv-ratio: ltv,
          optimization-score: score,
          structured-date: u0
        }
      )
      (var-set next-deal-id (+ deal-id u1))
      (ok deal-id)
    )
  )
)

(define-public (record-transaction (tx-type (string-ascii 50)) (amount uint) (counterparty principal))
  (let ((tx-id (var-get next-transaction-id)))
    (begin
      (map-set transactions
        { transaction-id: tx-id }
        {
          transaction-type: tx-type,
          amount: amount,
          counterparty: counterparty,
          execution-date: u0,
          status: "executed"
        }
      )
      (var-set next-transaction-id (+ tx-id u1))
      (ok tx-id)
    )
  )
)

(define-read-only (get-debt-source (source-id uint))
  (map-get? debt-sources { source-id: source-id })
)

(define-read-only (get-capital-structure (deal-id uint))
  (map-get? capital-structure { deal-id: deal-id })
)

(define-read-only (get-transaction (transaction-id uint))
  (map-get? transactions { transaction-id: transaction-id })
)
