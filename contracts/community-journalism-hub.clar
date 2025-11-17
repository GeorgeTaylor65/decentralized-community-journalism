;; Community Journalism Hub
;; Decentralized platform for hyperlocal news coverage through citizen journalists

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_JOURNALIST_NOT_FOUND (err u101))
(define-constant ERR_STORY_NOT_FOUND (err u102))
(define-constant ERR_INVALID_DATA (err u103))
(define-constant ERR_ALREADY_EXISTS (err u104))
(define-constant ERR_INSUFFICIENT_FUNDS (err u105))
(define-constant ERR_INVALID_STATUS (err u106))

;; Data Variables
(define-data-var total-journalists uint u0)
(define-data-var total-stories uint u0)
(define-data-var total-published uint u0)
(define-data-var total-funding uint u0)
(define-data-var next-training-id uint u1)

;; Data Maps
(define-map journalist-registry principal {
    name: (string-ascii 50),
    registered-at: uint,
    stories-completed: uint,
    reputation-score: uint,
    verified: bool,
    specialization: (string-ascii 50),
    active: bool
})

(define-map story-proposals uint {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    assigned-journalist: (optional principal),
    funding-amount: uint,
    funding-goal: uint,
    created-at: uint,
    status: (string-ascii 20),
    priority-votes: uint,
    published-at: (optional uint)
})

(define-map story-content uint {
    story-id: uint,
    content-hash: (string-ascii 64),
    author: principal,
    editor: (optional principal),
    published-at: uint,
    view-count: uint
})

(define-map story-funding {story-id: uint, funder: principal} uint)

(define-map training-programs uint {
    title: (string-ascii 100),
    instructor: principal,
    capacity: uint,
    enrolled: uint,
    start-date: uint,
    program-type: (string-ascii 30),
    active: bool
})

(define-map program-enrollments {program-id: uint, participant: principal} bool)

(define-map community-votes {story-id: uint, voter: principal} bool)

(define-map editorial-reviews uint {
    story-id: uint,
    reviewer: principal,
    approved: bool,
    feedback: (string-ascii 200),
    reviewed-at: uint
})

;; Read-only functions
(define-read-only (get-journalist (journalist principal))
    (map-get? journalist-registry journalist)
)

(define-read-only (get-story (story-id uint))
    (map-get? story-proposals story-id)
)

(define-read-only (get-story-content (story-id uint))
    (map-get? story-content story-id)
)

(define-read-only (get-training-program (program-id uint))
    (map-get? training-programs program-id)
)

(define-read-only (get-total-journalists)
    (var-get total-journalists)
)

(define-read-only (get-total-stories)
    (var-get total-stories)
)

(define-read-only (get-total-published)
    (var-get total-published)
)

(define-read-only (has-voted (story-id uint) (voter principal))
    (default-to false (map-get? community-votes {story-id: story-id, voter: voter}))
)

(define-read-only (get-funding-contribution (story-id uint) (funder principal))
    (default-to u0 (map-get? story-funding {story-id: story-id, funder: funder}))
)

(define-read-only (is-enrolled (program-id uint) (participant principal))
    (default-to false (map-get? program-enrollments {program-id: program-id, participant: participant}))
)

;; Public functions

;; Register as citizen journalist
(define-public (register-journalist
    (name (string-ascii 50))
    (specialization (string-ascii 50)))
    (begin
        (asserts! (is-none (map-get? journalist-registry tx-sender)) ERR_ALREADY_EXISTS)
        (map-set journalist-registry tx-sender {
            name: name,
            registered-at: stacks-block-height,
            stories-completed: u0,
            reputation-score: u50,
            verified: false,
            specialization: specialization,
            active: true
        })
        (var-set total-journalists (+ (var-get total-journalists) u1))
        (ok true)
    )
)

;; Propose a story for coverage
(define-public (propose-story
    (title (string-ascii 100))
    (description (string-ascii 500))
    (funding-goal uint))
    (begin
        (asserts! (> funding-goal u0) ERR_INVALID_DATA)
        (let ((story-id (+ (var-get total-stories) u1)))
            (map-set story-proposals story-id {
                title: title,
                description: description,
                proposer: tx-sender,
                assigned-journalist: none,
                funding-amount: u0,
                funding-goal: funding-goal,
                created-at: stacks-block-height,
                status: "proposed",
                priority-votes: u0,
                published-at: none
            })
            (var-set total-stories story-id)
            (ok story-id)
        )
    )
)

;; Vote to prioritize a story
(define-public (vote-for-story (story-id uint))
    (let ((story (unwrap! (map-get? story-proposals story-id) ERR_STORY_NOT_FOUND)))
        (asserts! (not (has-voted story-id tx-sender)) ERR_ALREADY_EXISTS)
        
        (map-set story-proposals story-id (merge story {
            priority-votes: (+ (get priority-votes story) u1)
        }))
        
        (map-set community-votes {story-id: story-id, voter: tx-sender} true)
        (ok true)
    )
)

