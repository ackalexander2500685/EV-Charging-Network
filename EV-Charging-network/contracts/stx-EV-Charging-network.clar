;; EV Charging Network - Decentralized Payment System
;; Smart contract for managing EV charging stations and payments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-session-active (err u105))
(define-constant err-insufficient-payment (err u106))

;; Data Variables
(define-data-var station-count uint u0)
(define-data-var session-count uint u0)

;; Data Maps
(define-map charging-stations
  { station-id: uint }
  {
    owner: principal,
    location: (string-ascii 100),
    rate-per-kwh: uint,
    is-active: bool,
    total-revenue: uint
  }
)

(define-map charging-sessions
  { session-id: uint }
  {
    station-id: uint,
    user: principal,
    start-time: uint,
    end-time: (optional uint),
    energy-consumed: uint,
    amount-paid: uint,
    is-completed: bool
  }
)

(define-map station-operators
  { operator: principal }
  { station-ids: (list 50 uint) }
)

;; Read-only functions
(define-read-only (get-station (station-id uint))
  (map-get? charging-stations { station-id: station-id })
)

(define-read-only (get-session (session-id uint))
  (map-get? charging-sessions { session-id: session-id })
)

(define-read-only (get-station-count)
  (ok (var-get station-count))
)

(define-read-only (get-operator-stations (operator principal))
  (map-get? station-operators { operator: operator })
)

;; Public functions

;; Register a new charging station
(define-public (register-station (location (string-ascii 100)) (rate-per-kwh uint))
  (let
    (
      (new-station-id (+ (var-get station-count) u1))
      (operator-data (default-to { station-ids: (list) } 
        (map-get? station-operators { operator: tx-sender })))
    )
    (asserts! (> rate-per-kwh u0) err-invalid-amount)
    
    (map-set charging-stations
      { station-id: new-station-id }
      {
        owner: tx-sender,
        location: location,
        rate-per-kwh: rate-per-kwh,
        is-active: true,
        total-revenue: u0
      }
    )
    
    (map-set station-operators
      { operator: tx-sender }
      { station-ids: (unwrap-panic (as-max-len? 
        (append (get station-ids operator-data) new-station-id) u50)) }
    )
    
    (var-set station-count new-station-id)
    (ok new-station-id)
  )
)

;; Start a charging session
(define-public (start-session (station-id uint))
  (let
    (
      (station (unwrap! (get-station station-id) err-not-found))
      (new-session-id (+ (var-get session-count) u1))
    )
    (asserts! (get is-active station) err-unauthorized)
    
    (map-set charging-sessions
      { session-id: new-session-id }
      {
        station-id: station-id,
        user: tx-sender,
        start-time: stacks-block-height,
        end-time: none,
        energy-consumed: u0,
        amount-paid: u0,
        is-completed: false
      }
    )
    
    (var-set session-count new-session-id)
    (ok new-session-id)
  )
)

;; End session and process payment
(define-public (end-session (session-id uint) (energy-kwh uint))
  (let
    (
      (session (unwrap! (get-session session-id) err-not-found))
      (station (unwrap! (get-station (get station-id session)) err-not-found))
      (payment-amount (* energy-kwh (get rate-per-kwh station)))
    )
    (asserts! (is-eq tx-sender (get user session)) err-unauthorized)
    (asserts! (not (get is-completed session)) err-session-active)
    (asserts! (> energy-kwh u0) err-invalid-amount)
    
    ;; Transfer payment to station owner
    (try! (stx-transfer? payment-amount tx-sender (get owner station)))
    
    ;; Update session
    (map-set charging-sessions
      { session-id: session-id }
      (merge session {
        end-time: (some stacks-block-height),
        energy-consumed: energy-kwh,
        amount-paid: payment-amount,
        is-completed: true
      })
    )
    
    ;; Update station revenue
    (map-set charging-stations
      { station-id: (get station-id session) }
      (merge station {
        total-revenue: (+ (get total-revenue station) payment-amount)
      })
    )
    
    (ok payment-amount)
  )
)

;; Update station rate
(define-public (update-station-rate (station-id uint) (new-rate uint))
  (let
    (
      (station (unwrap! (get-station station-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner station)) err-unauthorized)
    (asserts! (> new-rate u0) err-invalid-amount)
    
    (map-set charging-stations
      { station-id: station-id }
      (merge station { rate-per-kwh: new-rate })
    )
    (ok true)
  )
)

;; Toggle station active status
(define-public (toggle-station-status (station-id uint))
  (let
    (
      (station (unwrap! (get-station station-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner station)) err-unauthorized)
    
    (map-set charging-stations
      { station-id: station-id }
      (merge station { is-active: (not (get is-active station)) })
    )
    (ok true)
  )
)