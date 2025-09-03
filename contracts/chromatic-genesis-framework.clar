;; Chromatic Genesis Framework

;; ------------------------------------------------------------
;; System Error Response Definitions
;; ------------------------------------------------------------
(define-constant RESONANCE-LENGTH-VIOLATION (err u304))
(define-constant UNAUTHORIZED-ENTITY (err u305))
(define-constant ACCESS-DENIAL-ERROR (err u306))
(define-constant NEXUS-ADMIN-REQUIRED (err u307))
(define-constant FORBIDDEN-TRANSACTION (err u308))
(define-constant TOKEN-NOT-FOUND (err u301))
(define-constant DUPLICATE-TOKEN-ERROR (err u302))
(define-constant IDENTIFIER-FORMAT-ERROR (err u303))

;; ------------------------------------------------------------
;; Administrative and System Configuration
;; ------------------------------------------------------------
(define-constant NEXUS-SUPREME-CONTROLLER tx-sender)

;; ------------------------------------------------------------
;; Registry Counter Variables
;; ------------------------------------------------------------
(define-data-var harmonic-token-count uint u0)
(define-data-var cluster-formation-count uint u0)

;; ------------------------------------------------------------
;; Token Information Storage Framework
;; ------------------------------------------------------------

;; Primary harmonic token registry with comprehensive metadata
(define-map harmonic-token-vault
    {token-index: uint}
    {
        token-label: (string-ascii 64),
        creator-signature: (string-ascii 32),
        ownership-principal: principal,
        duration-ticks: uint,
        genesis-block: uint,
        classification-tag: (string-ascii 32),
        metadata-attributes: (list 8 (string-ascii 24))
    }
)

;; Access control matrix for token permissions
(define-map permission-matrix
    {token-reference: uint, accessor-principal: principal}
    {authorized-access: bool}
)

;; Curator's personal vault organization system
(define-map curator-vault-indices
    {vault-owner: principal}
    {current-vault-index: uint}
)

;; Personal vault structure definitions
(define-map personal-harmonic-vaults
    {vault-curator: principal, vault-index: uint}
    {
        vault-designation: (string-ascii 64),
        vault-synopsis: (string-ascii 128),
        establishment-block: uint,
        last-modification-block: uint,
        contained-tokens: uint,
        public-visibility: bool
    }
)

;; Vault token association tracking
(define-map vault-token-associations
    {vault-curator: principal, vault-index: uint, token-reference: uint}
    {
        association-block: uint,
        ordering-position: uint
    }
)

;; Historical permission tracking system
(define-map authorization-chronicles
    {token-reference: uint, permission-grantor: principal, permission-recipient: principal}
    {
        authorization-block: uint,
        revocation-block: uint,
        current-validity: bool
    }
)

;; Token evaluation and feedback framework
(define-map token-evaluation-records
    {token-reference: uint, evaluator-principal: principal}
    {
        evaluation-rating: uint,
        evaluation-notes: (optional (string-ascii 256)),
        latest-update-block: uint,
        original-evaluation-block: uint
    }
)

;; Aggregated evaluation metrics
(define-map evaluation-metrics-cache
    {token-reference: uint}
    {
        total-evaluations: uint,
        most-recent-evaluation-block: uint
    }
)

;; ------------------------------------------------------------
;; Cluster Formation Data Structures
;; ------------------------------------------------------------

;; Harmonic cluster registry with thematic groupings
(define-map thematic-cluster-registry
    {cluster-reference: uint}
    {
        cluster-designation: (string-ascii 64),
        cluster-narrative: (string-ascii 256),
        architect-principal: principal,
        thematic-classification: (string-ascii 32),
        genesis-timestamp: uint,
        latest-modification: uint,
        integrated-tokens: uint,
        collaboration-mode: bool
    }
)

;; Cluster participation tracking
(define-map cluster-participant-registry
    {cluster-reference: uint, participant-principal: principal}
    {
        participation-status: bool,
        enrollment-timestamp: uint,
        architect-privileges: bool
    }
)

;; Token integration within clusters
(define-map cluster-token-integrations
    {cluster-reference: uint, token-reference: uint}
    {
        integration-agent: principal,
        integration-timestamp: uint
    }
)

;; ------------------------------------------------------------
;; Internal Validation and Utility Functions
;; ------------------------------------------------------------

;; Confirms token existence in registry
(define-private (verify-token-existence (token-ref uint))
    (is-some (map-get? harmonic-token-vault {token-index: token-ref}))
)

