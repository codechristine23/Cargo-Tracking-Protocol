;; Cargo Tracking Protocol
;; Decentralized cargo shipment tracking for aviation logistics

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_SHIPMENT_NOT_FOUND (err u301))
(define-constant ERR_INVALID_STATUS (err u302))
(define-constant ERR_SHIPMENT_COMPLETED (err u303))

;; Shipment status constants
(define-constant STATUS_CREATED u1)
(define-constant STATUS_PICKED_UP u2)
(define-constant STATUS_IN_TRANSIT u3)
(define-constant STATUS_DELIVERED u4)
(define-constant STATUS_CANCELLED u5)

(define-map shipments
  { shipment-id: uint }
  {
    sender: principal,
    recipient: principal,
    origin-airport: (string-ascii 4),
    destination-airport: (string-ascii 4),
    weight-kg: uint,
    value-usd: uint,
    status: uint,
    created-at: uint,
    pickup-time: uint,
    delivery-time: uint,
    carrier: (string-ascii 20),
    tracking-updates: uint
  }
)

(define-map tracking-updates
  { update-id: uint }
  {
    shipment-id: uint,
    location: (string-ascii 50),
    status: uint,
    timestamp: uint,
    notes: (string-ascii 100),
    updated-by: principal
  }
)

(define-map authorized-carriers
  { carrier: principal }
  { is-authorized: bool, carrier-name: (string-ascii 20) }
)

(define-data-var shipment-counter uint u0)
(define-data-var update-counter uint u0)

(define-public (authorize-carrier (carrier principal) (carrier-name (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set authorized-carriers
      { carrier: carrier }
      { is-authorized: true, carrier-name: carrier-name }
    )
    (ok true)
  )
)

(define-public (create-shipment 
  (recipient principal)
  (origin-airport (string-ascii 4))
  (destination-airport (string-ascii 4))
  (weight-kg uint)
  (value-usd uint)
  (carrier (string-ascii 20)))
  (let (
    (shipment-id (+ (var-get shipment-counter) u1))
  )
    (map-set shipments
      { shipment-id: shipment-id }
      {
        sender: tx-sender,
        recipient: recipient,
        origin-airport: origin-airport,
        destination-airport: destination-airport,
        weight-kg: weight-kg,
        value-usd: value-usd,
        status: STATUS_CREATED,
        created-at: stacks-block-height,
        pickup-time: u0,
        delivery-time: u0,
        carrier: carrier,
        tracking-updates: u0
      }
    )
    (var-set shipment-counter shipment-id)
    (ok shipment-id)
  )
)

(define-public (update-shipment-status 
  (shipment-id uint) 
  (new-status uint) 
  (location (string-ascii 50))
  (notes (string-ascii 100)))
  (let (
    (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) ERR_SHIPMENT_NOT_FOUND))
    (carrier-auth (default-to { is-authorized: false, carrier-name: "" } 
                  (map-get? authorized-carriers { carrier: tx-sender })))
    (update-id (+ (var-get update-counter) u1))
  )
    (asserts! (or (get is-authorized carrier-auth) 
                  (is-eq tx-sender (get sender shipment))
                  (is-eq tx-sender (get recipient shipment))) ERR_UNAUTHORIZED)
    (asserts! (< (get status shipment) STATUS_DELIVERED) ERR_SHIPMENT_COMPLETED)
    (asserts! (and (>= new-status STATUS_CREATED) (<= new-status STATUS_CANCELLED)) ERR_INVALID_STATUS)
    
    ;; Create tracking update
    (map-set tracking-updates
      { update-id: update-id }
      {
        shipment-id: shipment-id,
        location: location,
        status: new-status,
        timestamp: stacks-block-height,
        notes: notes,
        updated-by: tx-sender
      }
    )
    
    ;; Update shipment
    (map-set shipments
      { shipment-id: shipment-id }
      (merge shipment {
        status: new-status,
        pickup-time: (if (is-eq new-status STATUS_PICKED_UP) stacks-block-height (get pickup-time shipment)),
        delivery-time: (if (is-eq new-status STATUS_DELIVERED) stacks-block-height (get delivery-time shipment)),
        tracking-updates: (+ (get tracking-updates shipment) u1)
      })
    )
    
    (var-set update-counter update-id)
    (ok update-id)
  )
)

(define-public (confirm-delivery (shipment-id uint))
  (let (
    (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) ERR_SHIPMENT_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender (get recipient shipment)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status shipment) STATUS_DELIVERED) ERR_INVALID_STATUS)
    (ok true)
  )
)

(define-read-only (get-shipment (shipment-id uint))
  (map-get? shipments { shipment-id: shipment-id })
)

(define-read-only (get-tracking-update (update-id uint))
  (map-get? tracking-updates { update-id: update-id })
)

(define-read-only (get-carrier-auth (carrier principal))
  (map-get? authorized-carriers { carrier: carrier })
)

(define-read-only (get-shipment-status (shipment-id uint))
  (match (map-get? shipments { shipment-id: shipment-id })
    shipment (some (get status shipment))
    none
  )
)

(define-read-only (is-shipment-delivered (shipment-id uint))
  (match (get-shipment-status shipment-id)
    status (is-eq status STATUS_DELIVERED)
    false
  )
)