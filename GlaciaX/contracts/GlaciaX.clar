;; GlaciaX - Mystical Crystal Communication Network
;; Written in Clarity for Stacks blockchain

;; Error codes
(define-constant err-not-sage (err u100))
(define-constant err-crystal-attuned (err u101))
(define-constant err-still-manifesting (err u102))
(define-constant err-crystal-shattered (err u103))
(define-constant err-crystal-sealed (err u104))
(define-constant err-invalid-manifest-time (err u105))
(define-constant err-invalid-rune-length (err u106))
(define-constant err-invalid-spell-length (err u107))
(define-constant err-invalid-crystal-form (err u108))
(define-constant err-crystal-cursed (err u109))
(define-constant err-self-attune (err u110))
(define-constant err-nexus-dormant (err u111))
(define-constant err-invalid-elements (err u112))
(define-constant err-invalid-incantation (err u113))
(define-constant err-invalid-guardian (err u114))
(define-constant err-invalid-sacred-flag (err u115))

;; Constants
(define-constant crystal-sage tx-sender)
(define-constant max-rune-length u64)
(define-constant max-spell-length u256)
(define-constant min-manifest-time u1)
(define-constant max-manifest-time u52560)
(define-constant earth-form "earth")
(define-constant water-form "water")
(define-constant fire-form "fire")

;; Data Variables
(define-data-var crystal-count uint u0)
(define-data-var mystic-seed uint u1)
(define-data-var nexus-dormant bool false)

;; Define crystal structure
(define-map crystals uint {
    channeler: principal,
    incantation: (string-ascii 256),
    manifestation-height: uint,
    sacred: bool,
    attuned: bool,
    cursed: bool,
    guardian: (optional principal),
    resonances: uint,
    discord: uint,
    crystal-form: (string-ascii 5)
})

;; Define crystal essence
(define-map crystal-essence uint {
    runic-name: (string-ascii 64),
    arcane-spell: (string-ascii 256),
    birth-height: uint,
    last-pulse: uint,
    elements: (list 5 (string-ascii 32))
})

;; Channeler interaction tracking
(define-map channeler-interactions principal {
    crystals-forged: uint,
    crystals-attuned: uint,
    resonances-cast: uint
})

;; Crystal resonance tracking
(define-map crystal-resonances (tuple (crystal-id uint) (channeler principal)) bool)

;; Private validation functions
(define-private (is-valid-crystal-form (crystal-form (string-ascii 5)))
    (and 
        (is-some (as-max-len? crystal-form u5))
        (or 
            (is-eq crystal-form earth-form)
            (is-eq crystal-form water-form)
            (is-eq crystal-form fire-form)
        )))

(define-private (sanitize-incantation (incantation (string-ascii 256)))
    (match (as-max-len? incantation u256)
        success (ok incantation)
        (err err-invalid-incantation)))

(define-private (sanitize-manifest-time (manifest-time uint))
    (if (and (>= manifest-time min-manifest-time) (<= manifest-time max-manifest-time))
        (ok manifest-time)
        (err err-invalid-manifest-time)))

(define-private (sanitize-rune (rune (string-ascii 64)))
    (match (as-max-len? rune u64)
        success (if (<= (len rune) max-rune-length)
            (ok rune)
            (err err-invalid-rune-length))
        (err err-invalid-rune-length)))

(define-private (sanitize-spell (spell (string-ascii 256)))
    (match (as-max-len? spell u256)
        success (if (<= (len spell) max-spell-length)
            (ok spell)
            (err err-invalid-spell-length))
        (err err-invalid-spell-length)))

(define-private (sanitize-elements (elements (list 5 (string-ascii 32))))
    (match (as-max-len? elements u5)
        success (ok elements)
        (err err-invalid-elements)))

(define-private (sanitize-sacred (sacred bool))
    (if (or (is-eq sacred true) (is-eq sacred false))
        (ok sacred)
        (err err-invalid-sacred-flag)))

(define-private (update-channeler-stats (channeler principal) (action (string-ascii 10)))
    (let ((current-stats (default-to 
            { crystals-forged: u0, crystals-attuned: u0, resonances-cast: u0 }
            (map-get? channeler-interactions channeler))))
        (if (is-eq action "forge")
            (map-set channeler-interactions channeler (merge current-stats { crystals-forged: (+ (get crystals-forged current-stats) u1) }))
            (if (is-eq action "attune")
                (map-set channeler-interactions channeler (merge current-stats { crystals-attuned: (+ (get crystals-attuned current-stats) u1) }))
                (if (is-eq action "resonate")
                    (map-set channeler-interactions channeler (merge current-stats { resonances-cast: (+ (get resonances-cast current-stats) u1) }))
                    false)))))

;; Public functions

;; Contract management
(define-public (toggle-nexus-dormancy)
    (begin
        (asserts! (is-eq tx-sender crystal-sage) (err err-not-sage))
        (ok (var-set nexus-dormant (not (var-get nexus-dormant))))))

