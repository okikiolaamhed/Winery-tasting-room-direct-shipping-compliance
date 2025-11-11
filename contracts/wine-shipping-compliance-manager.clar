;; title: wine-shipping-compliance-manager
;; version: 1.0.0
;; summary: Wine direct shipping compliance management system
;; description: Verify state shipping laws, maintain shipping licenses, collect state taxes, process compliance reports, and ensure regulatory adherence

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-license-expired (err u105))
(define-constant err-license-not-found (err u106))
(define-constant err-state-not-permitted (err u107))
(define-constant err-volume-exceeded (err u108))
(define-constant err-winery-not-registered (err u109))

;; State permission tiers
(define-constant tier-fully-permitted u1)
(define-constant tier-retailer-license u2)
(define-constant tier-restricted u3)
(define-constant tier-prohibited u4)

;; data vars
(define-data-var winery-nonce uint u0)
(define-data-var shipment-nonce uint u0)
(define-data-var license-nonce uint u0)
(define-data-var total-tax-collected uint u0)
(define-data-var report-nonce uint u0)

;; data maps

;; Winery registry
(define-map wineries
  { winery-id: uint }
  {
    operator: principal,
    winery-name: (string-ascii 128),
    license-number: (string-ascii 64),
    registration-date: uint,
    total-shipments: uint,
    active: bool
  }
)

;; State regulations database
(define-map state-regulations
  { state-code: (string-ascii 2) }
  {
    permission-tier: uint,
    requires-license: bool,
    annual-volume-limit: uint,
    excise-tax-rate: uint,
    sales-tax-rate: uint,
    age-verification-required: bool,
    label-registration-required: bool,
    last-updated: uint
  }
)

;; Winery state licenses
(define-map state-licenses
  { license-id: uint }
  {
    winery-id: uint,
    state-code: (string-ascii 2),
    license-number: (string-ascii 64),
    issue-date: uint,
    expiration-date: uint,
    status: bool,
    license-type: (string-ascii 32)
  }
)

;; Shipment records
(define-map shipment-records
  { shipment-id: uint }
  {
    winery-id: uint,
    destination-state: (string-ascii 2),
    shipment-date: uint,
    bottle-count: uint,
    volume-gallons: uint,
    order-value: uint,
    excise-tax: uint,
    sales-tax: uint,
    total-tax: uint,
    carrier: (string-ascii 64),
    tracking-number: (string-ascii 128),
    compliant: bool
  }
)

;; Annual volume tracking by winery and state
(define-map annual-volumes
  { winery-id: uint, state-code: (string-ascii 2), year: uint }
  { total-gallons: uint, shipment-count: uint }
)

;; Compliance reports
(define-map compliance-reports
  { report-id: uint }
  {
    winery-id: uint,
    reporting-period-start: uint,
    reporting-period-end: uint,
    total-shipments: uint,
    total-volume: uint,
    total-taxes: uint,
    states-shipped: uint,
    generated-date: uint,
    report-hash: (string-ascii 64)
  }
)

;; License lookup index
(define-map winery-state-license-index
  { winery-id: uint, state-code: (string-ascii 2) }
  { license-id: uint }
)

;; public functions

;; Register winery for direct shipping
(define-public (register-winery
    (winery-name (string-ascii 128))
    (license-number (string-ascii 64))
  )
  (let
    (
      (winery-id (+ (var-get winery-nonce) u1))
      (operator tx-sender)
    )
    (asserts! (> (len winery-name) u0) err-invalid-data)
    (asserts! (> (len license-number) u0) err-invalid-data)
    
    (map-set wineries
      { winery-id: winery-id }
      {
        operator: operator,
        winery-name: winery-name,
        license-number: license-number,
        registration-date: stacks-block-height,
        total-shipments: u0,
        active: true
      }
    )
    
    (var-set winery-nonce winery-id)
    (ok winery-id)
  )
)

;; Add state shipping license
(define-public (add-state-license
    (winery-id uint)
    (state-code (string-ascii 2))
    (license-num (string-ascii 64))
    (issue-date uint)
    (expiration-date uint)
    (license-type (string-ascii 32))
  )
  (let
    (
      (license-id (+ (var-get license-nonce) u1))
      (winery (unwrap! (map-get? wineries { winery-id: winery-id }) err-winery-not-registered))
    )
    (asserts! (is-eq tx-sender (get operator winery)) err-unauthorized)
    (asserts! (> expiration-date issue-date) err-invalid-data)
    
    (map-set state-licenses
      { license-id: license-id }
      {
        winery-id: winery-id,
        state-code: state-code,
        license-number: license-num,
        issue-date: issue-date,
        expiration-date: expiration-date,
        status: true,
        license-type: license-type
      }
    )
    
    ;; Create index for quick lookup
    (map-set winery-state-license-index
      { winery-id: winery-id, state-code: state-code }
      { license-id: license-id }
    )
    
    (var-set license-nonce license-id)
    (ok license-id)
  )
)

