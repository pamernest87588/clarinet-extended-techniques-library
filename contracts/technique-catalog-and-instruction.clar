;; title: technique-catalog-and-instruction
;; version: 1.0.0
;; summary: Comprehensive database of contemporary clarinet extended techniques
;; description: Manages technique registration, video demonstrations, fingering charts,
;; acoustic analysis, tutorials, notation standards, and audio samples.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-difficulty (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-rating (err u105))
(define-constant err-invalid-parameters (err u106))

;; Data Variables
(define-data-var technique-counter uint u0)
(define-data-var video-counter uint u0)
(define-data-var fingering-chart-counter uint u0)
(define-data-var tutorial-counter uint u0)
(define-data-var notation-standard-counter uint u0)

;; Data Maps

;; Core technique information
(define-map techniques
  { technique-id: uint }
  {
    name: (string-ascii 100),
    description: (string-utf8 500),
    difficulty: (string-ascii 20),
    category: (string-ascii 50),
    creator: principal,
    created-at: uint,
    total-views: uint,
    average-rating: uint,
    rating-count: uint,
    is-active: bool
  }
)

;; Video demonstrations for techniques
(define-map video-demonstrations
  { video-id: uint }
  {
    technique-id: uint,
    video-url: (string-utf8 256),
    performer-name: (string-utf8 100),
    duration-seconds: uint,
    upload-date: uint,
    uploader: principal,
    view-count: uint,
    description: (string-utf8 300)
  }
)

;; Fingering charts with acoustic analysis
(define-map fingering-charts
  { chart-id: uint }
  {
    technique-id: uint,
    fingering-notation: (string-utf8 200),
    fundamental-frequency: uint,
    overtone-frequencies: (list 10 uint),
    acoustic-notes: (string-utf8 300),
    chart-image-url: (string-utf8 256),
    contributor: principal,
    created-at: uint,
    verified: bool
  }
)

;; Step-by-step tutorials
(define-map tutorials
  { tutorial-id: uint }
  {
    technique-id: uint,
    title: (string-utf8 150),
    content: (string-utf8 1000),
    step-number: uint,
    author: principal,
    created-at: uint,
    helpful-count: uint
  }
)

;; Notation standards and symbols
(define-map notation-standards
  { notation-id: uint }
  {
    technique-id: uint,
    notation-symbol: (string-utf8 50),
    symbol-description: (string-utf8 300),
    notation-image-url: (string-utf8 256),
    standard-type: (string-ascii 50),
    created-by: principal,
    adoption-count: uint
  }
)

;; Audio samples for techniques
(define-map audio-samples
  { technique-id: uint, sample-index: uint }
  {
    audio-url: (string-utf8 256),
    context-description: (string-utf8 200),
    duration-seconds: uint,
    uploader: principal,
    upload-date: uint
  }
)

;; User ratings for techniques
(define-map technique-ratings
  { technique-id: uint, rater: principal }
  { rating: uint, comment: (string-utf8 200) }
)

;; Technique tags for categorization
(define-map technique-tags
  { technique-id: uint, tag: (string-ascii 50) }
  { added-by: principal, added-at: uint }
)

;; Private Functions

(define-private (is-valid-difficulty (difficulty (string-ascii 20)))
  (or
    (is-eq difficulty "beginner")
    (or
      (is-eq difficulty "intermediate")
      (or
        (is-eq difficulty "advanced")
        (is-eq difficulty "expert")
      )
    )
  )
)

(define-private (update-technique-rating (technique-id uint) (new-rating uint))
  (let
    (
      (technique (unwrap! (map-get? techniques { technique-id: technique-id }) false))
      (current-avg (get average-rating technique))
      (current-count (get rating-count technique))
      (new-count (+ current-count u1))
      (new-avg (/ (+ (* current-avg current-count) new-rating) new-count))
    )
    (map-set techniques
      { technique-id: technique-id }
      (merge technique {
        average-rating: new-avg,
        rating-count: new-count
      })
    )
    true
  )
)

;; Public Functions

;; Register a new technique
(define-public (register-technique
  (name (string-ascii 100))
  (description (string-utf8 500))
  (difficulty (string-ascii 20))
  (category (string-ascii 50))
)
  (let
    (
      (technique-id (+ (var-get technique-counter) u1))
    )
    (asserts! (is-valid-difficulty difficulty) err-invalid-difficulty)
    (asserts! (> (len name) u0) err-invalid-parameters)
    (var-set technique-counter technique-id)
    (ok (map-set techniques
      { technique-id: technique-id }
      {
        name: name,
        description: description,
        difficulty: difficulty,
        category: category,
        creator: tx-sender,
        created-at: stacks-block-height,
        total-views: u0,
        average-rating: u0,
        rating-count: u0,
        is-active: true
      }
    ))
  )
)

;; Add video demonstration
(define-public (add-video-demonstration
  (technique-id uint)
  (video-url (string-utf8 256))
  (performer-name (string-utf8 100))
  (duration-seconds uint)
  (description (string-utf8 300))
)
  (let
    (
      (video-id (+ (var-get video-counter) u1))
    )
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (var-set video-counter video-id)
    (ok (map-set video-demonstrations
      { video-id: video-id }
      {
        technique-id: technique-id,
        video-url: video-url,
        performer-name: performer-name,
        duration-seconds: duration-seconds,
        upload-date: stacks-block-height,
        uploader: tx-sender,
        view-count: u0,
        description: description
      }
    ))
  )
)

