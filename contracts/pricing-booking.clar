;; Holiday and Event Decoration Services - Pricing and Booking Contract
;; Manages dynamic pricing, service packages, and booking confirmations

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-BOOKING-NOT-FOUND (err u301))
(define-constant ERR-INVALID-PACKAGE (err u302))
(define-constant ERR-INVALID-PRICE (err u303))
(define-constant ERR-PAYMENT-FAILED (err u304))
(define-constant ERR-BOOKING-EXPIRED (err u305))
(define-constant ERR-INSUFFICIENT-PAYMENT (err u306))
(define-constant ERR-BOOKING-ALREADY-PAID (err u307))

;; Data Variables
(define-data-var next-booking-id uint u1)
(define-data-var base-price-per-hour uint u100000) ;; 0.1 STX in microSTX
(define-data-var platform-fee-percent uint u5) ;; 5% platform fee

;; Service complexity multipliers
(define-constant COMPLEXITY-SIMPLE u100) ;; 1.0x
(define-constant COMPLEXITY-MODERATE u150) ;; 1.5x
(define-constant COMPLEXITY-COMPLEX u200) ;; 2.0x
(define-constant COMPLEXITY-PREMIUM u300) ;; 3.0x

;; Service type base prices (in microSTX)
(define-constant PRICE-HOLIDAY u500000) ;; 0.5 STX
(define-constant PRICE-WEDDING u2000000) ;; 2.0 STX
(define-constant PRICE-CORPORATE u1500000) ;; 1.5 STX
(define-constant PRICE-BIRTHDAY u800000) ;; 0.8 STX
(define-constant PRICE-SEASONAL u600000) ;; 0.6 STX

;; Package types
(define-constant PACKAGE-BASIC u1)
(define-constant PACKAGE-STANDARD u2)
(define-constant PACKAGE-PREMIUM u3)
(define-constant PACKAGE-LUXURY u4)

;; Data Maps
(define-map service-packages
  { package-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    base-price: uint,
    duration-hours: uint,
    complexity: uint,
    includes-setup: bool,
    includes-takedown: bool,
    includes-storage: bool,
    max-items: uint,
    active: bool
  }
)

(define-map bookings
  { booking-id: uint }
  {
    service-id: uint,
    customer: principal,
    package-id: uint,
    total-price: uint,
    platform-fee: uint,
    provider-payment: uint,
    paid-amount: uint,
    created-at: uint,
    expires-at: uint,
    payment-status: uint,
    booking-status: uint
  }
)

(define-map price-quotes
  { quote-id: uint }
  {
    service-type: uint,
    package-id: uint,
    duration-hours: uint,
    item-count: uint,
    complexity: uint,
    base-price: uint,
    complexity-fee: uint,
    duration-fee: uint,
    platform-fee: uint,
    total-price: uint,
    valid-until: uint,
    created-by: principal
  }
)

(define-map custom-pricing
  { service-type: uint, complexity: uint }
  { multiplier: uint }
)

(define-data-var next-quote-id uint u1)

;; Payment status
(define-constant PAYMENT-PENDING u1)
(define-constant PAYMENT-PARTIAL u2)
(define-constant PAYMENT-COMPLETE u3)
(define-constant PAYMENT-REFUNDED u4)

;; Booking status
(define-constant BOOKING-ACTIVE u1)
(define-constant BOOKING-CONFIRMED u2)
(define-constant BOOKING-CANCELLED u3)
(define-constant BOOKING-EXPIRED u4)

;; Private Functions
(define-private (calculate-base-price (service-type uint))
  (if (is-eq service-type u1) ;; Holiday
    PRICE-HOLIDAY
    (if (is-eq service-type u2) ;; Wedding
      PRICE-WEDDING
      (if (is-eq service-type u3) ;; Corporate
        PRICE-CORPORATE
        (if (is-eq service-type u4) ;; Birthday
          PRICE-BIRTHDAY
          (if (is-eq service-type u5) ;; Seasonal
            PRICE-SEASONAL
            PRICE-HOLIDAY ;; Default
          )
        )
      )
    )
  )
)

(define-private (calculate-complexity-fee (base-price uint) (complexity uint))
  (/ (* base-price (- complexity u100)) u100)
)

(define-private (calculate-duration-fee (duration-hours uint))
  (if (> duration-hours u4)
    (* (- duration-hours u4) (var-get base-price-per-hour))
    u0
  )
)

(define-private (calculate-platform-fee (subtotal uint))
  (/ (* subtotal (var-get platform-fee-percent)) u100)
)

(define-private (is-valid-package (package-id uint))
  (and
    (>= package-id PACKAGE-BASIC)
    (<= package-id PACKAGE-LUXURY)
  )
)

(define-private (is-valid-complexity (complexity uint))
  (or
    (is-eq complexity COMPLEXITY-SIMPLE)
    (is-eq complexity COMPLEXITY-MODERATE)
    (is-eq complexity COMPLEXITY-COMPLEX)
    (is-eq complexity COMPLEXITY-PREMIUM)
  )
)

