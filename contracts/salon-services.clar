;; Salon Services Contract
;; Manages service definitions, pricing, and categories for nail salon operations

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-SERVICE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-PRICE (err u102))
(define-constant ERR-INVALID-DURATION (err u103))
(define-constant ERR-SERVICE-EXISTS (err u104))
(define-constant ERR-INVALID-CATEGORY (err u105))

;; Data Variables
(define-data-var next-service-id uint u1)

;; Service Categories
(define-constant CATEGORY-MANICURE u1)
(define-constant CATEGORY-PEDICURE u2)
(define-constant CATEGORY-NAIL-ART u3)
(define-constant CATEGORY-EXTENSIONS u4)
(define-constant CATEGORY-TREATMENT u5)

;; Data Maps
(define-map services
  { service-id: uint }
  {
    name: (string-ascii 100),
    category: uint,
    price: uint,
    duration: uint,
    description: (string-ascii 500),
    active: bool,
    created-at: uint
  }
)

(define-map service-requirements
  { service-id: uint }
  {
    prep-time: uint,
    cleanup-time: uint,
    skill-level: uint,
    equipment-needed: (list 10 uint)
  }
)

(define-map category-info
  { category-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    base-price: uint
  }
)

;; Initialize categories
(map-set category-info { category-id: CATEGORY-MANICURE }
  { name: "Manicure", description: "Basic and specialty manicure services", base-price: u2500 })
(map-set category-info { category-id: CATEGORY-PEDICURE }
  { name: "Pedicure", description: "Basic and specialty pedicure services", base-price: u3500 })
(map-set category-info { category-id: CATEGORY-NAIL-ART }
  { name: "Nail Art", description: "Creative nail art and designs", base-price: u1500 })
(map-set category-info { category-id: CATEGORY-EXTENSIONS }
  { name: "Extensions", description: "Nail extensions and enhancements", base-price: u5000 })
(map-set category-info { category-id: CATEGORY-TREATMENT }
  { name: "Treatment", description: "Nail health and treatment services", base-price: u2000 })

;; Public Functions

;; Add a new service
(define-public (add-service (name (string-ascii 100)) (category uint) (price uint) (duration uint) (description (string-ascii 500)))
  (let ((service-id (var-get next-service-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> price u0) ERR-INVALID-PRICE)
    (asserts! (> duration u0) ERR-INVALID-DURATION)
    (asserts! (<= category u5) ERR-INVALID-CATEGORY)
    (asserts! (>= category u1) ERR-INVALID-CATEGORY)

    (map-set services { service-id: service-id }
      {
        name: name,
        category: category,
        price: price,
        duration: duration,
        description: description,
        active: true,
        created-at: block-height
      })

    (var-set next-service-id (+ service-id u1))
    (ok service-id)
  )
)

;; Update service price
(define-public (update-service-price (service-id uint) (new-price uint))
  (let ((service (unwrap! (map-get? services { service-id: service-id }) ERR-SERVICE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-price u0) ERR-INVALID-PRICE)

    (map-set services { service-id: service-id }
      (merge service { price: new-price }))
    (ok true)
  )
)

;; Update service duration
(define-public (update-service-duration (service-id uint) (new-duration uint))
  (let ((service (unwrap! (map-get? services { service-id: service-id }) ERR-SERVICE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-duration u0) ERR-INVALID-DURATION)

    (map-set services { service-id: service-id }
      (merge service { duration: new-duration }))
    (ok true)
  )
)

;; Toggle service active status
(define-public (toggle-service-status (service-id uint))
  (let ((service (unwrap! (map-get? services { service-id: service-id }) ERR-SERVICE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set services { service-id: service-id }
      (merge service { active: (not (get active service)) }))
    (ok true)
  )
)

;; Set service requirements
(define-public (set-service-requirements (service-id uint) (prep-time uint) (cleanup-time uint) (skill-level uint) (equipment-list (list 10 uint)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? services { service-id: service-id })) ERR-SERVICE-NOT-FOUND)
    (asserts! (<= skill-level u5) ERR-INVALID-DURATION)

    (map-set service-requirements { service-id: service-id }
      {
        prep-time: prep-time,
        cleanup-time: cleanup-time,
        skill-level: skill-level,
        equipment-needed: equipment-list
      })
    (ok true)
  )
)

;; Read-only Functions

;; Get service details
(define-read-only (get-service (service-id uint))
  (map-get? services { service-id: service-id })
)

;; Get service requirements
(define-read-only (get-service-requirements (service-id uint))
  (map-get? service-requirements { service-id: service-id })
)

;; Get category information
(define-read-only (get-category-info (category-id uint))
  (map-get? category-info { category-id: category-id })
)

;; Calculate total service time including prep and cleanup
(define-read-only (calculate-total-time (service-id uint))
  (let (
    (service (unwrap! (map-get? services { service-id: service-id }) (err u0)))
    (requirements (map-get? service-requirements { service-id: service-id }))
  )
    (match requirements
      reqs (ok (+ (get duration service) (get prep-time reqs) (get cleanup-time reqs)))
      (ok (get duration service))
    )
  )
)

;; Calculate package discount
(define-read-only (calculate-package-discount (service-ids (list 10 uint)))
  (let ((total-services (len service-ids)))
    (if (>= total-services u3)
      u15  ;; 15% discount for 3+ services
      (if (>= total-services u2)
        u10  ;; 10% discount for 2 services
        u0   ;; No discount for single service
      )
    )
  )
)

;; Calculate total cost for multiple services
(define-read-only (calculate-total-cost (service-ids (list 10 uint)))
  (let (
    (total-cost (fold calculate-service-cost service-ids u0))
    (discount-percent (calculate-package-discount service-ids))
    (discount-amount (/ (* total-cost discount-percent) u100))
  )
    (ok (- total-cost discount-amount))
  )
)

;; Helper function for cost calculation
(define-private (calculate-service-cost (service-id uint) (acc uint))
  (let ((service (map-get? services { service-id: service-id })))
    (match service
      s (+ acc (get price s))
      acc
    )
  )
)

;; Check if service is available
(define-read-only (is-service-available (service-id uint))
  (let ((service (map-get? services { service-id: service-id })))
    (match service
      s (get active s)
      false
    )
  )
)

;; Get next service ID
(define-read-only (get-next-service-id)
  (var-get next-service-id)
)
