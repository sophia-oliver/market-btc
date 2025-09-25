;; Title: MarketBTC - Bitcoin-Native Decentralized Marketplace
;;
;; Summary:
;; A fully decentralized marketplace built on Stacks with seamless Bitcoin settlement,
;; supporting direct sales, auctions, brand verification, and customer reviews.
;;
;; Description:
;; This contract enables a trustless commerce ecosystem where merchants can register brands,
;; list products for direct sale or auction, and build reputation through customer reviews.
;; All transactions settle with Bitcoin's security through the Stacks protocol, with
;; transparent platform fees and automated escrow functionality for auctions.

;; Constants 
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-brand-owner (err u101))
(define-constant err-invalid-price (err u102))
(define-constant err-listing-not-found (err u103))
(define-constant err-insufficient-funds (err u104))
(define-constant err-auction-ended (err u105))
(define-constant err-bid-too-low (err u106))
(define-constant err-no-active-auction (err u107))
(define-constant err-invalid-duration (err u108))
(define-constant err-invalid-rating (err u109))
(define-constant err-invalid-input (err u110))

;; Data Variables
(define-data-var platform-fee uint u25) ;; 2.5% fee

;; Data Maps
(define-map Brands principal 
  {
    name: (string-ascii 50),
    verified: bool,
    created-at: uint
  }
)

(define-map Products uint 
  {
    brand: principal,
    name: (string-ascii 100),
    description: (string-ascii 500),
    price: uint,
    available: bool,
    created-at: uint,
    is-auction: bool
  }
)

(define-map Auctions uint
  {
    end-block: uint,
    min-price: uint,
    highest-bid: uint,
    highest-bidder: (optional principal),
    is-active: bool
  }
)

(define-map Reviews {product-id: uint, reviewer: principal}
  {
    rating: uint,
    comment: (string-ascii 200),
    timestamp: uint
  }
)

;; Product ID counter
(define-data-var product-counter uint u0)

;; Input Validation Functions

;; Validate string is not empty and doesn't contain only whitespace
(define-private (is-valid-string (input (string-ascii 500)))
  (let ((trimmed (unwrap-panic (as-max-len? input u500))))
    (and 
      (> (len trimmed) u0)
      (not (is-eq trimmed ""))
      ;; Check it's not just whitespace (basic check for space character)
      (not (is-eq (element-at trimmed u0) (some " ")))
    )
  )
)

;; Validate brand name
(define-private (is-valid-brand-name (name (string-ascii 50)))
  (let ((trimmed-name (unwrap-panic (as-max-len? name u50))))
    (and 
      (> (len trimmed-name) u2)  ;; At least 3 characters
      (< (len trimmed-name) u51) ;; Max 50 characters
      (is-valid-string (unwrap-panic (as-max-len? trimmed-name u500)))
    )
  )
)

;; Validate product name
(define-private (is-valid-product-name (name (string-ascii 100)))
  (let ((trimmed-name (unwrap-panic (as-max-len? name u100))))
    (and 
      (> (len trimmed-name) u2)   ;; At least 3 characters
      (< (len trimmed-name) u101) ;; Max 100 characters
      (is-valid-string (unwrap-panic (as-max-len? trimmed-name u500)))
    )
  )
)

;; Validate product description
(define-private (is-valid-description (description (string-ascii 500)))
  (let ((trimmed-desc (unwrap-panic (as-max-len? description u500))))
    (and 
      (> (len trimmed-desc) u9)   ;; At least 10 characters
      (< (len trimmed-desc) u501) ;; Max 500 characters
      (is-valid-string trimmed-desc)
    )
  )
)

;; Validate comment
(define-private (is-valid-comment (comment (string-ascii 200)))
  (let ((trimmed-comment (unwrap-panic (as-max-len? comment u200))))
    (and 
      (> (len trimmed-comment) u0)   ;; At least 1 character
      (< (len trimmed-comment) u201) ;; Max 200 characters
      (is-valid-string (unwrap-panic (as-max-len? trimmed-comment u500)))
    )
  )
)

;; Brand Management Functions

;; Register a new brand
(define-public (register-brand (name (string-ascii 50)))
  (begin
    ;; Validate input
    (asserts! (is-valid-brand-name name) (err err-invalid-input))
    
    (let
      ((brand-data {
        name: name,
        verified: false,
        created-at: stacks-block-height
      }))
      (ok (map-set Brands tx-sender brand-data))
    )
  )
)

;; Verify a brand (owner only)
(define-public (verify-brand (brand-address principal))
  (if (is-eq tx-sender contract-owner)
    (let
      ((brand-data (unwrap! (map-get? Brands brand-address) 
                   (err err-not-brand-owner))))
      (ok (map-set Brands brand-address 
        (merge brand-data {verified: true}))))
    (err err-owner-only))
)

;; Direct Sale Functions

;; List a new product
(define-public (list-product 
    (product-name (string-ascii 100))
    (product-description (string-ascii 500))
    (product-price uint)
  )
  (let
    ((brand (unwrap! (map-get? Brands tx-sender) (err err-not-brand-owner)))
     (product-id (+ (var-get product-counter) u1)))
    
    ;; Validate inputs
    (asserts! (is-valid-product-name product-name) (err err-invalid-input))
    (asserts! (is-valid-description product-description) (err err-invalid-input))
    (asserts! (> product-price u0) (err err-invalid-price))