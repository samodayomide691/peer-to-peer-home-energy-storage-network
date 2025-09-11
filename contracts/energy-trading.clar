;; Peer-to-Peer Home Energy Storage Trading Contract
;; A comprehensive system for residential energy trading and storage coordination

;; Error codes
(define-constant ERR-NOT-OWNER (err u100))
(define-constant ERR-SYSTEM-NOT-FOUND (err u101))
(define-constant ERR-INSUFFICIENT-ENERGY (err u102))
(define-constant ERR-INVALID-OFFER (err u103))
(define-constant ERR-UNAUTHORIZED (err u104))
(define-constant ERR-TRADE-NOT-FOUND (err u105))
(define-constant ERR-TRADE-EXPIRED (err u106))
(define-constant ERR-INVALID-BID (err u107))
(define-constant ERR-INSUFFICIENT-BALANCE (err u108))
(define-constant ERR-COOPERATIVE-NOT-FOUND (err u109))
(define-constant ERR-ALREADY-MEMBER (err u110))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Platform fee (1.5%)
(define-constant PLATFORM-FEE-RATE u150)
(define-constant BASIS-POINTS u10000)

;; Energy system status constants
(define-constant STATUS-ACTIVE u0)
(define-constant STATUS-MAINTENANCE u1)
(define-constant STATUS-OFFLINE u2)

;; Trade status constants
(define-constant TRADE-PENDING u0)
(define-constant TRADE-ACCEPTED u1)
(define-constant TRADE-COMPLETED u2)
(define-constant TRADE-CANCELLED u3)

;; Data structures
(define-map energy-systems
  { system-id: uint }
  {
    owner: principal,
    location: (string-ascii 200),
    capacity-kwh: uint,
    current-storage: uint,
    solar-capacity: uint,
    energy-price-per-kwh: uint,
    status: uint,
    total-energy-sold: uint,
    total-energy-bought: uint,
    reputation-score: uint,
    join-date: uint
  })

(define-map user-profiles
  { user: principal }
  {
    total-systems: uint,
    total-trades: uint,
    successful-trades: uint,
    total-energy-traded: uint,
    carbon-credits-earned: uint,
    join-date: uint
  })

(define-map energy-offers
  { offer-id: uint }
  {
    seller: principal,
    system-id: uint,
    energy-amount: uint,
    price-per-kwh: uint,
    total-price: uint,
    expiry-block: uint,
    status: uint,
    created-at: uint
  })

(define-map energy-bids
  { bid-id: uint }
  {
    buyer: principal,
    energy-amount: uint,
    max-price-per-kwh: uint,
    total-budget: uint,
    expiry-block: uint,
    location-preference: (string-ascii 200),
    status: uint,
    created-at: uint
  })

(define-map energy-trades
  { trade-id: uint }
  {
    seller: principal,
    buyer: principal,
    system-id: uint,
    energy-amount: uint,
    price-per-kwh: uint,
    total-price: uint,
    platform-fee: uint,
    trade-status: uint,
    created-at: uint,
    completed-at: (optional uint)
  })

(define-map energy-cooperatives
  { coop-id: uint }
  {
    name: (string-ascii 100),
    coordinator: principal,
    members: uint,
    total-capacity: uint,
    shared-energy-pool: uint,
    location: (string-ascii 200),
    created-at: uint
  })

(define-map cooperative-memberships
  { user: principal, coop-id: uint }
  { joined-at: uint, contribution-kwh: uint }
)

;; User balances for trading
(define-map user-balances
  { user: principal }
  { balance: uint }
)

;; Data variables
(define-data-var next-system-id uint u1)
(define-data-var next-offer-id uint u1)
(define-data-var next-bid-id uint u1)
(define-data-var next-trade-id uint u1)
(define-data-var next-coop-id uint u1)
(define-data-var platform-revenue uint u0)
(define-data-var total-energy-traded uint u0)
(define-data-var total-carbon-credits uint u0)

;; Read-only functions
(define-read-only (get-energy-system (system-id uint))
  (map-get? energy-systems { system-id: system-id }))

(define-read-only (get-user-profile (user principal))
  (map-get? user-profiles { user: user }))