;; Validates ownership privileges for specified token
(define-private (confirm-ownership-authority (token-ref uint) (entity principal))
    (match (map-get? harmonic-token-vault {token-index: token-ref})
        token-metadata (is-eq (get ownership-principal token-metadata) entity)
        false
    )
)

;; Extracts duration value from token registry
(define-private (extract-token-duration (token-ref uint))
    (default-to u0 
        (get duration-ticks 
            (map-get? harmonic-token-vault {token-index: token-ref})
        )
    )
)

;; Validates individual metadata attribute format
(define-private (validate-metadata-attribute (attribute (string-ascii 24)))
    (and 
        (> (len attribute) u0)
        (< (len attribute) u25)
    )
)

;; Validates complete metadata attribute collection
(define-private (validate-metadata-collection (attributes (list 8 (string-ascii 24))))
    (and
        (> (len attributes) u0)
        (<= (len attributes) u8)
        (is-eq (len (filter validate-metadata-attribute attributes)) (len attributes))
    )
)

;; Retrieves current vault index for curator
(define-private (fetch-current-vault-index (curator-entity principal))
    (get current-vault-index (default-to {current-vault-index: u0} 
        (map-get? curator-vault-indices {vault-owner: curator-entity})))
)

;; Processes token reference for batch operations
(define-private (process-token-reference (token-ref uint))
    {token-reference: token-ref}
)

;; Integrates token into cluster during batch processing
(define-private (execute-cluster-token-integration (token-data {token-reference: uint}))
    (let
        ((token-ref (get token-reference token-data)))
        (and 
            (verify-token-existence token-ref)
            (map-insert cluster-token-integrations
                {cluster-reference: (var-get cluster-formation-count), token-reference: token-ref}
                {
                    integration-agent: tx-sender,
                    integration-timestamp: block-height
                }
            )
        )
    )
)

;; ------------------------------------------------------------
;; Core Token Management Operations
;; ------------------------------------------------------------

;; Establishes new harmonic token in system registry
(define-public (establish-harmonic-token 
        (token-label (string-ascii 64))
        (creator-signature (string-ascii 32))
        (duration-ticks uint)
        (classification-tag (string-ascii 32))
        (metadata-attributes (list 8 (string-ascii 24)))
    )
    (let
        ((next-token-index (+ (var-get harmonic-token-count) u1)))

        ;; Parameter validation framework
        (asserts! (and (> (len token-label) u0) (< (len token-label) u65)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (and (> (len creator-signature) u0) (< (len creator-signature) u33)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (and (> duration-ticks u0) (< duration-ticks u10000)) RESONANCE-LENGTH-VIOLATION)
        (asserts! (and (> (len classification-tag) u0) (< (len classification-tag) u33)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (validate-metadata-collection metadata-attributes) IDENTIFIER-FORMAT-ERROR)

        ;; Token registration in primary vault
        (map-insert harmonic-token-vault
            {token-index: next-token-index}
            {
                token-label: token-label,
                creator-signature: creator-signature,
                ownership-principal: tx-sender,
                duration-ticks: duration-ticks,
                genesis-block: block-height,
                classification-tag: classification-tag,
                metadata-attributes: metadata-attributes
            }
        )

        ;; Initialize creator access permissions
        (map-insert permission-matrix
            {token-reference: next-token-index, accessor-principal: tx-sender}
            {authorized-access: true}
        )

        ;; Update global token counter
        (var-set harmonic-token-count next-token-index)
        (ok next-token-index)
    )
)

;; Removes token from active registry
(define-public (dissolve-harmonic-token (token-ref uint))
    (let
        ((token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND)))

        ;; Authorization validation
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (is-eq (get ownership-principal token-metadata) tx-sender) UNAUTHORIZED-ENTITY)

        ;; Execute token dissolution
        (map-delete harmonic-token-vault {token-index: token-ref})
        (map-delete permission-matrix {token-reference: token-ref, accessor-principal: tx-sender})
        (ok true)
    )
)

;; Transfers ownership authority to new principal
(define-public (execute-ownership-transfer (token-ref uint) (successor-principal principal))
    (let
        ((token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND)))

        ;; Ownership verification
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (is-eq (get ownership-principal token-metadata) tx-sender) UNAUTHORIZED-ENTITY)

        ;; Execute ownership modification
        (map-set harmonic-token-vault
            {token-index: token-ref}
            (merge token-metadata {ownership-principal: successor-principal})
        )
        (ok true)
    )
)

