;; HashCanvas - Dynamic NFTs with Bitcoin Data
;; A smart contract for creating NFTs that evolve based on Bitcoin blockchain data

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-listing-not-found (err u104))
(define-constant err-wrong-price (err u105))
(define-constant err-cannot-buy-own-token (err u106))

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% = 250 basis points

;; NFT Definition
(define-non-fungible-token hashcanvas uint)

;; Data Maps
(define-map token-metadata
    uint
    {
        name: (string-ascii 64),
        creator: principal,
        creation-block: uint,
        creation-hash: (buff 32),
        evolution-type: (string-ascii 32),
        base-uri: (string-ascii 256)
    }
)

(define-map token-listings
    uint
    {
        price: uint,
        seller: principal
    }
)

(define-map user-token-count principal uint)

;; Private Functions
(define-private (get-bitcoin-block-data)
    {
        height: block-height,
        hash: (get-block-info? id-header-hash (- block-height u1))
    }
)

;; Read-Only Functions
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
    (ok (get base-uri (unwrap! (map-get? token-metadata token-id) (err err-token-not-found))))
)

(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? hashcanvas token-id))
)

(define-read-only (get-token-metadata (token-id uint))
    (ok (map-get? token-metadata token-id))
)

(define-read-only (get-token-listing (token-id uint))
    (ok (map-get? token-listings token-id))
)

(define-read-only (get-user-token-count (user principal))
    (ok (default-to u0 (map-get? user-token-count user)))
)

(define-read-only (get-dynamic-state (token-id uint))
    (let (
        (metadata (unwrap! (map-get? token-metadata token-id) err-token-not-found))
        (creation-block (get creation-block metadata))
        (blocks-elapsed (- block-height creation-block))
        (current-hash (unwrap! (get-block-info? id-header-hash (- block-height u1)) err-token-not-found))
    )
    (ok {
        token-id: token-id,
        blocks-elapsed: blocks-elapsed,
        current-block: block-height,
        current-hash: current-hash,
        evolution-stage: (/ blocks-elapsed u144) ;; Evolves every ~144 blocks (~1 day)
    }))
)

;; Public Functions
(define-public (mint-hashcanvas (name (string-ascii 64)) (evolution-type (string-ascii 32)) (base-uri (string-ascii 256)))
    (let (
        (token-id (+ (var-get last-token-id) u1))
        (block-data (get-bitcoin-block-data))
        (current-hash (default-to 0x00 (get hash block-data)))
    )
    (try! (nft-mint? hashcanvas token-id tx-sender))
    (map-set token-metadata token-id {
        name: name,
        creator: tx-sender,
        creation-block: (get height block-data),
        creation-hash: current-hash,
        evolution-type: evolution-type,
        base-uri: base-uri
    })
    (map-set user-token-count tx-sender 
        (+ (default-to u0 (map-get? user-token-count tx-sender)) u1))
    (var-set last-token-id token-id)
    (ok token-id))
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (try! (nft-transfer? hashcanvas token-id sender recipient))
        (map-set user-token-count sender 
            (- (default-to u0 (map-get? user-token-count sender)) u1))
        (map-set user-token-count recipient 
            (+ (default-to u0 (map-get? user-token-count recipient)) u1))
        (ok true))
)

(define-public (list-for-sale (token-id uint) (price uint))
    (let (
        (token-owner (unwrap! (nft-get-owner? hashcanvas token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (map-set token-listings token-id {
        price: price,
        seller: tx-sender
    })
    (ok true))
)

(define-public (unlist-from-sale (token-id uint))
    (let (
        (listing (unwrap! (map-get? token-listings token-id) err-listing-not-found))
        (token-owner (unwrap! (nft-get-owner? hashcanvas token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (map-delete token-listings token-id)
    (ok true))
)

(define-public (buy-token (token-id uint))
    (let (
        (listing (unwrap! (map-get? token-listings token-id) err-listing-not-found))
        (price (get price listing))
        (seller (get seller listing))
        (platform-fee (/ (* price (var-get platform-fee-percentage)) u10000))
        (seller-proceeds (- price platform-fee))
    )
    (asserts! (not (is-eq tx-sender seller)) err-cannot-buy-own-token)
    (try! (stx-transfer? seller-proceeds tx-sender seller))
    (try! (stx-transfer? platform-fee tx-sender contract-owner))
    (try! (nft-transfer? hashcanvas token-id seller tx-sender))
    (map-delete token-listings token-id)
    (map-set user-token-count seller 
        (- (default-to u0 (map-get? user-token-count seller)) u1))
    (map-set user-token-count tx-sender 
        (+ (default-to u0 (map-get? user-token-count tx-sender)) u1))
    (ok true))
)

(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set platform-fee-percentage new-fee)
        (ok true))
)

(define-public (burn (token-id uint))
    (let (
        (token-owner (unwrap! (nft-get-owner? hashcanvas token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (try! (nft-burn? hashcanvas token-id token-owner))
    (map-delete token-metadata token-id)
    (map-delete token-listings token-id)
    (map-set user-token-count tx-sender 
        (- (default-to u0 (map-get? user-token-count tx-sender)) u1))
    (ok true))
)