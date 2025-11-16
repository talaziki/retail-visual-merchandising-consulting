
;; Retail Visual Merchandising Consulting Platform
;; Presentation platform for display design, product placement, seasonal planning, and execution standards

(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-STORE-NOT-FOUND (err u102))
(define-constant ERR-DISPLAY-NOT-FOUND (err u103))
(define-constant ERR-INVALID-CATEGORY (err u104))

(define-data-var store-counter uint u0)
(define-data-var display-counter uint u0)
(define-data-var campaign-counter uint u0)
(define-data-var consultant-admin principal tx-sender)

(define-map retail-stores
  { store-id: uint }
  {
    store-name: (string-ascii 128),
    consultant: principal,
    location: (string-ascii 256)
  }
)

(define-map display-designs
  { display-id: uint }
  {
    store-id: uint,
    category-type: (string-ascii 64),
    design-description: (string-ascii 256),
    impact-rating: uint,
    approved: bool
  }
)

(define-map product-placements
  { store-id: uint, placement-id: uint }
  {
    location-zone: (string-ascii 64),
    featured-products: (string-ascii 128),
    placement-strategy: (string-ascii 32),
    conversion-uplift: uint
  }
)

(define-map seasonal-campaigns
  { campaign-id: uint }
  {
    store-id: uint,
    season-name: (string-ascii 32),
    theme: (string-ascii 128),
    status: (string-ascii 32)
  }
)

(define-map execution-standards
  { store-id: uint }
  {
    setup-guidelines: (string-ascii 256),
    quality-checklist: (string-ascii 256),
    refresh-frequency: uint,
    compliance-score: uint
  }
)

(define-public (register-store (name (string-ascii 128)) (location (string-ascii 256)))
  (let ((new-id (+ (var-get store-counter) u1)))
    (begin
      (map-set retail-stores
        { store-id: new-id }
        {
          store-name: name,
          consultant: tx-sender,
          location: location
        }
      )
      (var-set store-counter new-id)
      (ok new-id)
    )
  )
)

(define-public (create-display-design (display-id uint) (store-id uint) (category (string-ascii 64)) (description (string-ascii 256)) (impact uint))
  (match (map-get? retail-stores { store-id: store-id })
    store
    (if (is-eq (get consultant store) tx-sender)
      (begin
        (map-set display-designs
          { display-id: display-id }
          {
            store-id: store-id,
            category-type: category,
            design-description: description,
            impact-rating: impact,
            approved: false
          }
        )
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-STORE-NOT-FOUND
  )
)

(define-public (approve-display-design (display-id uint))
  (match (map-get? display-designs { display-id: display-id })
    design
    (begin
      (map-set display-designs
        { display-id: display-id }
        (merge design { approved: true })
      )
      (ok true)
    )
    ERR-DISPLAY-NOT-FOUND
  )
)

(define-public (plan-product-placement (store-id uint) (placement-id uint) (zone (string-ascii 64)) (products (string-ascii 128)) (strategy (string-ascii 32)) (uplift uint))
  (match (map-get? retail-stores { store-id: store-id })
    store
    (if (is-eq (get consultant store) tx-sender)
      (begin
        (map-set product-placements
          { store-id: store-id, placement-id: placement-id }
          {
            location-zone: zone,
            featured-products: products,
            placement-strategy: strategy,
            conversion-uplift: uplift
          }
        )
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-STORE-NOT-FOUND
  )
)

(define-public (launch-seasonal-campaign (campaign-id uint) (store-id uint) (season (string-ascii 32)) (theme (string-ascii 128)))
  (match (map-get? retail-stores { store-id: store-id })
    store
    (if (is-eq (get consultant store) tx-sender)
      (begin
        (map-set seasonal-campaigns
          { campaign-id: campaign-id }
          {
            store-id: store-id,
            season-name: season,
            theme: theme,
            status: "active"
          }
        )
        (var-set campaign-counter (+ (var-get campaign-counter) u1))
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-STORE-NOT-FOUND
  )
)

(define-public (set-execution-standards (store-id uint) (guidelines (string-ascii 256)) (checklist (string-ascii 256)) (refresh-freq uint) (compliance uint))
  (match (map-get? retail-stores { store-id: store-id })
    store
    (if (is-eq (get consultant store) tx-sender)
      (begin
        (map-set execution-standards
          { store-id: store-id }
          {
            setup-guidelines: guidelines,
            quality-checklist: checklist,
            refresh-frequency: refresh-freq,
            compliance-score: compliance
          }
        )
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
    ERR-STORE-NOT-FOUND
  )
)

(define-read-only (get-store-info (store-id uint))
  (map-get? retail-stores { store-id: store-id })
)

(define-read-only (get-display-design (display-id uint))
  (map-get? display-designs { display-id: display-id })
)

(define-read-only (get-product-placement (store-id uint) (placement-id uint))
  (map-get? product-placements { store-id: store-id, placement-id: placement-id })
)

(define-read-only (get-campaign-details (campaign-id uint))
  (map-get? seasonal-campaigns { campaign-id: campaign-id })
)

(define-read-only (get-execution-standards (store-id uint))
  (map-get? execution-standards { store-id: store-id })
)

(define-read-only (get-total-stores)
  (var-get store-counter)
)

(define-read-only (get-total-displays)
  (var-get display-counter)
)

(define-read-only (get-total-campaigns)
  (var-get campaign-counter)
)

