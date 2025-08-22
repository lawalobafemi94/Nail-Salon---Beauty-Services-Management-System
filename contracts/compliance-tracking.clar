;; Compliance Tracking Contract
;; Manages health and safety compliance documentation and monitoring

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-RECORD-NOT-FOUND (err u301))
(define-constant ERR-INVALID-DATE (err u302))
(define-constant ERR-EXPIRED-COMPLIANCE (err u303))
(define-constant ERR-INVALID-TYPE (err u304))
(define-constant ERR-RECORD-EXISTS (err u305))

;; Compliance Types
(define-constant TYPE-HEALTH-CERTIFICATE u1)
(define-constant TYPE-SAFETY-TRAINING u2)
(define-constant TYPE-EQUIPMENT-CERTIFICATION u3)
(define-constant TYPE-SANITATION-PROTOCOL u4)
(define-constant TYPE-BUSINESS-LICENSE u5)
(define-constant TYPE-INSURANCE u6)

;; Compliance Status
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-EXPIRED u2)
(define-constant STATUS-PENDING u3)
(define-constant STATUS-SUSPENDED u4)

;; Data Variables
(define-data-var next-record-id uint u1)

;; Data Maps
(define-map compliance-records
  { record-id: uint }
  {
    compliance-type: uint,
    entity: principal,
    issue-date: uint,
    expiry-date: uint,
    status: uint,
    issuing-authority: (string-ascii 200),
    certificate-number: (string-ascii 100),
    notes: (string-ascii 500),
    created-at: uint,
    updated-at: uint
  }
)

(define-map entity-compliance
  { entity: principal, compliance-type: uint }
  {
    current-record-id: uint,
    last-updated: uint,
    compliance-score: uint
  }
)

(define-map compliance-requirements
  { compliance-type: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    validity-period: uint,
    mandatory: bool,
    renewal-notice-days: uint
  }
)

;; Initialize compliance requirements
(map-set compliance-requirements { compliance-type: TYPE-HEALTH-CERTIFICATE }
  { name: "Health Certificate", description: "Required health certification for salon workers",
    validity-period: u31536000, mandatory: true, renewal-notice-days: u30 }) ;; 1 year validity

(map-set compliance-requirements { compliance-type: TYPE-SAFETY-TRAINING }
  { name: "Safety Training", description: "Workplace safety and emergency procedures training",
    validity-period: u15768000, mandatory: true, renewal-notice-days: u30 }) ;; 6 months validity

(map-set compliance-requirements { compliance-type: TYPE-EQUIPMENT-CERTIFICATION }
  { name: "Equipment Certification", description: "Certification for sterilization and safety equipment",
    validity-period: u31536000, mandatory: true, renewal-notice-days: u60 }) ;; 1 year validity

(map-set compliance-requirements { compliance-type: TYPE-SANITATION-PROTOCOL }
  { name: "Sanitation Protocol", description: "Sanitation and hygiene protocol compliance",
    validity-period: u7776000, mandatory: true, renewal-notice-days: u14 }) ;; 3 months validity

(map-set compliance-requirements { compliance-type: TYPE-BUSINESS-LICENSE }
  { name: "Business License", description: "Valid business operating license",
    validity-period: u31536000, mandatory: true, renewal-notice-days: u90 }) ;; 1 year validity

(map-set compliance-requirements { compliance-type: TYPE-INSURANCE }
  { name: "Insurance Coverage", description: "Professional liability and general insurance",
    validity-period: u31536000, mandatory: true, renewal-notice-days: u60 }) ;; 1 year validity

;; Public Functions