;; Public Functions

;; Initialize default service packages
(define-public (initialize-packages)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Basic Package
    (map-set service-packages
      { package-id: PACKAGE-BASIC }
      {
        name: "Basic Decoration",
        description: "Simple decoration setup with basic items",
        base-price: u300000, ;; 0.3 STX
        duration-hours: u2,
        complexity: COMPLEXITY-SIMPLE,
        includes-setup: true,
        includes-takedown: false,
        includes-storage: false,
        max-items: u10,
        active: true
      }
    )

    ;; Standard Package
    (map-set service-packages
      { package-id: PACKAGE-STANDARD }
      {
        name: "Standard Decoration",
        description: "Complete decoration with setup and takedown",
        base-price: u800000, ;; 0.8 STX
        duration-hours: u4,
        complexity: COMPLEXITY-MODERATE,
        includes-setup: true,
        includes-takedown: true,
        includes-storage: false,
        max-items: u25,
        active: true
      }
    )

    ;; Premium Package
    (map-set service-packages
      { package-id: PACKAGE-PREMIUM }
      {
        name: "Premium Decoration",
        description: "Comprehensive decoration with storage included",
        base-price: u1500000, ;; 1.5 STX
        duration-hours: u6,
        complexity: COMPLEXITY-COMPLEX,
        includes-setup: true,
        includes-takedown: true,
        includes-storage: true,
        max-items: u50,
        active: true
      }
    )

    ;; Luxury Package
    (map-set service-packages
      { package-id: PACKAGE-LUXURY }
      {
        name: "Luxury Decoration",
        description: "Full-service luxury decoration experience",
        base-price: u3000000, ;; 3.0 STX
        duration-hours: u8,
        complexity: COMPLEXITY-PREMIUM,
        includes-setup: true,
        includes-takedown: true,
        includes-storage: true,
        max-items: u100,
        active: true
      }
    )

    (ok true)
  )
)

;; Generate price quote
(define-public (generate-quote
  (service-type uint)
  (package-id uint)
  (duration-hours uint)
  (item-count uint)
  (complexity uint)
)
  (let (
    (quote-id (var-get next-quote-id))
    (base-price (calculate-base-price service-type))
    (complexity-fee (calculate-complexity-fee base-price complexity))
    (duration-fee (calculate-duration-fee duration-hours))
    (subtotal (+ base-price complexity-fee duration-fee))
    (platform-fee (calculate-platform-fee subtotal))
    (total-price (+ subtotal platform-fee))
  )
    (asserts! (is-valid-package package-id) ERR-INVALID-PACKAGE)
    (asserts! (is-valid-complexity complexity) ERR-INVALID-PRICE)
    (asserts! (> duration-hours u0) ERR-INVALID-PRICE)

    (map-set price-quotes
      { quote-id: quote-id }
      {
        service-type: service-type,
        package-id: package-id,
        duration-hours: duration-hours,
        item-count: item-count,
        complexity: complexity,
        base-price: base-price,
        complexity-fee: complexity-fee,
        duration-fee: duration-fee,
        platform-fee: platform-fee,
        total-price: total-price,
        valid-until: (+ block-height u144), ;; Valid for ~24 hours
        created-by: tx-sender
      }
    )

    (var-set next-quote-id (+ quote-id u1))
    (ok { quote-id: quote-id, total-price: total-price })
  )
)

;; Create booking from quote
(define-public (create-booking (quote-id uint) (service-id uint))
  (let (
    (quote (unwrap! (map-get? price-quotes { quote-id: quote-id }) ERR-BOOKING-NOT-FOUND))
    (booking-id (var-get next-booking-id))
  )
    (asserts! (is-eq tx-sender (get created-by quote)) ERR-NOT-AUTHORIZED)
    (asserts! (> (get valid-until quote) block-height) ERR-BOOKING-EXPIRED)

    (map-set bookings
      { booking-id: booking-id }
      {
        service-id: service-id,
        customer: tx-sender,
        package-id: (get package-id quote),
        total-price: (get total-price quote),
        platform-fee: (get platform-fee quote),
        provider-payment: (- (get total-price quote) (get platform-fee quote)),
        paid-amount: u0,
        created-at: block-height,
        expires-at: (+ block-height u1008), ;; Expires in ~1 week
        payment-status: PAYMENT-PENDING,
        booking-status: BOOKING-ACTIVE
      }
    )

    (var-set next-booking-id (+ booking-id u1))
    (ok booking-id)
  )
)

