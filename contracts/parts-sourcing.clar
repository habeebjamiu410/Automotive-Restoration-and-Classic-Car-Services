;; Parts Sourcing System Contract
;; Manages parts catalog, suppliers, and procurement for restoration projects

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-PART-EXISTS (err u301))
(define-constant ERR-PART-NOT-FOUND (err u302))
(define-constant ERR-INVALID-INPUT (err u303))
(define-constant ERR-SUPPLIER-NOT-FOUND (err u304))
(define-constant ERR-REQUEST-NOT-FOUND (err u305))
(define-constant ERR-INSUFFICIENT-QUANTITY (err u306))
(define-constant ERR-INVALID-STATUS (err u307))
(define-constant ERR-INVALID-RATING (err u308))

;; Part Condition Constants
(define-constant CONDITION-NEW u1)
(define-constant CONDITION-USED-EXCELLENT u2)
(define-constant CONDITION-USED-GOOD u3)
(define-constant CONDITION-USED-FAIR u4)
(define-constant CONDITION-REFURBISHED u5)
(define-constant CONDITION-REPRODUCTION u6)

;; Request Status Constants
(define-constant REQUEST-PENDING u1)
(define-constant REQUEST-QUOTED u2)
(define-constant REQUEST-ORDERED u3)
(define-constant REQUEST-SHIPPED u4)
(define-constant REQUEST-DELIVERED u5)
(define-constant REQUEST-CANCELLED u6)

;; Data Variables
(define-data-var next-part-id uint u1)
(define-data-var next-supplier-id uint u1)
(define-data-var next-request-id uint u1)

;; Data Maps
(define-map parts-catalog
  { part-id: uint }
  {
    part-number: (string-ascii 50),
    part-name: (string-ascii 100),
    description: (string-ascii 300),
    category: (string-ascii 50),
    make: (string-ascii 50),
    model: (string-ascii 50),
    year-range-start: uint,
    year-range-end: uint,
    oem-part-number: (optional (string-ascii 50)),
    weight: uint,
    dimensions: (string-ascii 100),
    material: (string-ascii 50),
    created-by: principal,
    created-date: uint,
    is-active: bool
  }
)

(define-map part-inventory
  { part-id: uint, supplier-id: uint }
  {
    quantity-available: uint,
    condition: uint,
    price: uint,
    lead-time-days: uint,
    minimum-order: uint,
    last-updated: uint,
    authenticity-verified: bool,
    quality-rating: uint
  }
)

(define-map suppliers
  { supplier-id: uint }
  {
    supplier-name: (string-ascii 100),
    contact-person: (string-ascii 100),
    email: (string-ascii 100),
    phone: (string-ascii 20),
    address: (string-ascii 200),
    specialties: (list 10 (string-ascii 50)),
    rating: uint,
    total-orders: uint,
    successful-deliveries: uint,
    registered-by: principal,
    registration-date: uint,
    is-verified: bool,
    is-active: bool
  }
)

(define-map parts-requests
  { request-id: uint }
  {
    project-id: uint,
    milestone-id: (optional uint),
    requester: principal,
    part-id: uint,
    supplier-id: uint,
    quantity-requested: uint,
    condition-required: uint,
    max-price: uint,
    urgency: uint,
    status: uint,
    quoted-price: uint,
    quoted-lead-time: uint,
    order-date: (optional uint),
    expected-delivery: (optional uint),
    actual-delivery: (optional uint),
    tracking-info: (optional (string-ascii 100)),
    notes: (string-ascii 500),
    created-date: uint,
    last-updated: uint
  }
)

(define-map supplier-ratings
  { supplier-id: uint, rater: principal }
  {
    rating: uint,
    delivery-rating: uint,
    quality-rating: uint,
    communication-rating: uint,
    comments: (string-ascii 300),
    order-reference: (optional uint),
    rating-date: uint
  }
)

(define-map part-reviews
  { part-id: uint, reviewer: principal }
  {
    rating: uint,
    fitment-rating: uint,
    quality-rating: uint,
    value-rating: uint,
    review-text: (string-ascii 500),
    verified-purchase: bool,
    review-date: uint,
    helpful-votes: uint
  }
)

