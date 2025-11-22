;; SocialPass Login Contract
;; Allows users to sign in with social media and interact with dApps
;; Includes gas sponsorship for onboarding

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-already-registered (err u101))
(define-constant err-not-registered (err u102))
(define-constant err-invalid-provider (err u103))
(define-constant err-session-expired (err u104))
(define-constant err-insufficient-gas-budget (err u105))

;; Session duration: 30 days in blocks
(define-constant session-duration u4320)

;; Data Variables
(define-data-var gas-budget uint u1000000)
(define-data-var gas-spent uint u0)

;; Data Maps
(define-map user-profiles
  principal
  {
    social-provider: (string-ascii 20),
    social-id: (string-ascii 100),
    registered-at: uint,
    is-active: bool,
    onboarding-sponsored: bool
  }
)

(define-map user-sessions
  principal
  {
    session-start: uint,
    session-end: uint,
    last-interaction: uint
  }
)

(define-map gas-sponsorships
  principal
  {
    sponsored-amount: uint,
    transactions-sponsored: uint
  }
)

(define-map approved-dapps
  principal
  bool
)

;; Read-only functions

(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

(define-read-only (get-user-session (user principal))
  (ok (map-get? user-sessions user))
)

(define-read-only (is-session-valid (user principal))
  (match (map-get? user-sessions user)
    session (ok (< stacks-block-height (get session-end session)))
    (ok false)
  )
)

(define-read-only (get-gas-sponsorship (user principal))
  (ok (map-get? gas-sponsorships user))
)

(define-read-only (is-dapp-approved (dapp principal))
  (ok (match (map-get? approved-dapps dapp)
    approved-status approved-status
    false
  ))
)

(define-read-only (get-gas-budget-info)
  (ok {
    total-budget: (var-get gas-budget),
    spent: (var-get gas-spent),
    remaining: (- (var-get gas-budget) (var-get gas-spent))
  })
)

;; Public functions

(define-public (register-user (provider (string-ascii 20)) (social-id (string-ascii 100)))
  (begin
    (asserts! (is-none (map-get? user-profiles tx-sender)) err-already-registered)
    
    (asserts! (or 
      (is-eq provider "google")
      (is-eq provider "twitter")
      (is-eq provider "github")
      (is-eq provider "discord")
    ) err-invalid-provider)
    
    (map-set user-profiles tx-sender {
      social-provider: provider,
      social-id: social-id,
      registered-at: stacks-block-height,
      is-active: true,
      onboarding-sponsored: false
    })
    
    (map-set user-sessions tx-sender {
      session-start: stacks-block-height,
      session-end: (+ stacks-block-height session-duration),
      last-interaction: stacks-block-height
    })
    
    (ok true)
  )
)

(define-public (sponsor-onboarding (user principal) (amount uint))
  (let
    (
      (current-spent (var-get gas-spent))
      (budget (var-get gas-budget))
      (user-profile (unwrap! (map-get? user-profiles user) err-not-registered))
    )
    (asserts! (<= (+ current-spent amount) budget) err-insufficient-gas-budget)
    
    (map-set user-profiles user (merge user-profile { onboarding-sponsored: true }))
    
    (match (map-get? gas-sponsorships user)
      existing
        (map-set gas-sponsorships user {
          sponsored-amount: (+ (get sponsored-amount existing) amount),
          transactions-sponsored: (+ (get transactions-sponsored existing) u1)
        })
      (map-set gas-sponsorships user {
        sponsored-amount: amount,
        transactions-sponsored: u1
      })
    )
    
    (var-set gas-spent (+ current-spent amount))
    
    (ok true)
  )
)

(define-public (refresh-session)
  (let
    (
      (user-profile (unwrap! (map-get? user-profiles tx-sender) err-not-registered))
    )
    (asserts! (get is-active user-profile) err-not-registered)
    
    (map-set user-sessions tx-sender {
      session-start: stacks-block-height,
      session-end: (+ stacks-block-height session-duration),
      last-interaction: stacks-block-height
    })
    
    (ok true)
  )
)

(define-public (record-interaction (dapp principal))
  (let
    (
      (current-session (unwrap! (map-get? user-sessions tx-sender) err-not-registered))
      (dapp-status (unwrap! (map-get? approved-dapps dapp) err-invalid-provider))
    )
    (asserts! (< stacks-block-height (get session-end current-session)) err-session-expired)
    (asserts! dapp-status err-invalid-provider)
    
    (map-set user-sessions tx-sender (merge current-session { last-interaction: stacks-block-height }))
    
    (ok true)
  )
)

;; Admin functions

(define-public (approve-dapp (dapp principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set approved-dapps dapp true)
    (ok true)
  )
)

(define-public (revoke-dapp (dapp principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set approved-dapps dapp false)
    (ok true)
  )
)

(define-public (update-gas-budget (new-budget uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set gas-budget new-budget)
    (ok true)
  )
)

(define-public (deactivate-user (user principal))
  (let
    (
      (user-profile (unwrap! (map-get? user-profiles user) err-not-registered))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set user-profiles user (merge user-profile { is-active: false }))
    (ok true)
  )
)