(define-read-only (get-energy-offer (offer-id uint))
  (map-get? energy-offers { offer-id: offer-id }))

(define-read-only (get-energy-bid (bid-id uint))
  (map-get? energy-bids { bid-id: bid-id }))

(define-read-only (get-energy-trade (trade-id uint))
  (map-get? energy-trades { trade-id: trade-id }))

(define-read-only (get-cooperative (coop-id uint))
  (map-get? energy-cooperatives { coop-id: coop-id }))

(define-read-only (get-user-balance (user principal))
  (default-to { balance: u0 }
    (map-get? user-balances { user: user })))

(define-read-only (get-platform-stats)
  {
    total-systems: (var-get next-system-id),
    total-offers: (var-get next-offer-id),
    total-trades: (var-get next-trade-id),
    platform-revenue: (var-get platform-revenue),
    total-energy-traded: (var-get total-energy-traded)
  })

(define-read-only (calculate-trade-cost (energy-amount uint) (price-per-kwh uint))
  (let ((base-cost (* energy-amount price-per-kwh)))
    {
      base-cost: base-cost,
      platform-fee: (/ (* base-cost PLATFORM-FEE-RATE) BASIS-POINTS),
      total-cost: (+ base-cost (/ (* base-cost PLATFORM-FEE-RATE) BASIS-POINTS))
    }))

;; Private functions
(define-private (create-user-profile (user principal))
  (map-set user-profiles
    { user: user }
    {
      total-systems: u0,
      total-trades: u0,
      successful-trades: u0,
      total-energy-traded: u0,
      carbon-credits-earned: u0,
      join-date: block-height
    }))

(define-private (update-reputation (system-id uint) (points uint))
  (let ((system-data (unwrap! (get-energy-system system-id) false)))
    (map-set energy-systems
      { system-id: system-id }
      (merge system-data { 
        reputation-score: (+ (get reputation-score system-data) points) 
      }))
    true))

;; Public functions
(define-public (register-energy-system 
  (location (string-ascii 200))
  (capacity-kwh uint)
  (solar-capacity uint)
  (energy-price-per-kwh uint))
  (let ((system-id (var-get next-system-id)))
    (asserts! (> capacity-kwh u0) (err u400))
    (asserts! (> energy-price-per-kwh u0) (err u401))
    
    (if (is-none (get-user-profile tx-sender))
      (create-user-profile tx-sender)
      true)
    
    (map-set energy-systems
      { system-id: system-id }
      {
        owner: tx-sender,
        location: location,
        capacity-kwh: capacity-kwh,
        current-storage: u0,
        solar-capacity: solar-capacity,
        energy-price-per-kwh: energy-price-per-kwh,
        status: STATUS-ACTIVE,
        total-energy-sold: u0,
        total-energy-bought: u0,
        reputation-score: u100,
        join-date: block-height
      })
    
    ;; Update user profile
    (let ((user-profile (get-user-profile tx-sender)))
      (if (is-some user-profile)
        (map-set user-profiles
          { user: tx-sender }
          (merge (unwrap-panic user-profile) {
            total-systems: (+ (get total-systems (unwrap-panic user-profile)) u1)
          }))
        false))
    
    (var-set next-system-id (+ system-id u1))
    (ok system-id)))

(define-public (update-energy-storage (system-id uint) (new-storage uint))
  (let ((system-data (unwrap! (get-energy-system system-id) ERR-SYSTEM-NOT-FOUND)))
    (asserts! (is-eq (get owner system-data) tx-sender) ERR-NOT-OWNER)
    (asserts! (<= new-storage (get capacity-kwh system-data)) (err u402))
    
    (map-set energy-systems
      { system-id: system-id }
      (merge system-data { current-storage: new-storage }))
    (ok true)))