;; ------------------------------------------------------------
;; Token Metadata Management Operations
;; ------------------------------------------------------------

;; Modifies existing token metadata and properties
(define-public (revise-token-properties 
        (token-ref uint) 
        (updated-label (string-ascii 64)) 
        (updated-duration uint) 
        (updated-classification (string-ascii 32)) 
        (updated-attributes (list 8 (string-ascii 24)))
    )
    (let
        ((token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND)))

        ;; Authorization and format validation
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (is-eq (get ownership-principal token-metadata) tx-sender) UNAUTHORIZED-ENTITY)
        (asserts! (and (> (len updated-label) u0) (< (len updated-label) u65)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (and (> updated-duration u0) (< updated-duration u10000)) RESONANCE-LENGTH-VIOLATION)
        (asserts! (and (> (len updated-classification) u0) (< (len updated-classification) u33)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (validate-metadata-collection updated-attributes) IDENTIFIER-FORMAT-ERROR)

        ;; Apply metadata modifications
        (map-set harmonic-token-vault
            {token-index: token-ref}
            (merge token-metadata {
                token-label: updated-label,
                duration-ticks: updated-duration,
                classification-tag: updated-classification,
                metadata-attributes: updated-attributes
            })
        )
        (ok true)
    )
)

;; ------------------------------------------------------------
;; Access Permission Management System
;; ------------------------------------------------------------

;; Establishes access authorization for specified entity
(define-public (authorize-token-access 
        (token-ref uint)
        (beneficiary-principal principal)
    )
    (let
        ((token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND)))

        ;; Permission validation framework
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (is-eq (get ownership-principal token-metadata) tx-sender) UNAUTHORIZED-ENTITY)
        (asserts! (not (is-eq tx-sender beneficiary-principal)) IDENTIFIER-FORMAT-ERROR)

        ;; Duplicate authorization check
        (asserts! (is-none (map-get? permission-matrix {token-reference: token-ref, accessor-principal: beneficiary-principal})) 
                 DUPLICATE-TOKEN-ERROR)

        ;; Execute authorization establishment
        (map-insert permission-matrix
            {token-reference: token-ref, accessor-principal: beneficiary-principal}
            {authorized-access: true}
        )

        ;; Chronicle authorization event
        (map-insert authorization-chronicles
            {token-reference: token-ref, permission-grantor: tx-sender, permission-recipient: beneficiary-principal}
            {
                authorization-block: block-height,
                revocation-block: u0,
                current-validity: true
            }
        )

        (ok true)
    )
)

;; Withdraws previously granted access authorization
(define-public (withdraw-token-authorization 
        (token-ref uint)
        (target-principal principal)
    )
    (let
        ((token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND))
         (authorization-record (unwrap! (map-get? authorization-chronicles {token-reference: token-ref, permission-grantor: tx-sender, permission-recipient: target-principal}) TOKEN-NOT-FOUND)))

        ;; Authority and validity verification
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (is-eq (get ownership-principal token-metadata) tx-sender) UNAUTHORIZED-ENTITY)
        (asserts! (get current-validity authorization-record) ACCESS-DENIAL-ERROR)

        (ok true)
    )
)

;; ------------------------------------------------------------
;; Personal Vault Organization Framework
;; ------------------------------------------------------------

;; Integrates token into personal vault collection
(define-public (integrate-vault-token 
        (vault-index uint)
        (token-ref uint)
    )
    (let
        ((vault-metadata (unwrap! (map-get? personal-harmonic-vaults {vault-curator: tx-sender, vault-index: vault-index}) TOKEN-NOT-FOUND))
         (token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND))
         (accessor-permissions (default-to {authorized-access: false} (map-get? permission-matrix {token-reference: token-ref, accessor-principal: tx-sender}))))

        ;; Existence and permission validation
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (or 
                    (is-eq (get ownership-principal token-metadata) tx-sender)
                    (get authorized-access accessor-permissions)
                  ) 
                ACCESS-DENIAL-ERROR)

        ;; Duplicate integration prevention
        (asserts! (is-none (map-get? vault-token-associations {vault-curator: tx-sender, vault-index: vault-index, token-reference: token-ref})) 
                 DUPLICATE-TOKEN-ERROR)

        (ok true)
    )
)

;; ------------------------------------------------------------
;; Evaluation and Feedback Management
;; ------------------------------------------------------------