;; Forge a new crystal
(define-public (forge-crystal 
    (incantation (string-ascii 256)) 
    (runic-name (string-ascii 64))
    (arcane-spell (string-ascii 256))
    (crystal-form (string-ascii 5))
    (manifest-time uint)
    (sacred bool)
    (guardian (optional principal))
    (elements (list 5 (string-ascii 32))))
    
    (begin
        (asserts! (not (var-get nexus-dormant)) (err err-nexus-dormant))
        
        ;; Validate all inputs first
        (let ((validated-incantation (try! (sanitize-incantation incantation)))
              (validated-manifest-time (try! (sanitize-manifest-time manifest-time)))
              (validated-sacred (try! (sanitize-sacred sacred)))
              (validated-guardian guardian)
              (validated-rune (try! (sanitize-rune runic-name)))
              (validated-spell (try! (sanitize-spell arcane-spell)))
              (validated-elements (try! (sanitize-elements elements)))
              (validated-form (begin
                (asserts! (is-valid-crystal-form crystal-form) (err err-invalid-crystal-form))
                crystal-form)))
            
            ;; All inputs are now validated, proceed with crystal creation
            (let ((crystal-id (var-get crystal-count))
                  (manifestation-height (+ block-height validated-manifest-time)))
                
                ;; Store crystal data
                (map-set crystals crystal-id {
                    channeler: tx-sender,
                    incantation: validated-incantation,
                    manifestation-height: manifestation-height,
                    sacred: validated-sacred,
                    attuned: false,
                    cursed: false,
                    guardian: validated-guardian,
                    resonances: u0,
                    discord: u0,
                    crystal-form: validated-form
                })
                
                ;; Store essence
                (map-set crystal-essence crystal-id {
                    runic-name: validated-rune,
                    arcane-spell: validated-spell,
                    birth-height: block-height,
                    last-pulse: block-height,
                    elements: validated-elements
                })
                
                ;; Update stats
                (update-channeler-stats tx-sender "forge")
                
                ;; Increment total crystals
                (var-set crystal-count (+ crystal-id u1))
                (ok crystal-id)))))

;; Attune to a crystal
(define-public (attune-crystal (crystal-id uint))
    (let ((crystal (unwrap! (map-get? crystals crystal-id) (err err-crystal-shattered))))
        (asserts! (not (var-get nexus-dormant)) (err err-nexus-dormant))
        (asserts! (not (get cursed crystal)) (err err-crystal-cursed))
        (asserts! (>= block-height (get manifestation-height crystal)) (err err-still-manifesting))
        (asserts! (not (get attuned crystal)) (err err-crystal-attuned))
        (asserts! (or
            (is-none (get guardian crystal))
            (is-eq (some tx-sender) (get guardian crystal)))
            (err err-not-sage))
        
        ;; Mark as attuned and update stats
        (map-set crystals crystal-id (merge crystal { attuned: true }))
        (update-channeler-stats tx-sender "attune")
        (ok true)))

;; Resonate with a crystal
(define-public (resonate-crystal (crystal-id uint))
    (let ((crystal (unwrap! (map-get? crystals crystal-id) (err err-crystal-shattered)))
          (resonance-key {crystal-id: crystal-id, channeler: tx-sender}))
        (asserts! (not (var-get nexus-dormant)) (err err-nexus-dormant))
        (asserts! (not (get cursed crystal)) (err err-crystal-cursed))
        (asserts! (>= block-height (get manifestation-height crystal)) (err err-still-manifesting))
        (asserts! (is-none (map-get? crystal-resonances resonance-key)) (err err-crystal-attuned))
        
        ;; Update resonances count and record channeler interaction
        (map-set crystals crystal-id (merge crystal { resonances: (+ (get resonances crystal) u1) }))
        (map-set crystal-resonances resonance-key true)
        (update-channeler-stats tx-sender "resonate")
        (ok true)))

;; Report crystal discord
(define-public (report-discord (crystal-id uint))
    (let ((crystal (unwrap! (map-get? crystals crystal-id) (err err-crystal-shattered))))
        (asserts! (not (var-get nexus-dormant)) (err err-nexus-dormant))
        (asserts! (not (get cursed crystal)) (err err-crystal-cursed))
        
        ;; Increment discord count
        (map-set crystals crystal-id (merge crystal { discord: (+ (get discord crystal) u1) }))
        (ok true)))

;; Curse crystal (only channeler or crystal sage)
(define-public (curse-crystal (crystal-id uint))
    (let ((crystal (unwrap! (map-get? crystals crystal-id) (err err-crystal-shattered))))
        (asserts! (or 
            (is-eq tx-sender (get channeler crystal))
            (is-eq tx-sender crystal-sage))
            (err err-not-sage))
        
        (map-set crystals crystal-id (merge crystal { cursed: true }))
        (ok true)))

;; Find a random unattuned crystal
(define-public (find-random-crystal)
    (let ((current-seed (var-get mystic-seed))
          (total (var-get crystal-count)))
        
        (asserts! (not (var-get nexus-dormant)) (err err-nexus-dormant))
        
        ;; Update mystic seed
        (var-set mystic-seed (+ current-seed block-height))
        
        ;; Get random crystal ID
        (let ((random-id (mod current-seed total)))
            (ok (unwrap! (map-get? crystals random-id) (err err-crystal-shattered))))))

;; Read functions

;; Get crystal details if manifestation time reached
(define-read-only (get-crystal-details (crystal-id uint))
    (let ((crystal (unwrap! (map-get? crystals crystal-id) (err err-crystal-shattered))))
        (asserts! (not (get cursed crystal)) (err err-crystal-cursed))
        (if (>= block-height (get manifestation-height crystal))
            (ok {
                crystal: crystal,
                essence: (unwrap! (map-get? crystal-essence crystal-id) (err err-crystal-shattered))
            })
            (err err-still-manifesting))))

;; Get channeler statistics
(define-read-only (get-channeler-stats (channeler principal))
    (ok (default-to 
        { crystals-forged: u0, crystals-attuned: u0, resonances-cast: u0 }
        (map-get? channeler-interactions channeler))))

;; Get total number of crystals
(define-read-only (get-total-crystals)
    (ok (var-get crystal-count)))

;; Check if crystal is resonated by channeler
(define-read-only (is-crystal-resonated-by-channeler (crystal-id uint) (channeler principal))
    (ok (is-some (map-get? crystal-resonances {crystal-id: crystal-id, channeler: channeler}))))