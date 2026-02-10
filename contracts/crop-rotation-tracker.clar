;; Crop Rotation Tracker Smart Contract
;; Blockchain-secured land crop rotation record for soil management and fertilization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-inactive-parcel (err u105))

;; Data Variables
(define-data-var parcel-counter uint u0)
(define-data-var planting-counter uint u0)
(define-data-var soil-assessment-counter uint u0)
(define-data-var fertilization-counter uint u0)

;; Data Maps

;; Land Parcel Storage
(define-map parcels
  { parcel-id: uint }
  {
    owner: principal,
    location-lat: int,
    location-lon: int,
    size-hectares: uint,
    soil-type: (string-ascii 50),
    registered-at: uint,
    last-activity: uint,
    is-active: bool
  }
)

;; Crop Planting Records
(define-map plantings
  { planting-id: uint }
  {
    parcel-id: uint,
    crop-type: (string-ascii 50),
    crop-variety: (string-ascii 50),
    planting-date: uint,
    expected-harvest-date: uint,
    season: (string-ascii 20),
    previous-crop-id: (optional uint),
    recorded-by: principal,
    recorded-at: uint
  }
)

;; Soil Health Assessments
(define-map soil-assessments
  { assessment-id: uint }
  {
    parcel-id: uint,
    assessment-date: uint,
    ph-level: uint,
    nitrogen-percent: uint,
    phosphorus-percent: uint,
    potassium-percent: uint,
    organic-matter-percent: uint,
    recorded-by: principal,
    notes: (string-ascii 200)
  }
)

;; Fertilization Records
(define-map fertilizations
  { fertilization-id: uint }
  {
    parcel-id: uint,
    planting-id: (optional uint),
    fertilizer-type: (string-ascii 50),
    quantity-kg-per-hectare: uint,
    application-date: uint,
    application-method: (string-ascii 50),
    is-organic: bool,
    recorded-by: principal
  }
)

;; Parcel to Plantings Index
(define-map parcel-plantings-index
  { parcel-id: uint, index: uint }
  { planting-id: uint }
)

(define-map parcel-plantings-count
  { parcel-id: uint }
  { count: uint }
)

;; Parcel to Soil Assessments Index
(define-map parcel-assessments-index
  { parcel-id: uint, index: uint }
  { assessment-id: uint }
)

(define-map parcel-assessments-count
  { parcel-id: uint }
  { count: uint }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-parcel-owner (parcel-id uint))
  (match (map-get? parcels { parcel-id: parcel-id })
    parcel (is-eq tx-sender (get owner parcel))
    false
  )
)

;; Public Functions

;; Register a new land parcel
(define-public (register-parcel 
    (location-lat int)
    (location-lon int)
    (size-hectares uint)
    (soil-type (string-ascii 50))
  )
  (let
    (
      (new-parcel-id (+ (var-get parcel-counter) u1))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> size-hectares u0) err-invalid-input)
    
    (map-set parcels
      { parcel-id: new-parcel-id }
      {
        owner: tx-sender,
        location-lat: location-lat,
        location-lon: location-lon,
        size-hectares: size-hectares,
        soil-type: soil-type,
        registered-at: burn-block-height,
        last-activity: burn-block-height,
        is-active: true
      }
    )
    
    (var-set parcel-counter new-parcel-id)
    (ok new-parcel-id)
  )
)

;; Record a new crop planting
(define-public (record-planting
    (parcel-id uint)
    (crop-type (string-ascii 50))
    (crop-variety (string-ascii 50))
    (planting-date uint)
    (expected-harvest-date uint)
    (season (string-ascii 20))
    (previous-crop-id (optional uint))
  )
  (let
    (
      (new-planting-id (+ (var-get planting-counter) u1))
      (parcel (unwrap! (map-get? parcels { parcel-id: parcel-id }) err-not-found))
      (current-count (default-to u0 (get count (map-get? parcel-plantings-count { parcel-id: parcel-id }))))
    )
    (asserts! (get is-active parcel) err-inactive-parcel)
    (asserts! (is-eq tx-sender (get owner parcel)) err-unauthorized)
    (asserts! (< planting-date expected-harvest-date) err-invalid-input)
    
    (map-set plantings
      { planting-id: new-planting-id }
      {
        parcel-id: parcel-id,
        crop-type: crop-type,
        crop-variety: crop-variety,
        planting-date: planting-date,
        expected-harvest-date: expected-harvest-date,
        season: season,
        previous-crop-id: previous-crop-id,
        recorded-by: tx-sender,
        recorded-at: burn-block-height
      }
    )
    
    (map-set parcel-plantings-index
      { parcel-id: parcel-id, index: current-count }
      { planting-id: new-planting-id }
    )
    
    (map-set parcel-plantings-count
      { parcel-id: parcel-id }
      { count: (+ current-count u1) }
    )
    
    (map-set parcels
      { parcel-id: parcel-id }
      (merge parcel { last-activity: burn-block-height })
    )
    
    (var-set planting-counter new-planting-id)
    (ok new-planting-id)
  )
)

