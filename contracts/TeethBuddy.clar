;; TeethBuddy - Teething Symptom Tracking and Relief Product Marketplace
;; Manages symptom records, relief products, and marketplace interactions

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-INPUT (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INVALID-RATING (err u104))

;; Data Structures
(define-map symptom-records
  { user: principal, symptom-id: uint }
  {
    symptom-type: (string-ascii 50),
    severity: uint,
    recorded-date: uint,
    relief-method: (string-ascii 100),
    status: (string-ascii 20)
  }
)

(define-map user-profiles
  { user: principal }
  {
    baby-name: (string-ascii 50),
    age-months: uint,
    total-symptoms: uint,
    created-at: uint
  }
)

(define-map relief-products
  { product-id: uint }
  {
    product-name: (string-ascii 50),
    category: (string-ascii 30),
    price-cents: uint,
    rating: uint,
    total-reviews: uint,
    seller: principal,
    active: bool
  }
)

(define-map product-reviews
  { user: principal, product-id: uint }
  {
    rating: uint,
    review-text: (string-ascii 200),
    review-date: uint
  }
)

(define-map symptom-solutions
  { solution-id: uint }
  {
    solution-name: (string-ascii 50),
    description: (string-ascii 150),
    effectiveness-score: uint,
    active: bool
  }
)

(define-data-var symptom-counter uint u0)
(define-data-var product-counter uint u0)
(define-data-var solution-counter uint u0)

;; Read-Only Functions

(define-read-only (get-symptom-record (user principal) (symptom-id uint))
  (ok (map-get? symptom-records { user: user, symptom-id: symptom-id }))
)

(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles { user: user }))
)

(define-read-only (get-product-details (product-id uint))
  (ok (map-get? relief-products { product-id: product-id }))
)

(define-read-only (get-product-review (user principal) (product-id uint))
  (ok (map-get? product-reviews { user: user, product-id: product-id }))
)

(define-read-only (get-solution-details (solution-id uint))
  (ok (map-get? symptom-solutions { solution-id: solution-id }))
)

(define-read-only (get-symptom-counter)
  (ok (var-get symptom-counter))
)

(define-read-only (get-product-counter)
  (ok (var-get product-counter))
)

(define-read-only (get-solution-counter)
  (ok (var-get solution-counter))
)

;; Public Write Functions

(define-public (record-symptom (symptom-type (string-ascii 50)) (severity uint) (relief-method (string-ascii 100)))
  (let ((user tx-sender)
        (current-time block-height)
        (symptom-id (var-get symptom-counter))
        (user-data (map-get? user-profiles { user: user })))
    (if (or (> severity u10) (is-eq severity u0))
      (err u102)
      (begin
        (map-set symptom-records
          { user: user, symptom-id: symptom-id }
          {
            symptom-type: symptom-type,
            severity: severity,
            recorded-date: current-time,
            relief-method: relief-method,
            status: "recorded"
          }
        )
        (match user-data
          data (map-set user-profiles
                 { user: user }
                 {
                   baby-name: (get baby-name data),
                   age-months: (get age-months data),
                   total-symptoms: (+ (get total-symptoms data) u1),
                   created-at: (get created-at data)
                 })
          (map-set user-profiles
            { user: user }
            {
              baby-name: "Baby",
              age-months: u0,
              total-symptoms: u1,
              created-at: current-time
            })
        )
        (var-set symptom-counter (+ symptom-id u1))
        (ok symptom-id)
      )
    )
  )
)

(define-public (update-user-profile (baby-name (string-ascii 50)) (age-months uint))
  (let ((user tx-sender)
        (current-time block-height)
        (user-data (map-get? user-profiles { user: user })))
    (match user-data
      data (begin
        (map-set user-profiles
          { user: user }
          {
            baby-name: baby-name,
            age-months: age-months,
            total-symptoms: (get total-symptoms data),
            created-at: (get created-at data)
          }
        )
        (ok true)
      )
      (begin
        (map-set user-profiles
          { user: user }
          {
            baby-name: baby-name,
            age-months: age-months,
            total-symptoms: u0,
            created-at: current-time
          }
        )
        (ok true)
      )
    )
  )
)

(define-public (create-relief-product (product-name (string-ascii 50)) (category (string-ascii 30)) (price-cents uint))
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err u100)
    (let ((product-id (var-get product-counter)))
      (map-set relief-products
        { product-id: product-id }
        {
          product-name: product-name,
          category: category,
          price-cents: price-cents,
          rating: u0,
          total-reviews: u0,
          seller: tx-sender,
          active: true
        }
      )
      (var-set product-counter (+ product-id u1))
      (ok product-id)
    )
  )
)

(define-public (review-product (product-id uint) (rating uint) (review-text (string-ascii 200)))
  (let ((user tx-sender)
        (current-time block-height)
        (product (map-get? relief-products { product-id: product-id })))
    (if (or (> rating u5) (is-eq rating u0))
      (err u104)
      (match product
        data (begin
          (map-set product-reviews
            { user: user, product-id: product-id }
            {
              rating: rating,
              review-text: review-text,
              review-date: current-time
            }
          )
          (map-set relief-products
            { product-id: product-id }
            (merge data { 
              total-reviews: (+ (get total-reviews data) u1),
              rating: (/ (+ (get rating data) rating) u2)
            })
          )
          (ok true)
        )
        (err u101)
      )
    )
  )
)

(define-public (add-symptom-solution (solution-name (string-ascii 50)) (description (string-ascii 150)) (effectiveness-score uint))
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err u100)
    (if (> effectiveness-score u100)
      (err u102)
      (let ((solution-id (var-get solution-counter)))
        (map-set symptom-solutions
          { solution-id: solution-id }
          {
            solution-name: solution-name,
            description: description,
            effectiveness-score: effectiveness-score,
            active: true
          }
        )
        (var-set solution-counter (+ solution-id u1))
        (ok solution-id)
      )
    )
  )
)

(define-public (deactivate-product (product-id uint))
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err u100)
    (let ((product (map-get? relief-products { product-id: product-id })))
      (match product
        data (begin
          (map-set relief-products
            { product-id: product-id }
            (merge data { active: false })
          )
          (ok true)
        )
        (err u101)
      )
    )
  )
)

(define-public (deactivate-solution (solution-id uint))
  (if (not (is-eq tx-sender CONTRACT-OWNER))
    (err u100)
    (let ((solution (map-get? symptom-solutions { solution-id: solution-id })))
      (match solution
        data (begin
          (map-set symptom-solutions
            { solution-id: solution-id }
            (merge data { active: false })
          )
          (ok true)
        )
        (err u101)
      )
    )
  )
)

(define-public (mark-symptom-resolved (symptom-id uint))
  (let ((user tx-sender)
        (record (map-get? symptom-records { user: user, symptom-id: symptom-id })))
    (match record
      data (begin
        (map-set symptom-records
          { user: user, symptom-id: symptom-id }
          (merge data { status: "resolved" })
        )
        (ok true)
      )
      (err u101)
    )
  )
)