;; Add fingering chart with acoustic analysis
(define-public (add-fingering-chart
  (technique-id uint)
  (fingering-notation (string-utf8 200))
  (fundamental-frequency uint)
  (overtone-frequencies (list 10 uint))
  (acoustic-notes (string-utf8 300))
  (chart-image-url (string-utf8 256))
)
  (let
    (
      (chart-id (+ (var-get fingering-chart-counter) u1))
    )
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (var-set fingering-chart-counter chart-id)
    (ok (map-set fingering-charts
      { chart-id: chart-id }
      {
        technique-id: technique-id,
        fingering-notation: fingering-notation,
        fundamental-frequency: fundamental-frequency,
        overtone-frequencies: overtone-frequencies,
        acoustic-notes: acoustic-notes,
        chart-image-url: chart-image-url,
        contributor: tx-sender,
        created-at: stacks-block-height,
        verified: false
      }
    ))
  )
)

;; Add tutorial step
(define-public (add-tutorial
  (technique-id uint)
  (title (string-utf8 150))
  (content (string-utf8 1000))
  (step-number uint)
)
  (let
    (
      (tutorial-id (+ (var-get tutorial-counter) u1))
    )
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (var-set tutorial-counter tutorial-id)
    (ok (map-set tutorials
      { tutorial-id: tutorial-id }
      {
        technique-id: technique-id,
        title: title,
        content: content,
        step-number: step-number,
        author: tx-sender,
        created-at: stacks-block-height,
        helpful-count: u0
      }
    ))
  )
)

;; Add notation standard
(define-public (add-notation-standard
  (technique-id uint)
  (notation-symbol (string-utf8 50))
  (symbol-description (string-utf8 300))
  (notation-image-url (string-utf8 256))
  (standard-type (string-ascii 50))
)
  (let
    (
      (notation-id (+ (var-get notation-standard-counter) u1))
    )
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (var-set notation-standard-counter notation-id)
    (ok (map-set notation-standards
      { notation-id: notation-id }
      {
        technique-id: technique-id,
        notation-symbol: notation-symbol,
        symbol-description: symbol-description,
        notation-image-url: notation-image-url,
        standard-type: standard-type,
        created-by: tx-sender,
        adoption-count: u0
      }
    ))
  )
)

;; Add audio sample
(define-public (add-audio-sample
  (technique-id uint)
  (sample-index uint)
  (audio-url (string-utf8 256))
  (context-description (string-utf8 200))
  (duration-seconds uint)
)
  (begin
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (ok (map-set audio-samples
      { technique-id: technique-id, sample-index: sample-index }
      {
        audio-url: audio-url,
        context-description: context-description,
        duration-seconds: duration-seconds,
        uploader: tx-sender,
        upload-date: stacks-block-height
      }
    ))
  )
)

;; Rate a technique
(define-public (rate-technique
  (technique-id uint)
  (rating uint)
  (comment (string-utf8 200))
)
  (begin
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (asserts! (update-technique-rating technique-id rating) err-invalid-parameters)
    (ok (map-set technique-ratings
      { technique-id: technique-id, rater: tx-sender }
      { rating: rating, comment: comment }
    ))
  )
)

;; Add tag to technique
(define-public (add-technique-tag
  (technique-id uint)
  (tag (string-ascii 50))
)
  (begin
    (asserts! (is-some (map-get? techniques { technique-id: technique-id })) err-not-found)
    (ok (map-set technique-tags
      { technique-id: technique-id, tag: tag }
      { added-by: tx-sender, added-at: stacks-block-height }
    ))
  )
)

;; Increment technique views
(define-public (increment-technique-views (technique-id uint))
  (let
    (
      (technique (unwrap! (map-get? techniques { technique-id: technique-id }) err-not-found))
    )
    (ok (map-set techniques
      { technique-id: technique-id }
      (merge technique { total-views: (+ (get total-views technique) u1) })
    ))
  )
)

;; Verify fingering chart (owner only)
(define-public (verify-fingering-chart (chart-id uint))
  (let
    (
      (chart (unwrap! (map-get? fingering-charts { chart-id: chart-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set fingering-charts
      { chart-id: chart-id }
      (merge chart { verified: true })
    ))
  )
)

;; Read-only functions

(define-read-only (get-technique (technique-id uint))
  (map-get? techniques { technique-id: technique-id })
)

(define-read-only (get-video-demonstration (video-id uint))
  (map-get? video-demonstrations { video-id: video-id })
)

(define-read-only (get-fingering-chart (chart-id uint))
  (map-get? fingering-charts { chart-id: chart-id })
)

(define-read-only (get-tutorial (tutorial-id uint))
  (map-get? tutorials { tutorial-id: tutorial-id })
)

(define-read-only (get-notation-standard (notation-id uint))
  (map-get? notation-standards { notation-id: notation-id })
)

(define-read-only (get-audio-sample (technique-id uint) (sample-index uint))
  (map-get? audio-samples { technique-id: technique-id, sample-index: sample-index })
)

(define-read-only (get-technique-rating (technique-id uint) (rater principal))
  (map-get? technique-ratings { technique-id: technique-id, rater: rater })
)

(define-read-only (get-technique-counter)
  (var-get technique-counter)
)

(define-read-only (get-video-counter)
  (var-get video-counter)
)

(define-read-only (get-fingering-chart-counter)
  (var-get fingering-chart-counter)
)