(define-public (deposit-funds (amount uint))
  (let ((current-balance (get balance (get-user-balance tx-sender))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set user-balances
      { user: tx-sender }
      { balance: (+ current-balance amount) })
    (ok true)))

(define-public (create-energy-offer 
  (system-id uint)
  (energy-amount uint)
  (price-per-kwh uint)
  (expiry-blocks uint))
  (let ((system-data (unwrap! (get-energy-system system-id) ERR-SYSTEM-NOT-FOUND))
        (offer-id (var-get next-offer-id))
        (total-price (* energy-amount price-per-kwh)))
    
    (asserts! (is-eq (get owner system-data) tx-sender) ERR-NOT-OWNER)
    (asserts! (is-eq (get status system-data) STATUS-ACTIVE) (err u403))
    (asserts! (>= (get current-storage system-data) energy-amount) ERR-INSUFFICIENT-ENERGY)
    (asserts! (> energy-amount u0) ERR-INVALID-OFFER)
    (asserts! (> price-per-kwh u0) ERR-INVALID-OFFER)
    
    (map-set energy-offers
      { offer-id: offer-id }
      {
        seller: tx-sender,
        system-id: system-id,
        energy-amount: energy-amount,
        price-per-kwh: price-per-kwh,
        total-price: total-price,
        expiry-block: (+ block-height expiry-blocks),
        status: TRADE-PENDING,
        created-at: block-height
      })
    
    (var-set next-offer-id (+ offer-id u1))
    (ok offer-id)))

(define-public (create-energy-bid 
  (energy-amount uint)
  (max-price-per-kwh uint)
  (location-preference (string-ascii 200))
  (expiry-blocks uint))
  (let ((bid-id (var-get next-bid-id))
        (total-budget (* energy-amount max-price-per-kwh))
        (user-balance (get balance (get-user-balance tx-sender))))
    
    (asserts! (> energy-amount u0) ERR-INVALID-BID)
    (asserts! (> max-price-per-kwh u0) ERR-INVALID-BID)
    (asserts! (>= user-balance total-budget) ERR-INSUFFICIENT-BALANCE)
    
    (if (is-none (get-user-profile tx-sender))
      (create-user-profile tx-sender)
      true)
    
    ;; Lock funds for bid
    (map-set user-balances
      { user: tx-sender }
      { balance: (- user-balance total-budget) })
    
    (map-set energy-bids
      { bid-id: bid-id }
      {
        buyer: tx-sender,
        energy-amount: energy-amount,
        max-price-per-kwh: max-price-per-kwh,
        total-budget: total-budget,
        expiry-block: (+ block-height expiry-blocks),
        location-preference: location-preference,
        status: TRADE-PENDING,
        created-at: block-height
      })
    
    (var-set next-bid-id (+ bid-id u1))
    (ok bid-id)))

(define-public (accept-energy-offer (offer-id uint))
  (let ((offer-data (unwrap! (get-energy-offer offer-id) ERR-TRADE-NOT-FOUND))
        (system-data (unwrap! (get-energy-system (get system-id offer-data)) ERR-SYSTEM-NOT-FOUND))
        (trade-id (var-get next-trade-id))
        (total-cost (+ (get total-price offer-data) 
                       (/ (* (get total-price offer-data) PLATFORM-FEE-RATE) BASIS-POINTS)))
        (user-balance (get balance (get-user-balance tx-sender))))
    
    (asserts! (not (is-eq tx-sender (get seller offer-data))) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status offer-data) TRADE-PENDING) ERR-INVALID-OFFER)
    (asserts! (< block-height (get expiry-block offer-data)) ERR-TRADE-EXPIRED)
    (asserts! (>= user-balance total-cost) ERR-INSUFFICIENT-BALANCE)
    
    (if (is-none (get-user-profile tx-sender))
      (create-user-profile tx-sender)
      true)
    
    (let ((platform-fee (/ (* (get total-price offer-data) PLATFORM-FEE-RATE) BASIS-POINTS))
          (seller-amount (get total-price offer-data))
          (seller-balance (get balance (get-user-balance (get seller offer-data)))))
      
      ;; Process payment
      (map-set user-balances
        { user: tx-sender }
        { balance: (- user-balance total-cost) })
      
      (map-set user-balances
        { user: (get seller offer-data) }
        { balance: (+ seller-balance seller-amount) })
      
      (var-set platform-revenue (+ (var-get platform-revenue) platform-fee)))
    
    ;; Create trade record
    (map-set energy-trades
      { trade-id: trade-id }
      {
        seller: (get seller offer-data),
        buyer: tx-sender,
        system-id: (get system-id offer-data),
        energy-amount: (get energy-amount offer-data),
        price-per-kwh: (get price-per-kwh offer-data),
        total-price: (get total-price offer-data),
        platform-fee: (/ (* (get total-price offer-data) PLATFORM-FEE-RATE) BASIS-POINTS),
        trade-status: TRADE-COMPLETED,
        created-at: block-height,
        completed-at: (some block-height)
      })
    
    ;; Update offer status
    (map-set energy-offers
      { offer-id: offer-id }
      (merge offer-data { status: TRADE-ACCEPTED }))
    
    ;; Update system storage
    (map-set energy-systems
      { system-id: (get system-id offer-data) }
      (merge system-data { 
        current-storage: (- (get current-storage system-data) (get energy-amount offer-data)),
        total-energy-sold: (+ (get total-energy-sold system-data) (get energy-amount offer-data))
      }))
    
    ;; Update statistics
    (var-set next-trade-id (+ trade-id u1))
    (var-set total-energy-traded (+ (var-get total-energy-traded) (get energy-amount offer-data)))
    
    ;; Update user profiles
    (let ((seller-profile (get-user-profile (get seller offer-data)))
          (buyer-profile (get-user-profile tx-sender)))
      (if (is-some seller-profile)
        (map-set user-profiles
          { user: (get seller offer-data) }
          (merge (unwrap-panic seller-profile) {
            total-trades: (+ (get total-trades (unwrap-panic seller-profile)) u1),
            successful-trades: (+ (get successful-trades (unwrap-panic seller-profile)) u1),
            total-energy-traded: (+ (get total-energy-traded (unwrap-panic seller-profile)) (get energy-amount offer-data))
          }))
        false)
      
      (if (is-some buyer-profile)
        (map-set user-profiles
          { user: tx-sender }
          (merge (unwrap-panic buyer-profile) {
            total-trades: (+ (get total-trades (unwrap-panic buyer-profile)) u1),
            successful-trades: (+ (get successful-trades (unwrap-panic buyer-profile)) u1),
            total-energy-traded: (+ (get total-energy-traded (unwrap-panic buyer-profile)) (get energy-amount offer-data))
          }))
        false))
    
    ;; Update reputation
    (update-reputation (get system-id offer-data) u10)
    (ok trade-id)))

