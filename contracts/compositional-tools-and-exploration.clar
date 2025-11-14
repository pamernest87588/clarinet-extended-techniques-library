;; title: compositional-tools-and-exploration
;; version: 1.0.0
;; summary: Advanced search and compositional tools for extended techniques
;; description: Enables composers to search techniques by desired effects, provides
;; MIDI previews, notation templates, performer networking, and showcase functionality.

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-unauthorized (err u203))
(define-constant err-invalid-parameters (err u204))
(define-constant err-max-results (err u205))

;; Data Variables
(define-data-var search-query-counter uint u0)
(define-data-var template-counter uint u0)
(define-data-var showcase-counter uint u0)
(define-data-var collaboration-counter uint u0)
(define-data-var performer-profile-counter uint u0)

;; Data Maps

;; Search queries and results
(define-map search-queries
  { query-id: uint }
  {
    searcher: principal,
    query-text: (string-utf8 200),
    search-type: (string-ascii 50),
    timestamp: uint,
    result-count: uint
  }
)

;; Technique search index by effect
(define-map technique-effects
  { technique-id: uint, effect-tag: (string-utf8 100) }
  {
    timbre-quality: (string-utf8 100),
    pitch-range-low: uint,
    pitch-range-high: uint,
    dramatic-impact: uint,
    indexed-by: principal,
    indexed-at: uint
  }
)

;; MIDI-based technique previews
(define-map technique-previews
  { technique-id: uint }
  {
    midi-url: (string-utf8 256),
    audio-preview-url: (string-utf8 256),
    duration-seconds: uint,
    created-by: principal,
    created-at: uint,
    play-count: uint,
    description: (string-utf8 300)
  }
)

;; Notation templates for various software
(define-map notation-templates
  { template-id: uint }
  {
    technique-id: uint,
    software-name: (string-ascii 50),
    template-url: (string-utf8 256),
    template-description: (string-utf8 300),
    version: (string-ascii 20),
    creator: principal,
    created-at: uint,
    download-count: uint,
    verified: bool
  }
)

;; Performer profiles and specializations
(define-map performer-profiles
  { performer-id: uint }
  {
    performer-address: principal,
    display-name: (string-utf8 100),
    bio: (string-utf8 500),
    specializations: (list 10 (string-utf8 50)),
    contact-info: (string-utf8 200),
    portfolio-url: (string-utf8 256),
    years-experience: uint,
    rating: uint,
    rating-count: uint,
    is-active: bool
  }
)

;; Composer-performer collaboration requests
(define-map collaboration-requests
  { collaboration-id: uint }
  {
    composer: principal,
    performer-id: uint,
    technique-ids: (list 20 uint),
    project-description: (string-utf8 500),
    status: (string-ascii 20),
    created-at: uint,
    updated-at: uint,
    budget-range: uint
  }
)

;; Showcase of works using extended techniques
(define-map showcase-works
  { showcase-id: uint }
  {
    title: (string-utf8 150),
    composer: principal,
    composer-name: (string-utf8 100),
    technique-ids: (list 30 uint),
    score-url: (string-utf8 256),
    recording-url: (string-utf8 256),
    description: (string-utf8 500),
    premiere-date: uint,
    duration-minutes: uint,
    submitted-at: uint,
    view-count: uint,
    featured: bool
  }
)

;; Usage analytics for techniques
(define-map technique-analytics
  { technique-id: uint }
  {
    search-count: uint,
    preview-count: uint,
    template-download-count: uint,
    showcase-usage-count: uint,
    collaboration-request-count: uint,
    last-accessed: uint
  }
)

;; Recommendation scores for techniques
(define-map technique-recommendations
  { user: principal, technique-id: uint }
  {
    recommendation-score: uint,
    based-on-techniques: (list 10 uint),
    last-updated: uint
  }
)

;; Template reviews
(define-map template-reviews
  { template-id: uint, reviewer: principal }
  {
    rating: uint,
    review-text: (string-utf8 300),
    reviewed-at: uint,
    helpful-count: uint
  }
)

;; Private Functions

(define-private (is-valid-search-type (search-type (string-ascii 50)))
  (or
    (is-eq search-type "timbre")
    (or
      (is-eq search-type "pitch-range")
      (or
        (is-eq search-type "effect")
        (or
          (is-eq search-type "difficulty")
          (is-eq search-type "technique-name")
        )
      )
    )
  )
)

(define-private (is-valid-collaboration-status (status (string-ascii 20)))
  (or
    (is-eq status "pending")
    (or
      (is-eq status "accepted")
      (or
        (is-eq status "declined")
        (is-eq status "completed")
      )
    )
  )
)