;; Records evaluation feedback for harmonic token
(define-public (register-token-evaluation 
        (token-ref uint)
        (evaluation-rating uint)
        (evaluation-notes (optional (string-ascii 256)))
    )
    (let
        ((token-metadata (unwrap! (map-get? harmonic-token-vault {token-index: token-ref}) TOKEN-NOT-FOUND))
         (accessor-permissions (default-to {authorized-access: false} (map-get? permission-matrix {token-reference: token-ref, accessor-principal: tx-sender})))
         (previous-evaluation (map-get? token-evaluation-records {token-reference: token-ref, evaluator-principal: tx-sender})))

        ;; Access and parameter validation
        (asserts! (verify-token-existence token-ref) TOKEN-NOT-FOUND)
        (asserts! (or 
                    (is-eq (get ownership-principal token-metadata) tx-sender)
                    (get authorized-access accessor-permissions)
                  ) 
                ACCESS-DENIAL-ERROR)
        (asserts! (and (>= evaluation-rating u1) (<= evaluation-rating u5)) IDENTIFIER-FORMAT-ERROR)

        ;; Commentary length validation when provided
        (if (is-some evaluation-notes)
            (asserts! (and 
                        (> (len (default-to "" evaluation-notes)) u0) 
                        (< (len (default-to "" evaluation-notes)) u257)
                      ) 
                    IDENTIFIER-FORMAT-ERROR)
            true
        )

        ;; Process evaluation record update or creation
        (if (is-some previous-evaluation)
            ;; Modify existing evaluation
            (map-set token-evaluation-records
                {token-reference: token-ref, evaluator-principal: tx-sender}
                {
                    evaluation-rating: evaluation-rating,
                    evaluation-notes: evaluation-notes,
                    latest-update-block: block-height,
                    original-evaluation-block: (get original-evaluation-block (unwrap! previous-evaluation TOKEN-NOT-FOUND))
                }
            )
            ;; Establish new evaluation
            (map-insert token-evaluation-records
                {token-reference: token-ref, evaluator-principal: tx-sender}
                {
                    evaluation-rating: evaluation-rating,
                    evaluation-notes: evaluation-notes,
                    latest-update-block: block-height,
                    original-evaluation-block: block-height
                }
            )
        )

        ;; Update aggregated evaluation metrics
        (match (map-get? evaluation-metrics-cache {token-reference: token-ref})
            current-metrics (map-set evaluation-metrics-cache
                {token-reference: token-ref}
                (merge current-metrics {
                    total-evaluations: (if (is-some previous-evaluation) 
                                      (get total-evaluations current-metrics) 
                                      (+ (get total-evaluations current-metrics) u1)),
                    most-recent-evaluation-block: block-height
                })
            )
            (map-insert evaluation-metrics-cache
                {token-reference: token-ref}
                {
                    total-evaluations: u1,
                    most-recent-evaluation-block: block-height
                }
            )
        )

        (ok true)
    )
)

;; ------------------------------------------------------------
;; Thematic Cluster Construction Operations
;; ------------------------------------------------------------

;; Constructs new thematic cluster with initial token integration
(define-public (construct-thematic-cluster
        (cluster-designation (string-ascii 64))
        (cluster-narrative (string-ascii 256))
        (thematic-classification (string-ascii 32))
        (founding-tokens (list 20 uint))
        (collaboration-mode bool)
    )
    (let
        ((next-cluster-reference (+ (var-get cluster-formation-count) u1))
         (validated-tokens (filter verify-token-existence founding-tokens)))

        ;; Input parameter validation
        (asserts! (and (> (len cluster-designation) u0) (< (len cluster-designation) u65)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (and (> (len cluster-narrative) u0) (< (len cluster-narrative) u257)) IDENTIFIER-FORMAT-ERROR)
        (asserts! (and (> (len thematic-classification) u0) (< (len thematic-classification) u33)) IDENTIFIER-FORMAT-ERROR)

        ;; Establish architect as primary cluster participant
        (map-insert cluster-participant-registry
            {cluster-reference: next-cluster-reference, participant-principal: tx-sender}
            {
                participation-status: true,
                enrollment-timestamp: block-height,
                architect-privileges: true
            }
        )

        ;; Execute batch token integration
        (map execute-cluster-token-integration (map process-token-reference validated-tokens))

        ;; Update cluster formation counter
        (var-set cluster-formation-count next-cluster-reference)

        (ok next-cluster-reference)
    )
)