(define-public (create-energy-cooperative 
  (name (string-ascii 100))
  (location (string-ascii 200)))
  (let ((coop-id (var-get next-coop-id)))
    (asserts! (> (len name) u0) (err u410))
    
    (map-set energy-cooperatives
      { coop-id: coop-id }
      {
        name: name,
        coordinator: tx-sender,
        members: u1,
        total-capacity: u0,
        shared-energy-pool: u0,
        location: location,
        created-at: block-height
      })
    
    (map-set cooperative-memberships
      { user: tx-sender, coop-id: coop-id }
      { joined-at: block-height, contribution-kwh: u0 })
    
    (var-set next-coop-id (+ coop-id u1))
    (ok coop-id)))

(define-public (join-cooperative (coop-id uint))
  (let ((coop-data (unwrap! (get-cooperative coop-id) ERR-COOPERATIVE-NOT-FOUND)))
    (asserts! (is-none (map-get? cooperative-memberships { user: tx-sender, coop-id: coop-id })) 
              ERR-ALREADY-MEMBER)
    
    (map-set cooperative-memberships
      { user: tx-sender, coop-id: coop-id }
      { joined-at: block-height, contribution-kwh: u0 })
    
    (map-set energy-cooperatives
      { coop-id: coop-id }
      (merge coop-data { members: (+ (get members coop-data) u1) }))
    
    (ok true)))

(define-public (cancel-offer (offer-id uint))
  (let ((offer-data (unwrap! (get-energy-offer offer-id) ERR-TRADE-NOT-FOUND)))
    (asserts! (is-eq tx-sender (get seller offer-data)) ERR-NOT-OWNER)
    (asserts! (is-eq (get status offer-data) TRADE-PENDING) (err u420))
    
    (map-set energy-offers
      { offer-id: offer-id }
      (merge offer-data { status: TRADE-CANCELLED }))
    (ok true)))

(define-public (get-system-count)
  (ok (var-get next-system-id)))

(define-public (get-trade-count)
  (ok (var-get next-trade-id)))