(define-private (increment-analytics-search (technique-id uint))
  (let
    (
      (analytics (default-to
        { search-count: u0, preview-count: u0, template-download-count: u0,
          showcase-usage-count: u0, collaboration-request-count: u0, last-accessed: stacks-block-height }
        (map-get? technique-analytics { technique-id: technique-id })
      ))
    )
    (map-set technique-analytics
      { technique-id: technique-id }
      (merge analytics {
        search-count: (+ (get search-count analytics) u1),
        last-accessed: stacks-block-height
      })
    )
    true
  )
)

;; Public Functions

;; Record search query
(define-public (record-search-query
  (query-text (string-utf8 200))
  (search-type (string-ascii 50))
  (result-count uint)
)
  (let
    (
      (query-id (+ (var-get search-query-counter) u1))
    )
    (asserts! (is-valid-search-type search-type) err-invalid-parameters)
    (var-set search-query-counter query-id)
    (ok (map-set search-queries
      { query-id: query-id }
      {
        searcher: tx-sender,
        query-text: query-text,
        search-type: search-type,
        timestamp: stacks-block-height,
        result-count: result-count
      }
    ))
  )
)

;; Index technique by effect
(define-public (index-technique-by-effect
  (technique-id uint)
  (effect-tag (string-utf8 100))
  (timbre-quality (string-utf8 100))
  (pitch-range-low uint)
  (pitch-range-high uint)
  (dramatic-impact uint)
)
  (begin
    (asserts! (<= dramatic-impact u10) err-invalid-parameters)
    (asserts! (<= pitch-range-low pitch-range-high) err-invalid-parameters)
    (asserts! (increment-analytics-search technique-id) err-invalid-parameters)
    (ok (map-set technique-effects
      { technique-id: technique-id, effect-tag: effect-tag }
      {
        timbre-quality: timbre-quality,
        pitch-range-low: pitch-range-low,
        pitch-range-high: pitch-range-high,
        dramatic-impact: dramatic-impact,
        indexed-by: tx-sender,
        indexed-at: stacks-block-height
      }
    ))
  )
)

;; Add MIDI preview
(define-public (add-technique-preview
  (technique-id uint)
  (midi-url (string-utf8 256))
  (audio-preview-url (string-utf8 256))
  (duration-seconds uint)
  (description (string-utf8 300))
)
  (begin
    (asserts! (> duration-seconds u0) err-invalid-parameters)
    (ok (map-set technique-previews
      { technique-id: technique-id }
      {
        midi-url: midi-url,
        audio-preview-url: audio-preview-url,
        duration-seconds: duration-seconds,
        created-by: tx-sender,
        created-at: stacks-block-height,
        play-count: u0,
        description: description
      }
    ))
  )
)

;; Add notation template
(define-public (add-notation-template
  (technique-id uint)
  (software-name (string-ascii 50))
  (template-url (string-utf8 256))
  (template-description (string-utf8 300))
  (version (string-ascii 20))
)
  (let
    (
      (template-id (+ (var-get template-counter) u1))
    )
    (var-set template-counter template-id)
    (ok (map-set notation-templates
      { template-id: template-id }
      {
        technique-id: technique-id,
        software-name: software-name,
        template-url: template-url,
        template-description: template-description,
        version: version,
        creator: tx-sender,
        created-at: stacks-block-height,
        download-count: u0,
        verified: false
      }
    ))
  )
)

;; Create performer profile
(define-public (create-performer-profile
  (display-name (string-utf8 100))
  (bio (string-utf8 500))
  (specializations (list 10 (string-utf8 50)))
  (contact-info (string-utf8 200))
  (portfolio-url (string-utf8 256))
  (years-experience uint)
)
  (let
    (
      (performer-id (+ (var-get performer-profile-counter) u1))
    )
    (var-set performer-profile-counter performer-id)
    (ok (map-set performer-profiles
      { performer-id: performer-id }
      {
        performer-address: tx-sender,
        display-name: display-name,
        bio: bio,
        specializations: specializations,
        contact-info: contact-info,
        portfolio-url: portfolio-url,
        years-experience: years-experience,
        rating: u0,
        rating-count: u0,
        is-active: true
      }
    ))
  )
)

;; Create collaboration request
(define-public (create-collaboration-request
  (performer-id uint)
  (technique-ids (list 20 uint))
  (project-description (string-utf8 500))
  (budget-range uint)
)
  (let
    (
      (collaboration-id (+ (var-get collaboration-counter) u1))
    )
    (asserts! (is-some (map-get? performer-profiles { performer-id: performer-id })) err-not-found)
    (var-set collaboration-counter collaboration-id)
    (ok (map-set collaboration-requests
      { collaboration-id: collaboration-id }
      {
        composer: tx-sender,
        performer-id: performer-id,
        technique-ids: technique-ids,
        project-description: project-description,
        status: "pending",
        created-at: stacks-block-height,
        updated-at: stacks-block-height,
        budget-range: budget-range
      }
    ))
  )
)