(define-map project-parts-requests
  { project-id: uint }
  { request-ids: (list 100 uint) }
)

(define-map supplier-parts
  { supplier-id: uint }
  { part-ids: (list 500 uint) }
)

(define-map part-suppliers
  { part-id: uint }
  { supplier-ids: (list 50 uint) }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-supplier-owner (supplier-id uint))
  (match (map-get? suppliers { supplier-id: supplier-id })
    supplier-data (is-eq tx-sender (get registered-by supplier-data))
    false
  )
)

;; Parts Catalog Management
(define-public (add-part-to-catalog
  (part-number (string-ascii 50))
  (part-name (string-ascii 100))
  (description (string-ascii 300))
  (category (string-ascii 50))
  (make (string-ascii 50))
  (model (string-ascii 50))
  (year-range-start uint)
  (year-range-end uint)
  (oem-part-number (optional (string-ascii 50)))
  (weight uint)
  (dimensions (string-ascii 100))
  (material (string-ascii 50))
)
  (let (
    (part-id (var-get next-part-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    ;; Validate inputs
    (asserts! (> (len part-number) u0) ERR-INVALID-INPUT)
    (asserts! (> (len part-name) u0) ERR-INVALID-INPUT)
    (asserts! (<= year-range-start year-range-end) ERR-INVALID-INPUT)
    (asserts! (>= year-range-start u1900) ERR-INVALID-INPUT)
    (asserts! (<= year-range-end u2030) ERR-INVALID-INPUT)

    ;; Add part to catalog
    (map-set parts-catalog
      { part-id: part-id }
      {
        part-number: part-number,
        part-name: part-name,
        description: description,
        category: category,
        make: make,
        model: model,
        year-range-start: year-range-start,
        year-range-end: year-range-end,
        oem-part-number: oem-part-number,
        weight: weight,
        dimensions: dimensions,
        material: material,
        created-by: tx-sender,
        created-date: current-time,
        is-active: true
      }
    )

    ;; Increment part ID counter
    (var-set next-part-id (+ part-id u1))

    (ok part-id)
  )
)

;; Supplier Management
(define-public (register-supplier
  (supplier-name (string-ascii 100))
  (contact-person (string-ascii 100))
  (email (string-ascii 100))
  (phone (string-ascii 20))
  (address (string-ascii 200))
  (specialties (list 10 (string-ascii 50)))
)
  (let (
    (supplier-id (var-get next-supplier-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    ;; Validate inputs
    (asserts! (> (len supplier-name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len contact-person) u0) ERR-INVALID-INPUT)
    (asserts! (> (len email) u0) ERR-INVALID-INPUT)

    ;; Register supplier
    (map-set suppliers
      { supplier-id: supplier-id }
      {
        supplier-name: supplier-name,
        contact-person: contact-person,
        email: email,
        phone: phone,
        address: address,
        specialties: specialties,
        rating: u0,
        total-orders: u0,
        successful-deliveries: u0,
        registered-by: tx-sender,
        registration-date: current-time,
        is-verified: false,
        is-active: true
      }
    )

    ;; Increment supplier ID counter
    (var-set next-supplier-id (+ supplier-id u1))

    (ok supplier-id)
  )
)

;; Inventory Management
(define-public (add-part-inventory
  (part-id uint)
  (supplier-id uint)
  (quantity-available uint)
  (condition uint)
  (price uint)
  (lead-time-days uint)
  (minimum-order uint)
  (authenticity-verified bool)
  (quality-rating uint)
)
  (let (
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    ;; Validate inputs
    (asserts! (is-some (map-get? parts-catalog { part-id: part-id })) ERR-PART-NOT-FOUND)
    (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR-SUPPLIER-NOT-FOUND)
    (asserts! (and (>= condition u1) (<= condition u6)) ERR-INVALID-INPUT)
    (asserts! (> price u0) ERR-INVALID-INPUT)
    (asserts! (<= quality-rating u5) ERR-INVALID-INPUT)

    ;; Verify supplier authorization
    (asserts! (or (is-supplier-owner supplier-id) (is-contract-owner)) ERR-NOT-AUTHORIZED)

    ;; Add inventory entry
    (map-set part-inventory
      { part-id: part-id, supplier-id: supplier-id }
      {
        quantity-available: quantity-available,
        condition: condition,
        price: price,
        lead-time-days: lead-time-days,
        minimum-order: minimum-order,
        last-updated: current-time,
        authenticity-verified: authenticity-verified,
        quality-rating: quality-rating
      }
    )

    ;; Update supplier parts mapping
    (let (
      (current-parts (default-to (list) (get part-ids (map-get? supplier-parts { supplier-id: supplier-id }))))
    )
      (map-set supplier-parts
        { supplier-id: supplier-id }
        { part-ids: (unwrap-panic (as-max-len? (append current-parts part-id) u500)) }
      )
    )

    ;; Update part suppliers mapping
    (let (
      (current-suppliers (default-to (list) (get supplier-ids (map-get? part-suppliers { part-id: part-id }))))
    )
      (map-set part-suppliers
        { part-id: part-id }
        { supplier-ids: (unwrap-panic (as-max-len? (append current-suppliers supplier-id) u50)) }
      )
    )

    (ok true)
  )
)

;; Parts Request Management
(define-public (create-parts-request
  (project-id uint)
  (milestone-id (optional uint))
  (part-id uint)
  (supplier-id uint)
  (quantity-requested uint)
  (condition-required uint)
  (max-price uint)
  (urgency uint)
  (notes (string-ascii 500))
)
  (let (
    (request-id (var-get next-request-id))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    ;; Validate inputs
    (asserts! (is-some (map-get? parts-catalog { part-id: part-id })) ERR-PART-NOT-FOUND)
    (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR-SUPPLIER-NOT-FOUND)
    (asserts! (> quantity-requested u0) ERR-INVALID-INPUT)
    (asserts! (and (>= condition-required u1) (<= condition-required u6)) ERR-INVALID-INPUT)
    (asserts! (> max-price u0) ERR-INVALID-INPUT)
    (asserts! (and (>= urgency u1) (<= urgency u5)) ERR-INVALID-INPUT)

    ;; Create parts request
    (map-set parts-requests
      { request-id: request-id }
      {
        project-id: project-id,
        milestone-id: milestone-id,
        requester: tx-sender,
        part-id: part-id,
        supplier-id: supplier-id,
        quantity-requested: quantity-requested,
        condition-required: condition-required,
        max-price: max-price,
        urgency: urgency,
        status: REQUEST-PENDING,
        quoted-price: u0,
        quoted-lead-time: u0,
        order-date: none,
        expected-delivery: none,
        actual-delivery: none,
        tracking-info: none,
        notes: notes,
        created-date: current-time,
        last-updated: current-time
      }
    )

    ;; Update project parts requests mapping
    (let (
      (current-requests (default-to (list) (get request-ids (map-get? project-parts-requests { project-id: project-id }))))
    )
      (map-set project-parts-requests
        { project-id: project-id }
        { request-ids: (unwrap-panic (as-max-len? (append current-requests request-id) u100)) }
      )
    )

    ;; Increment request ID counter
    (var-set next-request-id (+ request-id u1))

    (ok request-id)
  )
)

;; Request Status Management
(define-public (update-request-status
  (request-id uint)
  (new-status uint)
  (quoted-price uint)
  (quoted-lead-time uint)
  (tracking-info (optional (string-ascii 100)))
)
  (let (
    (request-data (unwrap! (map-get? parts-requests { request-id: request-id }) ERR-REQUEST-NOT-FOUND))
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    ;; Verify authorization (supplier or requester can update)
    (asserts! (or (is-eq tx-sender (get requester request-data))
                  (is-supplier-owner (get supplier-id request-data))
                  (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-status u1) (<= new-status u6)) ERR-INVALID-STATUS)

    ;; Update request
    (map-set parts-requests
      { request-id: request-id }
      (merge request-data {
        status: new-status,
        quoted-price: quoted-price,
        quoted-lead-time: quoted-lead-time,
        order-date: (if (is-eq new-status REQUEST-ORDERED) (some current-time) (get order-date request-data)),
        expected-delivery: (if (and (is-eq new-status REQUEST-SHIPPED) (> quoted-lead-time u0))
                            (some (+ current-time (* quoted-lead-time u86400)))
                            (get expected-delivery request-data)),
        actual-delivery: (if (is-eq new-status REQUEST-DELIVERED) (some current-time) (get actual-delivery request-data)),
        tracking-info: tracking-info,
        last-updated: current-time
      })
    )

    ;; Update supplier statistics if delivered
    (if (is-eq new-status REQUEST-DELIVERED)
      (unwrap-panic (update-supplier-stats (get supplier-id request-data) true))
      (if (is-eq new-status REQUEST-ORDERED)
        (unwrap-panic (update-supplier-stats (get supplier-id request-data) false))
        true
      )
    )

    (ok true)
  )
)

;; Rating and Review Functions
(define-public (rate-supplier
  (supplier-id uint)
  (rating uint)
  (delivery-rating uint)
  (quality-rating uint)
  (communication-rating uint)
  (comments (string-ascii 300))
  (order-reference (optional uint))
)
  (let (
    (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
  )
    ;; Validate ratings
    (asserts! (is-some (map-get? suppliers { supplier-id: supplier-id })) ERR-SUPPLIER-NOT-FOUND)
    (asserts! (and (<= rating u5) (>= rating u1)) ERR-INVALID-RATING)
    (asserts! (and (<= delivery-rating u5) (>= delivery-rating u1)) ERR-INVALID-RATING)
    (asserts! (and (<= quality-rating u5) (>= quality-rating u1)) ERR-INVALID-RATING)
    (asserts! (and (<= communication-rating u5) (>= communication-rating u1)) ERR-INVALID-RATING)

    ;; Add rating
    (map-set supplier-ratings
      { supplier-id: supplier-id, rater: tx-sender }
      {
        rating: rating,
        delivery-rating: delivery-rating,
        quality-rating: quality-rating,
        communication-rating: communication-rating,
        comments: comments,
        order-reference: order-reference,
        rating-date: current-time
      }
    )

    (ok true)
  )
)

;; Helper Functions
(define-private (update-supplier-stats (supplier-id uint) (is-delivery bool))
  (let (
    (supplier-data (unwrap! (map-get? suppliers { supplier-id: supplier-id }) ERR-SUPPLIER-NOT-FOUND))
  )
    (map-set suppliers
      { supplier-id: supplier-id }
      (merge supplier-data {
        total-orders: (+ (get total-orders supplier-data) u1),
        successful-deliveries: (if is-delivery
                                (+ (get successful-deliveries supplier-data) u1)
                                (get successful-deliveries supplier-data))
      })
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-part (part-id uint))
  (map-get? parts-catalog { part-id: part-id })
)

(define-read-only (get-supplier (supplier-id uint))
  (map-get? suppliers { supplier-id: supplier-id })
)

(define-read-only (get-part-inventory (part-id uint) (supplier-id uint))
  (map-get? part-inventory { part-id: part-id, supplier-id: supplier-id })
)

(define-read-only (get-parts-request (request-id uint))
  (map-get? parts-requests { request-id: request-id })
)

(define-read-only (get-project-parts-requests (project-id uint))
  (map-get? project-parts-requests { project-id: project-id })
)

(define-read-only (get-supplier-parts (supplier-id uint))
  (map-get? supplier-parts { supplier-id: supplier-id })
)

(define-read-only (get-part-suppliers (part-id uint))
  (map-get? part-suppliers { part-id: part-id })
)

(define-read-only (get-supplier-rating (supplier-id uint) (rater principal))
  (map-get? supplier-ratings { supplier-id: supplier-id, rater: rater })
)

(define-read-only (get-next-part-id)
  (var-get next-part-id)
)

(define-read-only (get-next-supplier-id)
  (var-get next-supplier-id)
)

(define-read-only (get-next-request-id)
  (var-get next-request-id)
)
