;; title: platform-reward-token
;; version: 1.0.0
;; summary: Fungible token system with operator-delegated transfers and controlled minting
;; description: A platform reward token implementation featuring native fungible token capabilities,
;;              operator-based delegation for authorized transfers, owner-controlled minting, and
;;              comprehensive balance tracking. Designed for reward distribution systems requiring
;;              flexible token management and third-party transfer authorization.

(define-fungible-token reward-token)

(define-constant contract-owner tx-sender)
(define-constant token-name "Platform Reward Token")
(define-constant token-symbol "PRT")
(define-constant token-decimals u6)

(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INVALID-RECIPIENT (err u102))
(define-constant ERR-INVALID-AMOUNT (err u103))
(define-constant ERR-INVALID-OPERATOR (err u104))

(define-data-var total-minted-supply uint u0)

(define-map user-balances principal uint)
(define-map approved-operators {owner: principal, operator: principal} bool)

;; @desc Retrieves the current token balance for a specified account
;; @param account: principal address to query
;; @return uint: token balance amount
(define-read-only (get-balance (account principal))
    (default-to u0 (map-get? user-balances account))
)

;; @desc Returns the total circulating supply of tokens
;; @return uint: total supply amount
(define-read-only (get-total-supply)
    (var-get total-minted-supply)
)

;; @desc Verifies if an operator has approval to act on behalf of an owner
;; @param operator: principal to verify authorization for
;; @param owner: principal who granted potential authorization
;; @return bool: true if operator is approved
(define-read-only (is-approved-operator (operator principal) (owner principal))
    (default-to false (map-get? approved-operators {owner: owner, operator: operator}))
)

;; @desc Returns the token name
;; @return string-ascii: name of the token
(define-read-only (get-name)
    token-name
)

;; @desc Returns the token symbol
;; @return string-ascii: ticker symbol
(define-read-only (get-symbol)
    token-symbol
)

;; @desc Returns the number of decimal places for token amounts
;; @return uint: decimal precision
(define-read-only (get-decimals)
    token-decimals
)

;; @desc Validates that a recipient address is not the contract itself
;; @param recipient: principal to validate
;; @return bool: true if recipient is valid
(define-private (is-valid-recipient (recipient principal))
    (not (is-eq recipient (as-contract tx-sender)))
)

;; @desc Validates that an operator address is not the owner or contract
;; @param operator: principal to validate
;; @param owner: principal of the token owner
;; @return bool: true if operator is valid
(define-private (is-valid-operator (operator principal) (owner principal))
    (and 
        (not (is-eq operator owner))
        (not (is-eq operator (as-contract tx-sender)))
    )
)

;; @desc Creates new tokens and allocates them to a specified recipient (owner only)
;; @param token-amount: quantity of tokens to create
;; @param recipient-address: principal to receive newly minted tokens
;; @return (response bool uint): success boolean or error code
(define-public (mint (token-amount uint) (recipient-address principal))
    (let
        (
            (validated-recipient recipient-address)
            (current-balance (get-balance validated-recipient))
        )
        (asserts! (is-eq tx-sender contract-owner) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> token-amount u0) ERR-INVALID-AMOUNT)
        (asserts! (is-valid-recipient validated-recipient) ERR-INVALID-RECIPIENT)
        (map-set user-balances 
                 validated-recipient 
                 (+ current-balance token-amount))
        (var-set total-minted-supply (+ (var-get total-minted-supply) token-amount))
        (ok true)
    )
)

;; @desc Transfers tokens from sender's balance to recipient
;; @param token-amount: quantity of tokens to send
;; @param recipient-address: principal to receive the tokens
;; @return (response bool uint): success boolean or error code
(define-public (transfer (token-amount uint) (recipient-address principal))
    (let
        (
            (sender-balance (get-balance tx-sender))
            (validated-recipient recipient-address)
            (recipient-balance (get-balance validated-recipient))
        )
        (asserts! (> token-amount u0) ERR-INVALID-AMOUNT)
        (asserts! (is-valid-recipient validated-recipient) ERR-INVALID-RECIPIENT)
        (asserts! (>= sender-balance token-amount) ERR-INSUFFICIENT-BALANCE)
        (map-set user-balances 
                 tx-sender 
                 (- sender-balance token-amount))
        (map-set user-balances 
                 validated-recipient 
                 (+ recipient-balance token-amount))
        (ok true)
    )
)

;; @desc Grants operator permission to transfer tokens on behalf of the sender
;; @param operator-address: principal to authorize
;; @return (response bool uint): success boolean or error code
(define-public (approve-operator (operator-address principal))
    (let
        (
            (validated-operator operator-address)
        )
        (asserts! (is-valid-operator validated-operator tx-sender) ERR-INVALID-OPERATOR)
        (map-set approved-operators 
                 {owner: tx-sender, operator: validated-operator}
                 true)
        (ok true)
    )
)

;; @desc Removes operator permission to transfer tokens on behalf of the sender
;; @param operator-address: principal to deauthorize
;; @return (response bool uint): success boolean or error code
(define-public (revoke-operator (operator-address principal))
    (let
        (
            (validated-operator operator-address)
        )
        (asserts! (is-valid-operator validated-operator tx-sender) ERR-INVALID-OPERATOR)
        (map-set approved-operators 
                 {owner: tx-sender, operator: validated-operator}
                 false)
        (ok true)
    )
)

;; @desc Executes token transfer from owner to recipient via approved operator
;; @param token-amount: quantity of tokens to transfer
;; @param owner-address: principal whose tokens are being transferred
;; @param recipient-address: principal receiving the tokens
;; @return (response bool uint): success boolean or error code
(define-public (transfer-from (token-amount uint) (owner-address principal) (recipient-address principal))
    (let
        (
            (owner-balance (get-balance owner-address))
            (validated-recipient recipient-address)
            (recipient-balance (get-balance validated-recipient))
        )
        (asserts! (is-approved-operator tx-sender owner-address) ERR-UNAUTHORIZED-ACCESS)
        (asserts! (> token-amount u0) ERR-INVALID-AMOUNT)
        (asserts! (is-valid-recipient validated-recipient) ERR-INVALID-RECIPIENT)
        (asserts! (>= owner-balance token-amount) ERR-INSUFFICIENT-BALANCE)
        (map-set user-balances 
                 owner-address 
                 (- owner-balance token-amount))
        (map-set user-balances 
                 validated-recipient 
                 (+ recipient-balance token-amount))
        (ok true)
    )
)

;; @desc Validates whether a sender can execute a transfer of specified amount
;; @param sender-address: principal initiating the transfer
;; @param token-amount: quantity of tokens to validate
;; @return bool: true if transfer is valid
(define-private (can-transfer (sender-address principal) (token-amount uint))
    (and
        (> token-amount u0)
        (>= (get-balance sender-address) token-amount)
    )
)