;; Process payment for booking
(define-public (process-payment (booking-id uint) (payment-amount uint))
  (let ((booking (unwrap! (map-get? bookings { booking-id: booking-id }) ERR-BOOKING-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get customer booking)) ERR-NOT-AUTHORIZED)
    (asserts! (> (get expires-at booking) block-height) ERR-BOOKING-EXPIRED)
    (asserts! (< (get paid-amount booking) (get total-price booking)) ERR-BOOKING-ALREADY-PAID)
    (asserts! (> payment-amount u0) ERR-INVALID-PRICE)

    (let (
      (new-paid-amount (+ (get paid-amount booking) payment-amount))
      (new-payment-status (if (>= new-paid-amount (get total-price booking))
                           PAYMENT-COMPLETE
                           (if (> new-paid-amount u0)
                             PAYMENT-PARTIAL
                             PAYMENT-PENDING)))
      (new-booking-status (if (is-eq new-payment-status PAYMENT-COMPLETE)
                           BOOKING-CONFIRMED
                           (get booking-status booking)))
    )
      ;; Transfer payment (simplified - in real implementation would use STX transfer)
      (asserts! (>= payment-amount u1) ERR-INSUFFICIENT-PAYMENT)

      ;; Update booking
      (map-set bookings
        { booking-id: booking-id }
        (merge booking {
          paid-amount: new-paid-amount,
          payment-status: new-payment-status,
          booking-status: new-booking-status
        })
      )

      (ok {
        paid-amount: new-paid-amount,
        remaining: (if (> (get total-price booking) new-paid-amount)
                    (- (get total-price booking) new-paid-amount)
                    u0),
        status: new-payment-status
      })
    )
  )
)

;; Cancel booking
(define-public (cancel-booking (booking-id uint))
  (let ((booking (unwrap! (map-get? bookings { booking-id: booking-id }) ERR-BOOKING-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get customer booking))
                  (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! (< (get booking-status booking) BOOKING-CANCELLED) ERR-BOOKING-NOT-FOUND)

    (map-set bookings
      { booking-id: booking-id }
      (merge booking {
        booking-status: BOOKING-CANCELLED,
        payment-status: (if (> (get paid-amount booking) u0)
                         PAYMENT-REFUNDED
                         (get payment-status booking))
      })
    )

    (ok true)
  )
)

;; Update package pricing
(define-public (update-package (package-id uint) (new-base-price uint))
  (let ((package (unwrap! (map-get? service-packages { package-id: package-id }) ERR-INVALID-PACKAGE)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-base-price u0) ERR-INVALID-PRICE)

    (map-set service-packages
      { package-id: package-id }
      (merge package { base-price: new-base-price })
    )

    (ok true)
  )
)

;; Read-only Functions

;; Get package details
(define-read-only (get-package-details (package-id uint))
  (map-get? service-packages { package-id: package-id })
)

;; Get booking details
(define-read-only (get-booking-details (booking-id uint))
  (map-get? bookings { booking-id: booking-id })
)

;; Get quote details
(define-read-only (get-quote-details (quote-id uint))
  (map-get? price-quotes { quote-id: quote-id })
)

;; Calculate instant quote
(define-read-only (calculate-instant-quote
  (service-type uint)
  (duration-hours uint)
  (complexity uint)
)
  (let (
    (base-price (calculate-base-price service-type))
    (complexity-fee (calculate-complexity-fee base-price complexity))
    (duration-fee (calculate-duration-fee duration-hours))
    (subtotal (+ base-price complexity-fee duration-fee))
    (platform-fee (calculate-platform-fee subtotal))
    (total-price (+ subtotal platform-fee))
  )
    {
      base-price: base-price,
      complexity-fee: complexity-fee,
      duration-fee: duration-fee,
      subtotal: subtotal,
      platform-fee: platform-fee,
      total-price: total-price
    }
  )
)

;; Get payment status name
(define-read-only (get-payment-status-name (status uint))
  (if (is-eq status PAYMENT-PENDING)
    "Pending"
    (if (is-eq status PAYMENT-PARTIAL)
      "Partial"
      (if (is-eq status PAYMENT-COMPLETE)
        "Complete"
        (if (is-eq status PAYMENT-REFUNDED)
          "Refunded"
          "Unknown"
        )
      )
    )
  )
)

;; Get booking status name
(define-read-only (get-booking-status-name (status uint))
  (if (is-eq status BOOKING-ACTIVE)
    "Active"
    (if (is-eq status BOOKING-CONFIRMED)
      "Confirmed"
      (if (is-eq status BOOKING-CANCELLED)
        "Cancelled"
        (if (is-eq status BOOKING-EXPIRED)
          "Expired"
          "Unknown"
        )
      )
    )
  )
)

;; Check if quote is valid
(define-read-only (is-quote-valid (quote-id uint))
  (match (map-get? price-quotes { quote-id: quote-id })
    quote (> (get valid-until quote) block-height)
    false
  )
)

;; Get platform fee percentage
(define-read-only (get-platform-fee-percent)
  (var-get platform-fee-percent)
)

;; Get base price per hour
(define-read-only (get-base-price-per-hour)
  (var-get base-price-per-hour)
)