;; Fund a story investigation
(define-public (fund-story (story-id uint) (amount uint))
    (let (
        (story (unwrap! (map-get? story-proposals story-id) ERR_STORY_NOT_FOUND))
        (current-contribution (get-funding-contribution story-id tx-sender))
    )
        (asserts! (> amount u0) ERR_INVALID_DATA)
        
        (map-set story-proposals story-id (merge story {
            funding-amount: (+ (get funding-amount story) amount)
        }))
        
        (map-set story-funding {story-id: story-id, funder: tx-sender}
            (+ current-contribution amount)
        )
        
        (var-set total-funding (+ (var-get total-funding) amount))
        (ok true)
    )
)

;; Assign journalist to story
(define-public (assign-story (story-id uint) (journalist principal))
    (let ((story (unwrap! (map-get? story-proposals story-id) ERR_STORY_NOT_FOUND)))
        (asserts! (is-some (map-get? journalist-registry journalist)) ERR_JOURNALIST_NOT_FOUND)
        (asserts! (is-eq (get status story) "proposed") ERR_INVALID_STATUS)
        (asserts! (is-eq tx-sender (get proposer story)) ERR_UNAUTHORIZED)
        
        (map-set story-proposals story-id (merge story {
            assigned-journalist: (some journalist),
            status: "assigned"
        }))
        (ok true)
    )
)

;; Submit story content
(define-public (submit-story (story-id uint) (content-hash (string-ascii 64)))
    (let (
        (story (unwrap! (map-get? story-proposals story-id) ERR_STORY_NOT_FOUND))
        (journalist-data (unwrap! (map-get? journalist-registry tx-sender) ERR_JOURNALIST_NOT_FOUND))
    )
        (asserts! (is-eq (some tx-sender) (get assigned-journalist story)) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status story) "assigned") ERR_INVALID_STATUS)
        
        (map-set story-content story-id {
            story-id: story-id,
            content-hash: content-hash,
            author: tx-sender,
            editor: none,
            published-at: stacks-block-height,
            view-count: u0
        })
        
        (map-set story-proposals story-id (merge story {
            status: "submitted"
        }))
        
        (ok true)
    )
)

;; Editorial review
(define-public (review-story (story-id uint) (approved bool) (feedback (string-ascii 200)))
    (let ((story (unwrap! (map-get? story-proposals story-id) ERR_STORY_NOT_FOUND)))
        (asserts! (is-eq (get status story) "submitted") ERR_INVALID_STATUS)
        
        (map-set editorial-reviews story-id {
            story-id: story-id,
            reviewer: tx-sender,
            approved: approved,
            feedback: feedback,
            reviewed-at: stacks-block-height
        })
        
        (if approved
            (begin
                (map-set story-proposals story-id (merge story {
                    status: "published",
                    published-at: (some stacks-block-height)
                }))
                (var-set total-published (+ (var-get total-published) u1))
                (try! (update-journalist-stats (unwrap-panic (get assigned-journalist story))))
                (ok true)
            )
            (begin
                (map-set story-proposals story-id (merge story {
                    status: "revision"
                }))
                (ok true)
            )
        )
    )
)

;; Create training program
(define-public (create-training-program
    (title (string-ascii 100))
    (capacity uint)
    (program-type (string-ascii 30)))
    (begin
        (asserts! (> capacity u0) ERR_INVALID_DATA)
        (let ((program-id (var-get next-training-id)))
            (map-set training-programs program-id {
                title: title,
                instructor: tx-sender,
                capacity: capacity,
                enrolled: u0,
                start-date: stacks-block-height,
                program-type: program-type,
                active: true
            })
            (var-set next-training-id (+ program-id u1))
            (ok program-id)
        )
    )
)

;; Enroll in training
(define-public (enroll-in-training (program-id uint))
    (let ((program (unwrap! (map-get? training-programs program-id) ERR_STORY_NOT_FOUND)))
        (asserts! (get active program) ERR_INVALID_STATUS)
        (asserts! (< (get enrolled program) (get capacity program)) ERR_INVALID_DATA)
        (asserts! (not (is-enrolled program-id tx-sender)) ERR_ALREADY_EXISTS)
        
        (map-set training-programs program-id (merge program {
            enrolled: (+ (get enrolled program) u1)
        }))
        
        (map-set program-enrollments {program-id: program-id, participant: tx-sender} true)
        (ok true)
    )
)

;; Verify journalist (admin only)
(define-public (verify-journalist (journalist principal))
    (let ((journalist-data (unwrap! (map-get? journalist-registry journalist) ERR_JOURNALIST_NOT_FOUND)))
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        
        (map-set journalist-registry journalist (merge journalist-data {
            verified: true
        }))
        (ok true)
    )
)

;; Update story view count
(define-public (increment-views (story-id uint))
    (let ((content (unwrap! (map-get? story-content story-id) ERR_STORY_NOT_FOUND)))
        (map-set story-content story-id (merge content {
            view-count: (+ (get view-count content) u1)
        }))
        (ok true)
    )
)

;; Private functions

(define-private (update-journalist-stats (journalist principal))
    (let ((journalist-data (unwrap! (map-get? journalist-registry journalist) ERR_JOURNALIST_NOT_FOUND)))
        (map-set journalist-registry journalist (merge journalist-data {
            stories-completed: (+ (get stories-completed journalist-data) u1),
            reputation-score: (if (< (get reputation-score journalist-data) u100)
                (+ (get reputation-score journalist-data) u5)
                u100
            )
        }))
        (ok true)
    )
)