;; Update state regulation data
(define-public (update-state-regulation
    (state-code (string-ascii 2))
    (tier uint)
    (requires-lic bool)
    (volume-limit uint)
    (excise-rate uint)
    (sales-rate uint)
    (age-verify bool)
    (label-reg bool)
  )
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (or 
      (is-eq tier tier-fully-permitted)
      (is-eq tier tier-retailer-license)
      (is-eq tier tier-restricted)
      (is-eq tier tier-prohibited)
    ) err-invalid-data)
    
    (ok (map-set state-regulations
      { state-code: state-code }
      {
        permission-tier: tier,
        requires-license: requires-lic,
        annual-volume-limit: volume-limit,
        excise-tax-rate: excise-rate,
        sales-tax-rate: sales-rate,
        age-verification-required: age-verify,
        label-registration-required: label-reg,
        last-updated: stacks-block-height
      }
    ))
  )
)

;; Record compliant shipment
(define-public (record-shipment
    (winery-id uint)
    (dest-state (string-ascii 2))
    (bottles uint)
    (gallons uint)
    (order-val uint)
    (carrier (string-ascii 64))
    (tracking (string-ascii 128))
  )
  (let
    (
      (shipment-id (+ (var-get shipment-nonce) u1))
      (winery (unwrap! (map-get? wineries { winery-id: winery-id }) err-winery-not-registered))
      (state-regs (unwrap! (map-get? state-regulations { state-code: dest-state }) err-state-not-permitted))
      (current-year u2025) ;; Simplified - in production would calculate from block height
      (taxes (calculate-tax-amounts order-val (get excise-tax-rate state-regs) (get sales-tax-rate state-regs)))
    )
    (asserts! (is-eq tx-sender (get operator winery)) err-unauthorized)
    (asserts! (not (is-eq (get permission-tier state-regs) tier-prohibited)) err-state-not-permitted)
    
    ;; Verify license if required
    (if (get requires-license state-regs)
      (asserts! (is-license-valid winery-id dest-state) err-license-not-found)
      true
    )
    
    ;; Check volume limits
    (try! (check-and-update-volume winery-id dest-state current-year gallons (get annual-volume-limit state-regs)))
    
    ;; Record shipment
    (map-set shipment-records
      { shipment-id: shipment-id }
      {
        winery-id: winery-id,
        destination-state: dest-state,
        shipment-date: stacks-block-height,
        bottle-count: bottles,
        volume-gallons: gallons,
        order-value: order-val,
        excise-tax: (get excise taxes),
        sales-tax: (get sales taxes),
        total-tax: (get total taxes),
        carrier: carrier,
        tracking-number: tracking,
        compliant: true
      }
    )
    
    ;; Update winery totals
    (map-set wineries
      { winery-id: winery-id }
      (merge winery { total-shipments: (+ (get total-shipments winery) u1) })
    )
    
    ;; Update total taxes collected
    (var-set total-tax-collected (+ (var-get total-tax-collected) (get total taxes)))
    (var-set shipment-nonce shipment-id)
    (ok shipment-id)
  )
)

;; Update license status (renewal/expiration)
(define-public (update-license-status
    (license-id uint)
    (new-expiration uint)
    (active bool)
  )
  (let
    (
      (license (unwrap! (map-get? state-licenses { license-id: license-id }) err-license-not-found))
      (winery (unwrap! (map-get? wineries { winery-id: (get winery-id license) }) err-winery-not-registered))
    )
    (asserts! (is-eq tx-sender (get operator winery)) err-unauthorized)
    
    (ok (map-set state-licenses
      { license-id: license-id }
      (merge license {
        expiration-date: new-expiration,
        status: active
      })
    ))
  )
)

;; Generate compliance report
(define-public (generate-compliance-report
    (winery-id uint)
    (period-start uint)
    (period-end uint)
    (total-ships uint)
    (total-vol uint)
    (total-tax uint)
    (states-count uint)
    (report-hash (string-ascii 64))
  )
  (let
    (
      (report-id (+ (var-get report-nonce) u1))
      (winery (unwrap! (map-get? wineries { winery-id: winery-id }) err-winery-not-registered))
    )
    (asserts! (is-eq tx-sender (get operator winery)) err-unauthorized)
    
    (map-set compliance-reports
      { report-id: report-id }
      {
        winery-id: winery-id,
        reporting-period-start: period-start,
        reporting-period-end: period-end,
        total-shipments: total-ships,
        total-volume: total-vol,
        total-taxes: total-tax,
        states-shipped: states-count,
        generated-date: stacks-block-height,
        report-hash: report-hash
      }
    )
    
    (var-set report-nonce report-id)
    (ok report-id)
  )
)

;; read only functions

;; Get winery information
(define-read-only (get-winery-info (winery-id uint))
  (map-get? wineries { winery-id: winery-id })
)

