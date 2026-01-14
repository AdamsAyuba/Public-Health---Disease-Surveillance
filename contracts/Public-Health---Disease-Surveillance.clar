(define-constant CONTRACT_OWNER tx-sender)

(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_DATA (err u101))
(define-constant ERR_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_EXISTS (err u103))
(define-constant ERR_ORACLE_ACCESS_DENIED (err u104))

(define-data-var next-case-id uint u1)
(define-data-var next-vaccination-id uint u1)
(define-data-var next-alert-id uint u1)
(define-data-var oracle-threshold uint u3)

(define-data-var next-outbreak-id uint u1)

(define-map verified-reporters principal bool)
(define-map disease-cases uint {
    reporter-hash: (buff 32),
    disease: (string-ascii 50),
    location: (string-ascii 100),
    severity: uint,
    reported-at: uint,
    verified: bool
})

(define-map vaccination-records uint {
    patient-hash: (buff 32),
    vaccine: (string-ascii 50),
    batch-number: (string-ascii 50),
    administered-at: uint,
    administered-by: (string-ascii 100),
    dose-number: uint
})

(define-map early-warnings uint {
    disease: (string-ascii 50),
    location: (string-ascii 100),
    alert-level: uint,
    case-count: uint,
    triggered-at: uint,
    active: bool
})

(define-map location-case-counts (string-ascii 100) uint)
(define-map disease-totals (string-ascii 50) uint)
(define-map oracle-permissions principal bool)

(define-map verified-disease-totals (string-ascii 50) uint)

(define-map outbreak-declarations uint { disease: (string-ascii 50), location: (string-ascii 100), declared-at: uint, declared-by: principal, active: bool })

(define-map case-contacts uint (list 10 (buff 32)))

(define-map recalled-batches (string-ascii 50) bool)

(define-public (add-verified-reporter (reporter principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set verified-reporters reporter true)
        (ok true)
    )
)

(define-public (remove-verified-reporter (reporter principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete verified-reporters reporter)
        (ok true)
    )
)

(define-public (grant-oracle-permission (oracle principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set oracle-permissions oracle true)
        (ok true)
    )
)

(define-public (revoke-oracle-permission (oracle principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-delete oracle-permissions oracle)
        (ok true)
    )
)

(define-public (report-disease-case (reporter-hash (buff 32)) (disease (string-ascii 50)) (location (string-ascii 100)) (severity uint))
    (let
        (
            (case-id (var-get next-case-id))
            (current-count (default-to u0 (map-get? location-case-counts location)))
            (disease-count (default-to u0 (map-get? disease-totals disease)))
        )
        (asserts! (> (len disease) u0) ERR_INVALID_DATA)
        (asserts! (> (len location) u0) ERR_INVALID_DATA)
        (asserts! (and (>= severity u1) (<= severity u5)) ERR_INVALID_DATA)
        
        (map-set disease-cases case-id {
            reporter-hash: reporter-hash,
            disease: disease,
            location: location,
            severity: severity,
            reported-at: stacks-block-height,
            verified: (default-to false (map-get? verified-reporters tx-sender))
        })
        
        (map-set location-case-counts location (+ current-count u1))
        (map-set disease-totals disease (+ disease-count u1))
        (var-set next-case-id (+ case-id u1))
        
        (if (>= (+ current-count u1) (var-get oracle-threshold))
            (trigger-early-warning disease location (+ current-count u1))
            (ok case-id)
        )
    )
)

(define-public (record-vaccination (patient-hash (buff 32)) (vaccine (string-ascii 50)) (batch-number (string-ascii 50)) (administered-by (string-ascii 100)) (dose-number uint))
    (let
        (
            (vaccination-id (var-get next-vaccination-id))
        )
        (asserts! (> (len vaccine) u0) ERR_INVALID_DATA)
        (asserts! (> (len batch-number) u0) ERR_INVALID_DATA)
        (asserts! (> (len administered-by) u0) ERR_INVALID_DATA)
        (asserts! (> dose-number u0) ERR_INVALID_DATA)
        
        (map-set vaccination-records vaccination-id {
            patient-hash: patient-hash,
            vaccine: vaccine,
            batch-number: batch-number,
            administered-at: stacks-block-height,
            administered-by: administered-by,
            dose-number: dose-number
        })
        
        (var-set next-vaccination-id (+ vaccination-id u1))
        (ok vaccination-id)
    )
)

(define-private (trigger-early-warning (disease (string-ascii 50)) (location (string-ascii 100)) (case-count uint))
    (let
        (
            (alert-id (var-get next-alert-id))
            (alert-level (calculate-alert-level case-count))
        )
        (map-set early-warnings alert-id {
            disease: disease,
            location: location,
            alert-level: alert-level,
            case-count: case-count,
            triggered-at: stacks-block-height,
            active: true
        })
        
        (var-set next-alert-id (+ alert-id u1))
        (ok alert-id)
    )
)

