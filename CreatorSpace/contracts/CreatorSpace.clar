;; CreatorSpace - Decentralized Content Creator Platform
;; A comprehensive blockchain-based platform that tracks content creation,
;; rewards creative work, and builds creator communities

;; Contract constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-tokens (err u105))
(define-constant err-content-not-public (err u106))
(define-constant err-invalid-duration (err u107))

;; Token constants
(define-constant token-name "CreatorSpace Inspiration Token")
(define-constant token-symbol "CIT")
(define-constant token-decimals u6)
(define-constant token-max-supply u600000000000) ;; 600k tokens with 6 decimals

;; Reward amounts (in micro-tokens)
(define-constant reward-content-publish u35000000) ;; 35 CIT
(define-constant reward-engagement u20000000) ;; 20 CIT
(define-constant reward-collaboration u75000000) ;; 75 CIT
(define-constant reward-milestone u90000000) ;; 90 CIT
(define-constant reward-community-support u45000000) ;; 45 CIT

;; Data variables
(define-data-var total-supply uint u0)
(define-data-var next-creator-id uint u1)
(define-data-var next-content-id uint u1)
(define-data-var next-collab-id uint u1)

;; Token balances
(define-map token-balances principal uint)

;; Content categories
(define-map content-categories
  uint
  {
    category-name: (string-ascii 32),
    content-type: (string-ascii 16), ;; "video", "audio", "text", "image"
    difficulty-level: uint, ;; 1-5
    audience-reach: uint, ;; 1-10
    monetization-potential: uint, ;; 1-5
    verified: bool
  }
)

;; Creator profiles
(define-map creator-profiles
  principal
  {
    username: (string-ascii 32),
    creator-type: (string-ascii 16), ;; "artist", "writer", "musician", "designer"
    content-published: uint,
    total-views: uint,
    total-likes: uint,
    collaborations: uint,
    community-contributions: uint,
    creator-level: uint, ;; 1-10
    reputation-score: uint,
    join-date: uint,
    last-activity: uint
  }
)

;; Content pieces
(define-map content-pieces
  uint
  {
    creator: principal,
    category-id: uint,
    content-title: (string-ascii 128),
    content-description: (string-ascii 400),
    content-hash: (optional (buff 32)),
    creation-time-hours: uint,
    difficulty-rating: uint, ;; 1-5
    views: uint,
    likes: uint,
    shares: uint,
    publication-date: uint,
    monetized: bool,
    public: bool
  }
)

;; Content engagement
(define-map content-engagement
  { content-id: uint, user: principal }
  {
    engagement-type: (string-ascii 8), ;; "like", "share", "comment"
    engagement-date: uint,
    interaction-quality: uint, ;; 1-10
    feedback-text: (string-ascii 200)
  }
)

;; Creator collaborations
(define-map collaborations
  uint
  {
    initiator: principal,
    collaborator: principal,
    project-title: (string-ascii 128),
    project-description: (string-ascii 400),
    collaboration-type: (string-ascii 16), ;; "co-create", "remix", "feature"
    start-date: uint,
    target-completion: uint,
    revenue-split: uint, ;; percentage for initiator
    status: (string-ascii 12), ;; "proposed", "active", "completed"
    final-content-id: (optional uint)
  }
)

;; Creator milestones
(define-map creator-milestones
  { creator: principal, milestone-type: (string-ascii 16) }
  {
    milestone-name: (string-ascii 64),
    target-metric: uint,
    current-progress: uint,
    achievement_date: (optional uint),
    badge-tier: (string-ascii 8), ;; "bronze", "silver", "gold"
    completed: bool
  }
)

;; Community challenges
(define-map community-challenges
  uint
  {
    organizer: principal,
    challenge-title: (string-ascii 64),
    challenge-theme: (string-ascii 32),
    challenge-description: (string-ascii 300),
    duration-days: uint,
    max-participants: uint,
    current-participants: uint,
    prize-pool: uint,
    start-date: uint,
    end-date: uint,
    active: bool
  }
)

;; Helper function to get or create creator profile
(define-private (get-or-create-profile (creator principal))
  (match (map-get? creator-profiles creator)
    profile profile
    {
      username: "",
      creator-type: "artist",
      content-published: u0,
      total-views: u0,
      total-likes: u0,
      collaborations: u0,
      community-contributions: u0,
      creator-level: u1,
      reputation-score: u100,
      join-date: stacks-block-height,
      last-activity: stacks-block-height
    }
  )
)

;; Token functions
(define-read-only (get-name)
  (ok token-name)
)

(define-read-only (get-symbol)
  (ok token-symbol)
)

(define-read-only (get-decimals)
  (ok token-decimals)
)