;; Add new compliance record
(define-public (add-compliance-record
  (compliance-type uint)
  (entity principal)
  (issue-date uint)
  (expiry-date uint)
  (issuing-authority (string-ascii 200))
  (certificate-number (string-ascii 100))
  (notes (string-ascii 500)))
  (let ((record-id (var-get next-record-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= compliance-type u6) ERR-INVALID-TYPE)
    (asserts! (>= compliance-type u1) ERR-INVALID-TYPE)
    (asserts! (< issue-date expiry-date) ERR-INVALID-DATE)

    ;; Create compliance record
    (map-set compliance-records { record-id: record-id }
      {
        compliance-type: compliance-type,
        entity: entity,
        issue-date: issue-date,
        expiry-date: expiry-date,
        status: (if (> expiry-date block-height) STATUS-ACTIVE STATUS-EXPIRED),
        issuing-authority: issuing-authority,
        certificate-number: certificate-number,
        notes: notes,
        created-at: block-height,
        updated-at: block-height
      })

    ;; Update entity compliance tracking
    (map-set entity-compliance { entity: entity, compliance-type: compliance-type }
      {
        current-record-id: record-id,
        last-updated: block-height,
        compliance-score: (calculate-compliance-score entity)
      })

    (var-set next-record-id (+ record-id u1))
    (ok record-id)
  )
)

;; Update compliance status
(define-public (update-compliance-status (record-id uint) (new-status uint))
  (let ((record (unwrap! (map-get? compliance-records { record-id: record-id }) ERR-RECORD-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-status u4) ERR-INVALID-TYPE)
    (asserts! (>= new-status u1) ERR-INVALID-TYPE)

    (map-set compliance-records { record-id: record-id }
      (merge record {
        status: new-status,
        updated-at: block-height
      }))

    ;; Update entity compliance score
    (let ((entity-comp (map-get? entity-compliance { entity: (get entity record), compliance-type: (get compliance-type record) })))
      (match entity-comp
        comp (map-set entity-compliance { entity: (get entity record), compliance-type: (get compliance-type record) }
               (merge comp {
                 compliance-score: (calculate-compliance-score (get entity record)),
                 last-updated: block-height
               }))
        true
      )
    )
    (ok true)
  )
)

;; Renew compliance record
(define-public (renew-compliance-record (old-record-id uint) (new-expiry-date uint) (new-certificate-number (string-ascii 100)))
  (let (
    (old-record (unwrap! (map-get? compliance-records { record-id: old-record-id }) ERR-RECORD-NOT-FOUND))
    (new-record-id (var-get next-record-id))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (> new-expiry-date block-height) ERR-INVALID-DATE)

    ;; Create new record
    (map-set compliance-records { record-id: new-record-id }
      (merge old-record {
        issue-date: block-height,
        expiry-date: new-expiry-date,
        status: STATUS-ACTIVE,
        certificate-number: new-certificate-number,
        created-at: block-height,
        updated-at: block-height
      }))

    ;; Update old record status
    (map-set compliance-records { record-id: old-record-id }
      (merge old-record { status: STATUS-EXPIRED, updated-at: block-height }))

    ;; Update entity compliance
    (map-set entity-compliance { entity: (get entity old-record), compliance-type: (get compliance-type old-record) }
      {
        current-record-id: new-record-id,
        last-updated: block-height,
        compliance-score: (calculate-compliance-score (get entity old-record))
      })

    (var-set next-record-id (+ new-record-id u1))
    (ok new-record-id)
  )
)

;; Read-only Functions

;; Get compliance record
(define-read-only (get-compliance-record (record-id uint))
  (map-get? compliance-records { record-id: record-id })
)

;; Get entity compliance status
(define-read-only (get-entity-compliance (entity principal) (compliance-type uint))
  (map-get? entity-compliance { entity: entity, compliance-type: compliance-type })
)

;; Get compliance requirements
(define-read-only (get-compliance-requirements (compliance-type uint))
  (map-get? compliance-requirements { compliance-type: compliance-type })
)

;; Check if compliance is current
(define-read-only (is-compliance-current (entity principal) (compliance-type uint))
  (let ((entity-comp (map-get? entity-compliance { entity: entity, compliance-type: compliance-type })))
    (match entity-comp
      comp (let ((record (map-get? compliance-records { record-id: (get current-record-id comp) })))
             (match record
               rec (and (is-eq (get status rec) STATUS-ACTIVE) (> (get expiry-date rec) block-height))
               false
             ))
      false
    )
  )
)

;; Check if compliance needs renewal soon
(define-read-only (needs-renewal-soon (entity principal) (compliance-type uint))
  (let (
    (entity-comp (map-get? entity-compliance { entity: entity, compliance-type: compliance-type }))
    (requirements (unwrap! (map-get? compliance-requirements { compliance-type: compliance-type }) false))
  )
    (match entity-comp
      comp (let ((record (map-get? compliance-records { record-id: (get current-record-id comp) })))
             (match record
               rec (let ((days-until-expiry (/ (- (get expiry-date rec) block-height) u86400)))
                     (< days-until-expiry (get renewal-notice-days requirements)))
               false
             ))
      false
    )
  )
)

;; Calculate compliance score for entity
(define-read-only (calculate-compliance-score (entity principal))
  (let (
    (health-current (if (is-compliance-current entity TYPE-HEALTH-CERTIFICATE) u20 u0))
    (safety-current (if (is-compliance-current entity TYPE-SAFETY-TRAINING) u20 u0))
    (equipment-current (if (is-compliance-current entity TYPE-EQUIPMENT-CERTIFICATION) u15 u0))
    (sanitation-current (if (is-compliance-current entity TYPE-SANITATION-PROTOCOL) u15 u0))
    (license-current (if (is-compliance-current entity TYPE-BUSINESS-LICENSE) u20 u0))
    (insurance-current (if (is-compliance-current entity TYPE-INSURANCE) u10 u0))
  )
    (+ health-current safety-current equipment-current sanitation-current license-current insurance-current)
  )
)

;; Get compliance status name
(define-read-only (get-status-name (status uint))
  (if (is-eq status STATUS-ACTIVE) "Active"
    (if (is-eq status STATUS-EXPIRED) "Expired"
      (if (is-eq status STATUS-PENDING) "Pending"
        (if (is-eq status STATUS-SUSPENDED) "Suspended"
          "Unknown"
        )
      )
    )
  )
)

;; Get compliance type name
(define-read-only (get-type-name (compliance-type uint))
  (let ((requirements (map-get? compliance-requirements { compliance-type: compliance-type })))
    (match requirements
      req (get name req)
      "Unknown"
    )
  )
)

;; Check overall compliance status
(define-read-only (is-fully-compliant (entity principal))
  (and
    (is-compliance-current entity TYPE-HEALTH-CERTIFICATE)
    (is-compliance-current entity TYPE-SAFETY-TRAINING)
    (is-compliance-current entity TYPE-EQUIPMENT-CERTIFICATION)
    (is-compliance-current entity TYPE-SANITATION-PROTOCOL)
    (is-compliance-current entity TYPE-BUSINESS-LICENSE)
    (is-compliance-current entity TYPE-INSURANCE)
  )
)

;; Get next record ID
(define-read-only (get-next-record-id)
  (var-get next-record-id)
)