(define-public (oracle-trigger-warning (disease (string-ascii 50)) (location (string-ascii 100)) (case-count uint))
    (begin
        (asserts! (default-to false (map-get? oracle-permissions tx-sender)) ERR_ORACLE_ACCESS_DENIED)
        (trigger-early-warning disease location case-count)
    )
)

(define-public (deactivate-warning (alert-id uint))
    (begin
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (default-to false (map-get? oracle-permissions tx-sender))) ERR_UNAUTHORIZED)
        (match (map-get? early-warnings alert-id)
            warning (begin
                (map-set early-warnings alert-id (merge warning { active: false }))
                (ok true)
            )
            ERR_NOT_FOUND
        )
    )
)

(define-public (verify-case (case-id uint))
    (begin
        (asserts! (default-to false (map-get? verified-reporters tx-sender)) ERR_UNAUTHORIZED)
        (match (map-get? disease-cases case-id)
            case-data (begin
                (map-set disease-cases case-id (merge case-data { verified: true }))
                (let
                    (
                        (disease (get disease case-data))
                        (current-verified (default-to u0 (map-get? verified-disease-totals disease)))
                    )
                    (map-set verified-disease-totals disease (+ current-verified u1))
                )
                (ok true)
            )
            ERR_NOT_FOUND
        )
    )
)

(define-public (update-oracle-threshold (new-threshold uint))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> new-threshold u0) ERR_INVALID_DATA)
        (var-set oracle-threshold new-threshold)
        (ok true)
    )
)

(define-public (declare-outbreak (disease (string-ascii 50)) (location (string-ascii 100)))
    (let
        (
            (outbreak-id (var-get next-outbreak-id))
        )
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (default-to false (map-get? oracle-permissions tx-sender))) ERR_UNAUTHORIZED)
        (asserts! (> (len disease) u0) ERR_INVALID_DATA)
        (asserts! (> (len location) u0) ERR_INVALID_DATA)
        (map-set outbreak-declarations outbreak-id {
            disease: disease,
            location: location,
            declared-at: stacks-block-height,
            declared-by: tx-sender,
            active: true
        })
        (var-set next-outbreak-id (+ outbreak-id u1))
        (ok outbreak-id)
    )
)

(define-public (add-case-contacts (case-id uint) (contacts (list 10 (buff 32))))
    (begin
        (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (default-to false (map-get? verified-reporters tx-sender))) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? disease-cases case-id)) ERR_NOT_FOUND)
        (map-set case-contacts case-id contacts)
        (ok true)
    )
)

(define-public (recall-vaccine-batch (batch-number (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (> (len batch-number) u0) ERR_INVALID_DATA)
        (map-set recalled-batches batch-number true)
        (ok true)
    )
)

(define-private (calculate-alert-level (case-count uint))
    (if (>= case-count u10)
        u3
        (if (>= case-count u5)
            u2
            u1
        )
    )
)

(define-read-only (get-case (case-id uint))
    (map-get? disease-cases case-id)
)

(define-read-only (get-vaccination-record (vaccination-id uint))
    (map-get? vaccination-records vaccination-id)
)

(define-read-only (get-early-warning (alert-id uint))
    (map-get? early-warnings alert-id)
)

(define-read-only (get-location-case-count (location (string-ascii 100)))
    (default-to u0 (map-get? location-case-counts location))
)

(define-read-only (get-disease-total (disease (string-ascii 50)))
    (default-to u0 (map-get? disease-totals disease))
)

(define-read-only (get-oracle-threshold)
    (var-get oracle-threshold)
)

(define-read-only (is-verified-reporter (reporter principal))
    (default-to false (map-get? verified-reporters reporter))
)

(define-read-only (has-oracle-permission (oracle principal))
    (default-to false (map-get? oracle-permissions oracle))
)

(define-read-only (get-next-case-id)
    (var-get next-case-id)
)

(define-read-only (get-next-vaccination-id)
    (var-get next-vaccination-id)
)

(define-read-only (get-next-alert-id)
    (var-get next-alert-id)
)

(define-read-only (get-verified-disease-total (disease (string-ascii 50)))
    (default-to u0 (map-get? verified-disease-totals disease))
)

(define-read-only (get-outbreak (outbreak-id uint))
    (map-get? outbreak-declarations outbreak-id)
)

(define-read-only (get-next-outbreak-id)
    (var-get next-outbreak-id)
)

(define-read-only (get-case-contacts (case-id uint))
    (map-get? case-contacts case-id)
)

(define-read-only (is-batch-recalled (batch-number (string-ascii 50)))
    (default-to false (map-get? recalled-batches batch-number))
)