;; Get state regulations
(define-read-only (get-state-regulations (state-code (string-ascii 2)))
  (map-get? state-regulations { state-code: state-code })
)

;; Get license details
(define-read-only (get-license (license-id uint))
  (map-get? state-licenses { license-id: license-id })
)

;; Get shipment record
(define-read-only (get-shipment-record (shipment-id uint))
  (map-get? shipment-records { shipment-id: shipment-id })
)

;; Get compliance report
(define-read-only (get-compliance-report (report-id uint))
  (map-get? compliance-reports { report-id: report-id })
)

;; Check if winery has valid license for state
(define-read-only (check-license-status (winery-id uint) (state-code (string-ascii 2)))
  (match (map-get? winery-state-license-index { winery-id: winery-id, state-code: state-code })
    index-entry
      (match (map-get? state-licenses { license-id: (get license-id index-entry) })
        license
          (ok {
            valid: (and 
              (get status license)
              (> (get expiration-date license) stacks-block-height)
            ),
            expiration: (get expiration-date license),
            license-number: (get license-number license)
          })
        err-license-not-found
      )
    err-license-not-found
  )
)

;; Get annual volume for winery in state
(define-read-only (get-annual-volume (winery-id uint) (state-code (string-ascii 2)) (year uint))
  (match (map-get? annual-volumes { winery-id: winery-id, state-code: state-code, year: year })
    volume (ok volume)
    (ok { total-gallons: u0, shipment-count: u0 })
  )
)

;; Calculate tax liability
(define-read-only (calculate-tax-liability (state-code (string-ascii 2)) (order-value uint))
  (match (map-get? state-regulations { state-code: state-code })
    regs (ok (calculate-tax-amounts order-value (get excise-tax-rate regs) (get sales-tax-rate regs)))
    err-state-not-permitted
  )
)

;; Verify shipment eligibility
(define-read-only (verify-shipment-eligibility
    (winery-id uint)
    (state-code (string-ascii 2))
    (volume uint)
  )
  (let
    (
      (winery (unwrap! (map-get? wineries { winery-id: winery-id }) err-winery-not-registered))
      (state-regs (unwrap! (map-get? state-regulations { state-code: state-code }) err-state-not-permitted))
      (current-year u2025)
      (annual-vol (default-to 
        { total-gallons: u0, shipment-count: u0 }
        (map-get? annual-volumes { winery-id: winery-id, state-code: state-code, year: current-year })
      ))
    )
    (ok {
      eligible: (and
        (get active winery)
        (not (is-eq (get permission-tier state-regs) tier-prohibited))
        (if (get requires-license state-regs)
          (is-license-valid winery-id state-code)
          true
        )
        (<= (+ (get total-gallons annual-vol) volume) (get annual-volume-limit state-regs))
      ),
      permission-tier: (get permission-tier state-regs),
      requires-license: (get requires-license state-regs),
      volume-remaining: (- (get annual-volume-limit state-regs) (get total-gallons annual-vol))
    })
  )
)

;; Get total shipments count
(define-read-only (get-total-shipments)
  (ok (var-get shipment-nonce))
)

;; Get total tax collected
(define-read-only (get-total-tax-collected)
  (ok (var-get total-tax-collected))
)

;; private functions

;; Check if license is valid
(define-private (is-license-valid (winery-id uint) (state-code (string-ascii 2)))
  (match (map-get? winery-state-license-index { winery-id: winery-id, state-code: state-code })
    index-entry
      (match (map-get? state-licenses { license-id: (get license-id index-entry) })
        license
          (and 
            (get status license)
            (> (get expiration-date license) stacks-block-height)
          )
        false
      )
    false
  )
)

;; Calculate tax amounts
(define-private (calculate-tax-amounts (order-value uint) (excise-rate uint) (sales-rate uint))
  (let
    (
      (excise-tax (/ (* order-value excise-rate) u10000))
      (sales-tax (/ (* order-value sales-rate) u10000))
    )
    {
      excise: excise-tax,
      sales: sales-tax,
      total: (+ excise-tax sales-tax)
    }
  )
)

;; Check and update annual volume
(define-private (check-and-update-volume (winery-id uint) (state-code (string-ascii 2)) (year uint) (gallons uint) (limit uint))
  (let
    (
      (current-volume (default-to 
        { total-gallons: u0, shipment-count: u0 }
        (map-get? annual-volumes { winery-id: winery-id, state-code: state-code, year: year })
      ))
      (new-total (+ (get total-gallons current-volume) gallons))
    )
    (asserts! (<= new-total limit) err-volume-exceeded)
    
    (ok (map-set annual-volumes
      { winery-id: winery-id, state-code: state-code, year: year }
      {
        total-gallons: new-total,
        shipment-count: (+ (get shipment-count current-volume) u1)
      }
    ))
  )
)