;; Record soil health assessment
(define-public (record-soil-assessment
    (parcel-id uint)
    (assessment-date uint)
    (ph-level uint)
    (nitrogen-percent uint)
    (phosphorus-percent uint)
    (potassium-percent uint)
    (organic-matter-percent uint)
    (notes (string-ascii 200))
  )
  (let
    (
      (new-assessment-id (+ (var-get soil-assessment-counter) u1))
      (parcel (unwrap! (map-get? parcels { parcel-id: parcel-id }) err-not-found))
      (current-count (default-to u0 (get count (map-get? parcel-assessments-count { parcel-id: parcel-id }))))
    )
    (asserts! (is-eq tx-sender (get owner parcel)) err-unauthorized)
    (asserts! (and (>= ph-level u0) (<= ph-level u1400)) err-invalid-input)
    (asserts! (<= nitrogen-percent u10000) err-invalid-input)
    (asserts! (<= phosphorus-percent u10000) err-invalid-input)
    (asserts! (<= potassium-percent u10000) err-invalid-input)
    
    (map-set soil-assessments
      { assessment-id: new-assessment-id }
      {
        parcel-id: parcel-id,
        assessment-date: assessment-date,
        ph-level: ph-level,
        nitrogen-percent: nitrogen-percent,
        phosphorus-percent: phosphorus-percent,
        potassium-percent: potassium-percent,
        organic-matter-percent: organic-matter-percent,
        recorded-by: tx-sender,
        notes: notes
      }
    )
    
    (map-set parcel-assessments-index
      { parcel-id: parcel-id, index: current-count }
      { assessment-id: new-assessment-id }
    )
    
    (map-set parcel-assessments-count
      { parcel-id: parcel-id }
      { count: (+ current-count u1) }
    )
    
    (map-set parcels
      { parcel-id: parcel-id }
      (merge parcel { last-activity: burn-block-height })
    )
    
    (var-set soil-assessment-counter new-assessment-id)
    (ok new-assessment-id)
  )
)

;; Record fertilization application
(define-public (record-fertilization
    (parcel-id uint)
    (planting-id (optional uint))
    (fertilizer-type (string-ascii 50))
    (quantity-kg-per-hectare uint)
    (application-date uint)
    (application-method (string-ascii 50))
    (is-organic bool)
  )
  (let
    (
      (new-fertilization-id (+ (var-get fertilization-counter) u1))
      (parcel (unwrap! (map-get? parcels { parcel-id: parcel-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner parcel)) err-unauthorized)
    (asserts! (> quantity-kg-per-hectare u0) err-invalid-input)
    
    (map-set fertilizations
      { fertilization-id: new-fertilization-id }
      {
        parcel-id: parcel-id,
        planting-id: planting-id,
        fertilizer-type: fertilizer-type,
        quantity-kg-per-hectare: quantity-kg-per-hectare,
        application-date: application-date,
        application-method: application-method,
        is-organic: is-organic,
        recorded-by: tx-sender
      }
    )
    
    (map-set parcels
      { parcel-id: parcel-id }
      (merge parcel { last-activity: burn-block-height })
    )
    
    (var-set fertilization-counter new-fertilization-id)
    (ok new-fertilization-id)
  )
)

;; Update parcel status
(define-public (update-parcel-status (parcel-id uint) (is-active bool))
  (let
    (
      (parcel (unwrap! (map-get? parcels { parcel-id: parcel-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner parcel)) err-unauthorized)
    
    (map-set parcels
      { parcel-id: parcel-id }
      (merge parcel { is-active: is-active, last-activity: burn-block-height })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get parcel details
(define-read-only (get-parcel (parcel-id uint))
  (ok (map-get? parcels { parcel-id: parcel-id }))
)

;; Get planting details
(define-read-only (get-planting (planting-id uint))
  (ok (map-get? plantings { planting-id: planting-id }))
)

;; Get soil assessment details
(define-read-only (get-soil-assessment (assessment-id uint))
  (ok (map-get? soil-assessments { assessment-id: assessment-id }))
)

;; Get fertilization details
(define-read-only (get-fertilization (fertilization-id uint))
  (ok (map-get? fertilizations { fertilization-id: fertilization-id }))
)

;; Get parcel planting by index
(define-read-only (get-parcel-planting-by-index (parcel-id uint) (index uint))
  (ok (map-get? parcel-plantings-index { parcel-id: parcel-id, index: index }))
)

;; Get parcel plantings count
(define-read-only (get-parcel-plantings-count (parcel-id uint))
  (ok (default-to u0 (get count (map-get? parcel-plantings-count { parcel-id: parcel-id }))))
)

;; Get parcel assessment by index
(define-read-only (get-parcel-assessment-by-index (parcel-id uint) (index uint))
  (ok (map-get? parcel-assessments-index { parcel-id: parcel-id, index: index }))
)

;; Get parcel assessments count
(define-read-only (get-parcel-assessments-count (parcel-id uint))
  (ok (default-to u0 (get count (map-get? parcel-assessments-count { parcel-id: parcel-id }))))
)

;; Calculate days between planting events for rotation analysis
(define-read-only (calculate-rotation-days (planting-id-1 uint) (planting-id-2 uint))
  (let
    (
      (planting-1 (unwrap! (map-get? plantings { planting-id: planting-id-1 }) err-not-found))
      (planting-2 (unwrap! (map-get? plantings { planting-id: planting-id-2 }) err-not-found))
      (date-1 (get planting-date planting-1))
      (date-2 (get planting-date planting-2))
    )
    (if (> date-2 date-1)
      (ok (- date-2 date-1))
      (ok (- date-1 date-2))
    )
  )
)

;; Get total counters
(define-read-only (get-parcel-counter)
  (ok (var-get parcel-counter))
)

(define-read-only (get-planting-counter)
  (ok (var-get planting-counter))
)

(define-read-only (get-soil-assessment-counter)
  (ok (var-get soil-assessment-counter))
)

(define-read-only (get-fertilization-counter)
  (ok (var-get fertilization-counter))
)

;; Verify crop rotation sequence compliance
(define-read-only (verify-rotation-sequence (current-crop (string-ascii 50)) (previous-crop (string-ascii 50)))
  (ok (not (is-eq current-crop previous-crop)))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; title: crop-rotation-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

