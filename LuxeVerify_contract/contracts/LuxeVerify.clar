;; title: LuxeVerify
;; version: 1.0.0
;; summary: NFT-based authenticity and provenance verification for luxury assets
;; description: Mints unique non-fungible tokens (NFTs) tied to luxury assets,
;; serving as an immutable, on-chain certificate of authenticity and provenance.

;; traits
;; Define NFT trait locally
(define-trait nft-trait
  (
    (get-last-token-id () (response uint uint))
    (get-token-uri (uint) (response (optional (string-ascii 256)) uint))
    (get-owner (uint) (response (optional principal) uint))
    (transfer (uint principal principal) (response bool uint))
  )
)

;; token definitions
(define-non-fungible-token luxe-asset uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-asset (err u105))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Maps token ID to asset metadata URI
(define-map token-uris uint (string-ascii 256))

;; Maps token ID to luxury asset details
(define-map asset-details
  uint
  {
    asset-type: (string-ascii 50),
    brand: (string-ascii 50),
    serial-number: (string-ascii 100),
    manufacture-date: uint,
    certified-by: principal,
    certification-date: uint
  }
)

;; Maps token ID to provenance history (transfer count)
(define-map provenance-history uint uint)

;; Authorized certifiers who can mint NFTs
(define-map authorized-certifiers principal bool)

;; public functions

;; Initialize the contract owner as an authorized certifier
(map-set authorized-certifiers contract-owner true)

;; Add or remove authorized certifiers (only contract owner)
(define-public (set-authorized-certifier (certifier principal) (authorized bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-certifiers certifier authorized))
  )
)

;; Mint a new luxury asset NFT with authentication details
(define-public (mint-asset
  (recipient principal)
  (asset-type (string-ascii 50))
  (brand (string-ascii 50))
  (serial-number (string-ascii 100))
  (manufacture-date uint)
  (metadata-uri (string-ascii 256))
)
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (is-authorized (default-to false (map-get? authorized-certifiers tx-sender)))
    )
    ;; Verify caller is an authorized certifier
    (asserts! is-authorized err-unauthorized)

    ;; Mint the NFT
    (try! (nft-mint? luxe-asset token-id recipient))

    ;; Store asset details
    (map-set asset-details token-id {
      asset-type: asset-type,
      brand: brand,
      serial-number: serial-number,
      manufacture-date: manufacture-date,
      certified-by: tx-sender,
      certification-date: stacks-block-height
    })

    ;; Store metadata URI
    (map-set token-uris token-id metadata-uri)

    ;; Initialize provenance history
    (map-set provenance-history token-id u0)

    ;; Update last token ID
    (var-set last-token-id token-id)

    (ok token-id)
  )
)

;; Transfer NFT and update provenance history
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (try! (nft-transfer? luxe-asset token-id sender recipient))

    ;; Update provenance history
    (match (map-get? provenance-history token-id)
      transfer-count (map-set provenance-history token-id (+ transfer-count u1))
      (map-set provenance-history token-id u1)
    )

    (ok true)
  )
)

;; Update metadata URI (only token owner)
(define-public (set-token-uri (token-id uint) (new-uri (string-ascii 256)))
  (let
    (
      (owner (unwrap! (nft-get-owner? luxe-asset token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (ok (map-set token-uris token-id new-uri))
  )
)

;; Burn an NFT (only token owner)
(define-public (burn (token-id uint))
  (let
    (
      (owner (unwrap! (nft-get-owner? luxe-asset token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender owner) err-not-token-owner)
    (try! (nft-burn? luxe-asset token-id owner))
    (ok true)
  )
)

;; read only functions

;; Get the last minted token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Get token URI
(define-read-only (get-token-uri (token-id uint))
  (ok (map-get? token-uris token-id))
)

;; Get asset details
(define-read-only (get-asset-details (token-id uint))
  (ok (map-get? asset-details token-id))
)

;; Get provenance history (transfer count)
(define-read-only (get-provenance-history (token-id uint))
  (ok (map-get? provenance-history token-id))
)

;; Check if an address is an authorized certifier
(define-read-only (is-authorized-certifier (address principal))
  (ok (default-to false (map-get? authorized-certifiers address)))
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? luxe-asset token-id))
)