;; Update collaboration status
(define-public (update-collaboration-status
  (collaboration-id uint)
  (new-status (string-ascii 20))
)
  (let
    (
      (collaboration (unwrap! (map-get? collaboration-requests { collaboration-id: collaboration-id }) err-not-found))
      (performer-profile (unwrap! (map-get? performer-profiles { performer-id: (get performer-id collaboration) }) err-not-found))
    )
    (asserts! (is-valid-collaboration-status new-status) err-invalid-parameters)
    (asserts! (is-eq tx-sender (get performer-address performer-profile)) err-unauthorized)
    (ok (map-set collaboration-requests
      { collaboration-id: collaboration-id }
      (merge collaboration {
        status: new-status,
        updated-at: stacks-block-height
      })
    ))
  )
)

;; Submit showcase work
(define-public (submit-showcase-work
  (title (string-utf8 150))
  (composer-name (string-utf8 100))
  (technique-ids (list 30 uint))
  (score-url (string-utf8 256))
  (recording-url (string-utf8 256))
  (description (string-utf8 500))
  (premiere-date uint)
  (duration-minutes uint)
)
  (let
    (
      (showcase-id (+ (var-get showcase-counter) u1))
    )
    (var-set showcase-counter showcase-id)
    (ok (map-set showcase-works
      { showcase-id: showcase-id }
      {
        title: title,
        composer: tx-sender,
        composer-name: composer-name,
        technique-ids: technique-ids,
        score-url: score-url,
        recording-url: recording-url,
        description: description,
        premiere-date: premiere-date,
        duration-minutes: duration-minutes,
        submitted-at: stacks-block-height,
        view-count: u0,
        featured: false
      }
    ))
  )
)

;; Increment template download count
(define-public (increment-template-downloads (template-id uint))
  (let
    (
      (template (unwrap! (map-get? notation-templates { template-id: template-id }) err-not-found))
    )
    (ok (map-set notation-templates
      { template-id: template-id }
      (merge template {
        download-count: (+ (get download-count template) u1)
      })
    ))
  )
)

;; Increment preview play count
(define-public (increment-preview-plays (technique-id uint))
  (let
    (
      (preview (unwrap! (map-get? technique-previews { technique-id: technique-id }) err-not-found))
    )
    (ok (map-set technique-previews
      { technique-id: technique-id }
      (merge preview {
        play-count: (+ (get play-count preview) u1)
      })
    ))
  )
)

;; Increment showcase views
(define-public (increment-showcase-views (showcase-id uint))
  (let
    (
      (showcase (unwrap! (map-get? showcase-works { showcase-id: showcase-id }) err-not-found))
    )
    (ok (map-set showcase-works
      { showcase-id: showcase-id }
      (merge showcase {
        view-count: (+ (get view-count showcase) u1)
      })
    ))
  )
)

;; Review notation template
(define-public (review-template
  (template-id uint)
  (rating uint)
  (review-text (string-utf8 300))
)
  (begin
    (asserts! (is-some (map-get? notation-templates { template-id: template-id })) err-not-found)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-parameters)
    (ok (map-set template-reviews
      { template-id: template-id, reviewer: tx-sender }
      {
        rating: rating,
        review-text: review-text,
        reviewed-at: stacks-block-height,
        helpful-count: u0
      }
    ))
  )
)

;; Feature showcase work (owner only)
(define-public (feature-showcase-work (showcase-id uint))
  (let
    (
      (showcase (unwrap! (map-get? showcase-works { showcase-id: showcase-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set showcase-works
      { showcase-id: showcase-id }
      (merge showcase { featured: true })
    ))
  )
)

;; Read-only functions

(define-read-only (get-search-query (query-id uint))
  (map-get? search-queries { query-id: query-id })
)

(define-read-only (get-technique-effect (technique-id uint) (effect-tag (string-utf8 100)))
  (map-get? technique-effects { technique-id: technique-id, effect-tag: effect-tag })
)

(define-read-only (get-technique-preview (technique-id uint))
  (map-get? technique-previews { technique-id: technique-id })
)

(define-read-only (get-notation-template (template-id uint))
  (map-get? notation-templates { template-id: template-id })
)

(define-read-only (get-performer-profile (performer-id uint))
  (map-get? performer-profiles { performer-id: performer-id })
)

(define-read-only (get-collaboration-request (collaboration-id uint))
  (map-get? collaboration-requests { collaboration-id: collaboration-id })
)

(define-read-only (get-showcase-work (showcase-id uint))
  (map-get? showcase-works { showcase-id: showcase-id })
)

(define-read-only (get-technique-analytics (technique-id uint))
  (map-get? technique-analytics { technique-id: technique-id })
)

(define-read-only (get-template-review (template-id uint) (reviewer principal))
  (map-get? template-reviews { template-id: template-id, reviewer: reviewer })
)

(define-read-only (get-template-counter)
  (var-get template-counter)
)

(define-read-only (get-showcase-counter)
  (var-get showcase-counter)
)

(define-read-only (get-performer-profile-counter)
  (var-get performer-profile-counter)
)

