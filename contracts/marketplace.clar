;; Circular Economy Marketplace
;; A decentralized platform for trading secondhand goods and recyclable materials

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-item-not-found (err u101))
(define-constant err-insufficient-funds (err u102))
(define-constant err-invalid-price (err u103))
(define-constant err-invalid-condition (err u104))
(define-constant err-item-not-active (err u105))
(define-constant err-already-purchased (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-cannot-self-purchase (err u108))
(define-constant err-invalid-category (err u109))
(define-constant err-invalid-weight (err u110))

;; Data Variables
(define-data-var item-id-nonce uint u0)
(define-data-var transaction-id-nonce uint u0)
(define-data-var platform-fee-percentage uint u2)
(define-data-var total-items-traded uint u0)
(define-data-var total-weight-recycled uint u0)

;; Item Categories
(define-constant category-electronics u1)
(define-constant category-furniture u2)
(define-constant category-textiles u3)
(define-constant category-metals u4)
(define-constant category-plastics u5)
(define-constant category-organic u6)
(define-constant category-glass u7)
(define-constant category-paper u8)

;; Item Status
(define-constant status-active u1)
(define-constant status-sold u2)
(define-constant status-cancelled u3)

;; Data Maps
(define-map items
    uint
    {
        seller: principal,
        category: uint,
        condition-rating: uint,
        price: uint,
        weight: uint,
        description-hash: (string-ascii 64),
        listed-at: uint,
        status: uint,
        buyer: (optional principal)
    }
)

(define-map user-profiles
    principal
    {
        items-listed: uint,
        items-purchased: uint,
        items-sold: uint,
        total-spent: uint,
        total-earned: uint,
        reputation-score: uint,
        verified-recycler: bool,
        carbon-credits: uint
    }
)

(define-map transactions
    uint
    {
        item-id: uint,
        seller: principal,
        buyer: principal,
        price: uint,
        completed-at: uint,
        seller-rating: uint,
        buyer-rating: uint
    }
)

(define-map user-item-list
    { user: principal, index: uint }
    uint
)

(define-map category-items
    { category: uint, index: uint }
    uint
)

(define-map category-count
    uint
    uint
)

;; Private Functions
(define-private (calculate-platform-fee (price uint))
    (/ (* price (var-get platform-fee-percentage)) u100)
)

(define-private (is-valid-category (category uint))
    (and (>= category u1) (<= category u8))
)

(define-private (is-valid-condition (condition uint))
    (and (>= condition u1) (<= condition u10))
)

(define-private (get-or-create-profile (user principal))
    (match (map-get? user-profiles user)
        profile profile
        {
            items-listed: u0,
            items-purchased: u0,
            items-sold: u0,
            total-spent: u0,
            total-earned: u0,
            reputation-score: u50,
            verified-recycler: false,
            carbon-credits: u0
        }
    )
)

(define-private (update-reputation (user principal) (rating uint))
    (let
        (
            (profile (get-or-create-profile user))
            (current-rep (get reputation-score profile))
            (total-transactions (+ (get items-sold profile) (get items-purchased profile)))
            (new-rep (if (is-eq total-transactions u0)
                rating
                (/ (+ (* current-rep total-transactions) rating) (+ total-transactions u1))
            ))
        )
        (map-set user-profiles user (merge profile { reputation-score: new-rep }))
    )
)

;; Public Functions

;; List a new item for sale
(define-public (list-item (category uint) (condition-rating uint) (price uint) (weight uint) (description-hash (string-ascii 64)))
    (let
        (
            (new-item-id (+ (var-get item-id-nonce) u1))
            (seller-profile (get-or-create-profile tx-sender))
            (current-category-count (default-to u0 (map-get? category-count category)))
        )
        (asserts! (is-valid-category category) err-invalid-category)
        (asserts! (is-valid-condition condition-rating) err-invalid-condition)
        (asserts! (> price u0) err-invalid-price)
        (asserts! (> weight u0) err-invalid-weight)
        
        (map-set items new-item-id {
            seller: tx-sender,
            category: category,
            condition-rating: condition-rating,
            price: price,
            weight: weight,
            description-hash: description-hash,
            listed-at: stacks-block-height,
            status: status-active,
            buyer: none
        })
        
        (map-set user-item-list 
            { user: tx-sender, index: (get items-listed seller-profile) }
            new-item-id
        )
        
        (map-set category-items
            { category: category, index: current-category-count }
            new-item-id
        )
        
        (map-set category-count category (+ current-category-count u1))
        
        (map-set user-profiles tx-sender 
            (merge seller-profile { items-listed: (+ (get items-listed seller-profile) u1) })
        )
        
        (var-set item-id-nonce new-item-id)
        (ok new-item-id)
    )
)

;; Purchase an item
(define-public (purchase-item (item-id uint))
    (let
        (
            (item (unwrap! (map-get? items item-id) err-item-not-found))
            (seller (get seller item))
            (price (get price item))
            (platform-fee (calculate-platform-fee price))
            (seller-amount (- price platform-fee))
            (buyer-profile (get-or-create-profile tx-sender))
            (seller-profile (get-or-create-profile seller))
        )
        (asserts! (is-eq (get status item) status-active) err-item-not-active)
        (asserts! (not (is-eq tx-sender seller)) err-cannot-self-purchase)
        
        (try! (stx-transfer? price tx-sender (as-contract tx-sender)))
        (try! (as-contract (stx-transfer? seller-amount tx-sender seller)))
        
        (map-set items item-id 
            (merge item { 
                status: status-sold, 
                buyer: (some tx-sender)
            })
        )
        
        (map-set user-profiles tx-sender
            (merge buyer-profile {
                items-purchased: (+ (get items-purchased buyer-profile) u1),
                total-spent: (+ (get total-spent buyer-profile) price)
            })
        )
        
        (map-set user-profiles seller
            (merge seller-profile {
                items-sold: (+ (get items-sold seller-profile) u1),
                total-earned: (+ (get total-earned seller-profile) seller-amount)
            })
        )
        
        (var-set total-items-traded (+ (var-get total-items-traded) u1))
        (var-set total-weight-recycled (+ (var-get total-weight-recycled) (get weight item)))
        
        (ok true)
    )
)

;; Complete transaction and add ratings
(define-public (complete-transaction (item-id uint) (seller-rating uint) (buyer-rating uint))
    (let
        (
            (item (unwrap! (map-get? items item-id) err-item-not-found))
            (transaction-id (+ (var-get transaction-id-nonce) u1))
            (seller (get seller item))
            (buyer (unwrap! (get buyer item) err-item-not-found))
        )
        (asserts! (or (is-eq tx-sender seller) (is-eq tx-sender buyer)) err-not-authorized)
        (asserts! (is-eq (get status item) status-sold) err-item-not-active)
        (asserts! (and (>= seller-rating u1) (<= seller-rating u10)) err-invalid-rating)
        (asserts! (and (>= buyer-rating u1) (<= buyer-rating u10)) err-invalid-rating)
        
        (map-set transactions transaction-id {
            item-id: item-id,
            seller: seller,
            buyer: buyer,
            price: (get price item),
            completed-at: stacks-block-height,
            seller-rating: seller-rating,
            buyer-rating: buyer-rating
        })
        
        (update-reputation seller seller-rating)
        (update-reputation buyer buyer-rating)
        
        (var-set transaction-id-nonce transaction-id)
        (ok transaction-id)
    )
)

;; Cancel an active listing
(define-public (cancel-listing (item-id uint))
    (let
        (
            (item (unwrap! (map-get? items item-id) err-item-not-found))
        )
        (asserts! (is-eq tx-sender (get seller item)) err-not-authorized)
        (asserts! (is-eq (get status item) status-active) err-item-not-active)
        
        (map-set items item-id (merge item { status: status-cancelled }))
        (ok true)
    )
)

;; Update listing details (only price and description)
(define-public (update-listing (item-id uint) (new-price uint) (new-description (string-ascii 64)))
    (let
        (
            (item (unwrap! (map-get? items item-id) err-item-not-found))
        )
        (asserts! (is-eq tx-sender (get seller item)) err-not-authorized)
        (asserts! (is-eq (get status item) status-active) err-item-not-active)
        (asserts! (> new-price u0) err-invalid-price)
        
        (map-set items item-id 
            (merge item { 
                price: new-price,
                description-hash: new-description
            })
        )
        (ok true)
    )
)

;; Apply for verified recycler status (simplified - requires min transactions)
(define-public (apply-verified-recycler)
    (let
        (
            (profile (get-or-create-profile tx-sender))
        )
        (asserts! (>= (get items-sold profile) u10) err-not-authorized)
        (asserts! (>= (get reputation-score profile) u70) err-not-authorized)
        
        (map-set user-profiles tx-sender 
            (merge profile { verified-recycler: true })
        )
        (ok true)
    )
)

;; Read-Only Functions

(define-read-only (get-item-details (item-id uint))
    (ok (map-get? items item-id))
)

(define-read-only (get-user-profile (user principal))
    (ok (get-or-create-profile user))
)

(define-read-only (get-transaction (transaction-id uint))
    (ok (map-get? transactions transaction-id))
)

(define-read-only (get-platform-stats)
    (ok {
        total-items-traded: (var-get total-items-traded),
        total-weight-recycled: (var-get total-weight-recycled),
        platform-fee: (var-get platform-fee-percentage),
        total-items-listed: (var-get item-id-nonce)
    })
)

(define-read-only (get-category-item-count (category uint))
    (ok (default-to u0 (map-get? category-count category)))
)

(define-read-only (get-category-item-at-index (category uint) (index uint))
    (ok (map-get? category-items { category: category, index: index }))
)

(define-read-only (get-user-item-at-index (user principal) (index uint))
    (ok (map-get? user-item-list { user: user, index: index }))
)

(define-read-only (calculate-carbon-credit (weight uint))
    (ok (/ (* weight u2) u1000))
)

(define-read-only (estimate-environmental-impact (item-id uint))
    (match (map-get? items item-id)
        item
        (let
            (
                (weight (get weight item))
                (carbon-saved (/ (* weight u2) u1000))
            )
            (ok {
                weight-diverted: weight,
                carbon-credits: carbon-saved,
                category: (get category item)
            })
        )
        err-item-not-found
    )
)