(define-read-only (get-balance (user principal))
  (ok (default-to u0 (map-get? token-balances user)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? token-balances recipient)))
    (new-balance (+ current-balance amount))
    (new-total-supply (+ (var-get total-supply) amount))
  )
    (asserts! (<= new-total-supply token-max-supply) err-invalid-input)
    (map-set token-balances recipient new-balance)
    (var-set total-supply new-total-supply)
    (ok amount)
  )
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (let (
    (sender-balance (default-to u0 (map-get? token-balances sender)))
  )
    (asserts! (is-eq tx-sender sender) err-unauthorized)
    (asserts! (>= sender-balance amount) err-insufficient-tokens)
    (try! (mint-tokens recipient amount))
    (map-set token-balances sender (- sender-balance amount))
    (print {action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
    (ok true)
  )
)

;; Content category management
(define-public (add-content-category (category-name (string-ascii 32)) (content-type (string-ascii 16))
                                    (difficulty-level uint) (audience-reach uint) (monetization-potential uint))
  (let (
    (category-id (var-get next-creator-id))
  )
    (asserts! (> (len category-name) u0) err-invalid-input)
    (asserts! (> (len content-type) u0) err-invalid-input)
    (asserts! (and (>= difficulty-level u1) (<= difficulty-level u5)) err-invalid-input)
    (asserts! (and (>= audience-reach u1) (<= audience-reach u10)) err-invalid-input)
    (asserts! (and (>= monetization-potential u1) (<= monetization-potential u5)) err-invalid-input)
    
    (map-set content-categories category-id {
      category-name: category-name,
      content-type: content-type,
      difficulty-level: difficulty-level,
      audience-reach: audience-reach,
      monetization-potential: monetization-potential,
      verified: false
    })
    
    (var-set next-creator-id (+ category-id u1))
    (print {action: "content-category-added", category-id: category-id, category-name: category-name})
    (ok category-id)
  )
)

;; Content publishing
(define-public (publish-content (category-id uint) (content-title (string-ascii 128))
                               (content-description (string-ascii 400)) (creation-time-hours uint)
                               (difficulty-rating uint) (public bool))
  (let (
    (content-id (var-get next-content-id))
    (category (unwrap! (map-get? content-categories category-id) err-not-found))
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len content-title) u0) err-invalid-input)
    (asserts! (> (len content-description) u0) err-invalid-input)
    (asserts! (> creation-time-hours u0) err-invalid-input)
    (asserts! (and (>= difficulty-rating u1) (<= difficulty-rating u5)) err-invalid-input)
    
    (map-set content-pieces content-id {
      creator: tx-sender,
      category-id: category-id,
      content-title: content-title,
      content-description: content-description,
      content-hash: none,
      creation-time-hours: creation-time-hours,
      difficulty-rating: difficulty-rating,
      views: u0,
      likes: u0,
      shares: u0,
      publication-date: stacks-block-height,
      monetized: false,
      public: public
    })
    
    ;; Update creator profile
    (map-set creator-profiles tx-sender
      (merge profile {
        content-published: (+ (get content-published profile) u1),
        creator-level: (+ (get creator-level profile) (/ difficulty-rating u5)),
        reputation-score: (+ (get reputation-score profile) u10),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award content publishing reward
    (try! (mint-tokens tx-sender reward-content-publish))
    
    ;; Bonus for high-effort content
    (if (>= creation-time-hours u10)
      (begin
        (try! (mint-tokens tx-sender u25000000)) ;; 25 CIT bonus
        true
      )
      true
    )
    
    (var-set next-content-id (+ content-id u1))
    (print {action: "content-published", content-id: content-id, creator: tx-sender, content-title: content-title})
    (ok content-id)
  )
)

;; Content engagement
(define-public (engage-with-content (content-id uint) (engagement-type (string-ascii 8))
                                   (interaction-quality uint) (feedback-text (string-ascii 200)))
  (let (
    (content (unwrap! (map-get? content-pieces content-id) err-not-found))
    (creator-profile (get-or-create-profile (get creator content)))
    (user-profile (get-or-create-profile tx-sender))
  )
    (asserts! (get public content) err-content-not-public)
    (asserts! (not (is-eq tx-sender (get creator content))) err-unauthorized)
    (asserts! (> (len engagement-type) u0) err-invalid-input)
    (asserts! (and (>= interaction-quality u1) (<= interaction-quality u10)) err-invalid-input)
    (asserts! (is-none (map-get? content-engagement {content-id: content-id, user: tx-sender})) err-already-exists)
    
    ;; Record engagement
    (map-set content-engagement {content-id: content-id, user: tx-sender} {
      engagement-type: engagement-type,
      engagement-date: stacks-block-height,
      interaction-quality: interaction-quality,
      feedback-text: feedback-text
    })
    
    ;; Update content metrics
    (let (
      (updated-content (if (is-eq engagement-type "like")
                         (merge content {
                           likes: (+ (get likes content) u1),
                           views: (+ (get views content) u1)
                         })
                         (if (is-eq engagement-type "share")
                           (merge content {
                             shares: (+ (get shares content) u1),
                             views: (+ (get views content) u1)
                           })
                           (merge content {views: (+ (get views content) u1)})
                         )))
    )
      (map-set content-pieces content-id updated-content)
      
      ;; Update creator profile
      (map-set creator-profiles (get creator content)
        (merge creator-profile {
          total-views: (+ (get total-views creator-profile) u1),
          total-likes: (+ (get total-likes creator-profile) 
                         (if (is-eq engagement-type "like") u1 u0)),
          reputation-score: (+ (get reputation-score creator-profile) u3)
        })
      )
    )
    
    ;; Award engagement rewards
    (try! (mint-tokens tx-sender reward-engagement))
    (try! (mint-tokens (get creator content) reward-engagement))
    
    ;; Update user profile
    (map-set creator-profiles tx-sender
      (merge user-profile {
        community-contributions: (+ (get community-contributions user-profile) u1),
        last-activity: stacks-block-height
      })
    )
    
    (print {action: "content-engagement", content-id: content-id, user: tx-sender, engagement-type: engagement-type})
    (ok true)
  )
)

;; Creator collaboration
(define-public (propose-collaboration (collaborator principal) (project-title (string-ascii 128))
                                     (project-description (string-ascii 400)) (collaboration-type (string-ascii 16))
                                     (target-completion uint) (revenue-split uint))
  (let (
    (collab-id (var-get next-collab-id))
    (initiator-profile (get-or-create-profile tx-sender))
    (collaborator-profile (get-or-create-profile collaborator))
  )
    (asserts! (not (is-eq tx-sender collaborator)) err-invalid-input)
    (asserts! (> (len project-title) u0) err-invalid-input)
    (asserts! (> (len project-description) u0) err-invalid-input)
    (asserts! (> target-completion stacks-block-height) err-invalid-input)
    (asserts! (<= revenue-split u100) err-invalid-input)
    
    (map-set collaborations collab-id {
      initiator: tx-sender,
      collaborator: collaborator,
      project-title: project-title,
      project-description: project-description,
      collaboration-type: collaboration-type,
      start-date: stacks-block-height,
      target-completion: target-completion,
      revenue-split: revenue-split,
      status: "proposed",
      final-content-id: none
    })
    
    ;; Update initiator profile
    (map-set creator-profiles tx-sender
      (merge initiator-profile {
        collaborations: (+ (get collaborations initiator-profile) u1),
        reputation-score: (+ (get reputation-score initiator-profile) u15),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award collaboration reward to initiator
    (try! (mint-tokens tx-sender reward-collaboration))
    
    (var-set next-collab-id (+ collab-id u1))
    (print {action: "collaboration-proposed", collab-id: collab-id, initiator: tx-sender, collaborator: collaborator})
    (ok collab-id)
  )
)

;; Accept collaboration
(define-public (accept-collaboration (collab-id uint))
  (let (
    (collaboration (unwrap! (map-get? collaborations collab-id) err-not-found))
    (collaborator-profile (get-or-create-profile tx-sender))
  )
    (asserts! (is-eq tx-sender (get collaborator collaboration)) err-unauthorized)
    (asserts! (is-eq (get status collaboration) "proposed") err-invalid-input)
    
    ;; Update collaboration status
    (map-set collaborations collab-id (merge collaboration {status: "active"}))
    
    ;; Update collaborator profile
    (map-set creator-profiles tx-sender
      (merge collaborator-profile {
        collaborations: (+ (get collaborations collaborator-profile) u1),
        reputation-score: (+ (get reputation-score collaborator-profile) u12),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award collaboration reward to collaborator
    (try! (mint-tokens tx-sender reward-collaboration))
    
    (print {action: "collaboration-accepted", collab-id: collab-id, collaborator: tx-sender})
    (ok true)
  )
)

;; Creator milestone tracking
(define-public (set-creator-milestone (milestone-type (string-ascii 16)) (milestone-name (string-ascii 64))
                                     (target-metric uint) (badge-tier (string-ascii 8)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len milestone-type) u0) err-invalid-input)
    (asserts! (> (len milestone-name) u0) err-invalid-input)
    (asserts! (> target-metric u0) err-invalid-input)
    (asserts! (is-none (map-get? creator-milestones {creator: tx-sender, milestone-type: milestone-type})) err-already-exists)
    
    (map-set creator-milestones {creator: tx-sender, milestone-type: milestone-type} {
      milestone-name: milestone-name,
      target-metric: target-metric,
      current-progress: u0,
      achievement_date: none,
      badge-tier: badge-tier,
      completed: false
    })
    
    ;; Update profile
    (map-set creator-profiles tx-sender (merge profile {last-activity: stacks-block-height}))
    
    (print {action: "creator-milestone-set", creator: tx-sender, milestone-type: milestone-type, target: target-metric})
    (ok true)
  )
)

;; Update milestone progress
(define-public (update-milestone-progress (milestone-type (string-ascii 16)) (progress-value uint))
  (let (
    (milestone (unwrap! (map-get? creator-milestones {creator: tx-sender, milestone-type: milestone-type}) err-not-found))
    (profile (get-or-create-profile tx-sender))
    (milestone-achieved (>= progress-value (get target-metric milestone)))
  )
    (asserts! (not (get completed milestone)) err-invalid-input)
    
    ;; Update milestone progress
    (map-set creator-milestones {creator: tx-sender, milestone-type: milestone-type}
      (merge milestone {
        current-progress: progress-value,
        achievement_date: (if milestone-achieved (some stacks-block-height) none),
        completed: milestone-achieved
      })
    )
    
    ;; Award milestone reward if achieved
    (if milestone-achieved
      (begin
        (try! (mint-tokens tx-sender reward-milestone))
        (map-set creator-profiles tx-sender
          (merge profile {
            reputation-score: (+ (get reputation-score profile) u25),
            last-activity: stacks-block-height
          })
        )
        true
      )
      (begin
        (map-set creator-profiles tx-sender (merge profile {last-activity: stacks-block-height}))
        true
      )
    )
    
    (print {action: "milestone-progress-updated", creator: tx-sender, milestone-type: milestone-type, achieved: milestone-achieved})
    (ok true)
  )
)

;; Community challenge creation
(define-public (create-community-challenge (challenge-title (string-ascii 64)) (challenge-theme (string-ascii 32))
                                          (challenge-description (string-ascii 300)) (duration-days uint)
                                          (max-participants uint) (prize-pool uint))
  (let (
    (challenge-id (var-get next-content-id)) ;; Reuse counter
    (organizer-profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len challenge-title) u0) err-invalid-input)
    (asserts! (> (len challenge-theme) u0) err-invalid-input)
    (asserts! (> duration-days u0) err-invalid-input)
    (asserts! (> max-participants u0) err-invalid-input)
    (asserts! (>= (get reputation-score organizer-profile) u200) err-unauthorized)
    
    (map-set community-challenges challenge-id {
      organizer: tx-sender,
      challenge-title: challenge-title,
      challenge-theme: challenge-theme,
      challenge-description: challenge-description,
      duration-days: duration-days,
      max-participants: max-participants,
      current-participants: u0,
      prize-pool: prize-pool,
      start-date: stacks-block-height,
      end-date: (+ stacks-block-height duration-days),
      active: true
    })
    
    ;; Update organizer profile
    (map-set creator-profiles tx-sender
      (merge organizer-profile {
        community-contributions: (+ (get community-contributions organizer-profile) u1),
        reputation-score: (+ (get reputation-score organizer-profile) u20),
        last-activity: stacks-block-height
      })
    )
    
    ;; Award community support reward
    (try! (mint-tokens tx-sender reward-community-support))
    
    (var-set next-content-id (+ challenge-id u1))
    (print {action: "community-challenge-created", challenge-id: challenge-id, organizer: tx-sender})
    (ok challenge-id)
  )
)

;; Read-only functions
(define-read-only (get-creator-profile (creator principal))
  (map-get? creator-profiles creator)
)

(define-read-only (get-content-category (category-id uint))
  (map-get? content-categories category-id)
)

(define-read-only (get-content-piece (content-id uint))
  (map-get? content-pieces content-id)
)

(define-read-only (get-content-engagement (content-id uint) (user principal))
  (map-get? content-engagement {content-id: content-id, user: user})
)

(define-read-only (get-collaboration (collab-id uint))
  (map-get? collaborations collab-id)
)

(define-read-only (get-creator-milestone (creator principal) (milestone-type (string-ascii 16)))
  (map-get? creator-milestones {creator: creator, milestone-type: milestone-type})
)

(define-read-only (get-community-challenge (challenge-id uint))
  (map-get? community-challenges challenge-id)
)

;; Admin functions
(define-public (verify-content-category (category-id uint))
  (let (
    (category (unwrap! (map-get? content-categories category-id) err-not-found))
  )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set content-categories category-id (merge category {verified: true}))
    (print {action: "content-category-verified", category-id: category-id})
    (ok true)
  )
)

(define-public (update-creator-username (new-username (string-ascii 32)))
  (let (
    (profile (get-or-create-profile tx-sender))
  )
    (asserts! (> (len new-username) u0) err-invalid-input)
    (map-set creator-profiles tx-sender (merge profile {username: new-username}))
    (print {action: "creator-username-updated", creator: tx-sender, username: new-username})
    (ok true)
  )
)