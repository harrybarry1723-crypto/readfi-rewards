;; ReadFi - Blockchain Literacy Rewards System
;; A comprehensive smart contract for tokenizing education completion

;; =============================================================================
;; CONSTANTS & ERROR CODES
;; =============================================================================

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u401))
(define-constant ERR_COURSE_NOT_FOUND (err u404))
(define-constant ERR_NOT_ENROLLED (err u403))
(define-constant ERR_ALREADY_ENROLLED (err u409))
(define-constant ERR_INSUFFICIENT_PAYMENT (err u402))
(define-constant ERR_COURSE_INACTIVE (err u410))
(define-constant ERR_LESSON_ALREADY_COMPLETED (err u411))
(define-constant ERR_INVALID_SCORE (err u412))
(define-constant ERR_COURSE_NOT_COMPLETED (err u413))
(define-constant ERR_CERTIFICATE_ALREADY_ISSUED (err u414))
(define-constant ERR_INVALID_DIFFICULTY (err u415))
(define-constant ERR_INVALID_LESSON_COUNT (err u416))
(define-constant ERR_INVALID_REWARD_AMOUNT (err u417))

;; Token constants
(define-constant LITERACY_TOKEN_NAME "LITERACY")
(define-constant LITERACY_TOKEN_SYMBOL "LIT")
(define-constant LITERACY_TOKEN_DECIMALS u6)
(define-constant TOTAL_SUPPLY u1000000000000) ;; 1 million tokens with 6 decimals

;; Achievement levels
(define-constant BRONZE_THRESHOLD u1000)
(define-constant SILVER_THRESHOLD u5000) 
(define-constant GOLD_THRESHOLD u15000)
(define-constant PERFECT_SCORE u100)
(define-constant STREAK_BONUS_THRESHOLD u7)

;; =============================================================================
;; DATA VARIABLES
;; =============================================================================

(define-data-var next-course-id uint u1)
(define-data-var next-certificate-id uint u1)
(define-data-var total-literacy-tokens uint u0)
(define-data-var platform-fee-percentage uint u5) ;; 5% platform fee

;; =============================================================================
;; DATA MAPS
;; =============================================================================

;; Course information
(define-map courses uint {
    title: (string-utf8 256),
    description: (string-utf8 512),
    instructor: principal,
    price: uint,
    difficulty: uint, ;; 1=Beginner, 2=Intermediate, 3=Advanced, 4=Expert
    total-lessons: uint,
    reward-amount: uint,
    created-at: uint,
    is-active: bool,
    total-enrollments: uint,
    average-rating: uint
})

;; Student enrollment and progress
(define-map student-progress {course-id: uint, student: principal} {
    enrolled-at: uint,
    lessons-completed: uint,
    quiz-scores: (list 50 uint),
    total-score: uint,
    completion-percentage: uint,
    completed-at: (optional uint),
    certificate-issued: bool,
    rating: uint
})

;; User profiles and achievements
(define-map user-profiles principal {
    total-tokens-earned: uint,
    courses-completed: uint,
    current-streak: uint,
    best-streak: uint,
    last-activity: uint,
    achievement-level: (string-ascii 20),
    reputation-score: uint,
    join-date: uint,
    referral-count: uint
})

;; LITERACY token balances
(define-map token-balances principal uint)

;; Digital certificates
(define-map certificates uint {
    course-id: uint,
    student: principal,
    issued-at: uint,
    final-score: uint,
    certificate-hash: (string-ascii 64)
})

;; Course ratings
(define-map course-ratings {course-id: uint, student: principal} uint)

;; Leaderboard data
(define-map monthly-leaderboard {month: uint, rank: uint} {
    user: principal,
    tokens-earned: uint,
    courses-completed: uint
})

;; Instructor earnings
(define-map instructor-earnings principal uint)

;; =============================================================================
;; PRIVATE FUNCTIONS
;; =============================================================================

;; Calculate bonus tokens based on performance
(define-private (calculate-bonus-tokens (base-reward uint) (score uint) (streak uint))
    (let (
        (perfect-bonus (if (is-eq score PERFECT_SCORE) (/ (* base-reward u25) u100) u0))
        (streak-bonus (if (>= streak STREAK_BONUS_THRESHOLD) (/ (* base-reward u10) u100) u0))
    )
    (+ perfect-bonus streak-bonus))
)

;; Calculate achievement level based on total tokens
(define-private (get-achievement-level (tokens uint))
    (if (>= tokens GOLD_THRESHOLD)
        "Platinum"
        (if (>= tokens SILVER_THRESHOLD)
            "Gold"
            (if (>= tokens BRONZE_THRESHOLD)
                "Silver"
                "Bronze"
            )
        )
    )
)

;; Update user streak
(define-private (update-user-streak (user principal))
    (let (
        (profile (default-to {
            total-tokens-earned: u0,
            courses-completed: u0,
            current-streak: u0,
            best-streak: u0,
            last-activity: u0,
            achievement-level: "Bronze",
            reputation-score: u0,
            join-date: stacks-block-height,
            referral-count: u0
        } (map-get? user-profiles user)))
        (current-time stacks-block-height)
        (last-activity (get last-activity profile))
        (current-streak (get current-streak profile))
        (new-streak (if (<= (- current-time last-activity) u144) ;; ~1 day in blocks
                       (+ current-streak u1)
                       u1))
    )
    (map-set user-profiles user
        (merge profile {
            current-streak: new-streak,
            best-streak: (if (> new-streak (get best-streak profile)) new-streak (get best-streak profile)),
            last-activity: current-time
        })
    )
    new-streak)
)

;; Generate certificate hash
(define-private (generate-certificate-hash (course-id uint) (student principal) (score uint))
    ;; Simplified hash generation - returns a fixed-length string based on inputs
    "CERTIFICATE-VERIFIED"
)

;; =============================================================================
;; PUBLIC FUNCTIONS - COURSE MANAGEMENT
;; =============================================================================

;; Create a new course
(define-public (create-course 
    (title (string-utf8 256))
    (description (string-utf8 512))
    (price uint)
    (difficulty uint)
    (total-lessons uint)
    (reward-amount uint)
)
    (let (
        (course-id (var-get next-course-id))
    )
    (asserts! (and (> difficulty u0) (<= difficulty u4)) ERR_INVALID_DIFFICULTY)
    (asserts! (and (> total-lessons u0) (<= total-lessons u50)) ERR_INVALID_LESSON_COUNT)
    (asserts! (and (>= reward-amount u100) (<= reward-amount u10000)) ERR_INVALID_REWARD_AMOUNT)
    
    (map-set courses course-id {
        title: title,
        description: description,
        instructor: tx-sender,
        price: price,
        difficulty: difficulty,
        total-lessons: total-lessons,
        reward-amount: reward-amount,
        created-at: stacks-block-height,
        is-active: true,
        total-enrollments: u0,
        average-rating: u0
    })
    
    (var-set next-course-id (+ course-id u1))
    (ok course-id))
)

;; Update course status
(define-public (toggle-course-status (course-id uint))
    (let (
        (course (unwrap! (map-get? courses course-id) ERR_COURSE_NOT_FOUND))
    )
    (asserts! (is-eq (get instructor course) tx-sender) ERR_NOT_AUTHORIZED)
    
    (map-set courses course-id
        (merge course { is-active: (not (get is-active course)) })
    )
    (ok (not (get is-active course))))
)

;; =============================================================================
;; PUBLIC FUNCTIONS - ENROLLMENT & PROGRESS
;; =============================================================================

;; Enroll in a course
(define-public (enroll-in-course (course-id uint))
    (let (
        (course (unwrap! (map-get? courses course-id) ERR_COURSE_NOT_FOUND))
        (existing-progress (map-get? student-progress {course-id: course-id, student: tx-sender}))
    )
    (asserts! (get is-active course) ERR_COURSE_INACTIVE)
    (asserts! (is-none existing-progress) ERR_ALREADY_ENROLLED)
    (asserts! (>= (stx-get-balance tx-sender) (get price course)) ERR_INSUFFICIENT_PAYMENT)
    
    ;; Transfer payment to instructor (minus platform fee)
    (let (
        (platform-fee (/ (* (get price course) (var-get platform-fee-percentage)) u100))
        (instructor-payment (- (get price course) platform-fee))
    )
    (try! (stx-transfer? instructor-payment tx-sender (get instructor course)))
    (try! (stx-transfer? platform-fee tx-sender CONTRACT_OWNER))
    )
    
    ;; Initialize user profile if first enrollment
    (if (is-none (map-get? user-profiles tx-sender))
        (map-set user-profiles tx-sender {
            total-tokens-earned: u0,
            courses-completed: u0,
            current-streak: u0,
            best-streak: u0,
            last-activity: stacks-block-height,
            achievement-level: "Bronze",
            reputation-score: u0,
            join-date: stacks-block-height,
            referral-count: u0
        })
        true
    )
    
    ;; Create enrollment record
    (map-set student-progress {course-id: course-id, student: tx-sender} {
        enrolled-at: stacks-block-height,
        lessons-completed: u0,
        quiz-scores: (list),
        total-score: u0,
        completion-percentage: u0,
        completed-at: none,
        certificate-issued: false,
        rating: u0
    })
    
    ;; Update course enrollment count
    (map-set courses course-id
        (merge course { total-enrollments: (+ (get total-enrollments course) u1) })
    )
    
    (ok true))
)

;; Complete a lesson with quiz score
(define-public (complete-lesson (course-id uint) (lesson-id uint) (score uint))
    (let (
        (course (unwrap! (map-get? courses course-id) ERR_COURSE_NOT_FOUND))
        (progress (unwrap! (map-get? student-progress {course-id: course-id, student: tx-sender}) ERR_NOT_ENROLLED))
        (current-scores (get quiz-scores progress))
    )
    (asserts! (and (> score u0) (<= score u100)) ERR_INVALID_SCORE)
    (asserts! (< lesson-id (get total-lessons course)) ERR_COURSE_NOT_FOUND)
    
    ;; Check if lesson already completed
    (asserts! (<= (len current-scores) lesson-id) ERR_LESSON_ALREADY_COMPLETED)
    
    (let (
        (new-scores (unwrap! (as-max-len? (append current-scores score) u50) ERR_INVALID_LESSON_COUNT))
        (lessons-completed (+ (get lessons-completed progress) u1))
        (new-total-score (+ (get total-score progress) score))
        (completion-percentage (/ (* lessons-completed u100) (get total-lessons course)))
        (is-completed (is-eq lessons-completed (get total-lessons course)))
    )
    
    ;; Update progress
    (map-set student-progress {course-id: course-id, student: tx-sender}
        (merge progress {
            lessons-completed: lessons-completed,
            quiz-scores: new-scores,
            total-score: new-total-score,
            completion-percentage: completion-percentage,
            completed-at: (if is-completed (some stacks-block-height) none)
        })
    )
    
    ;; Award tokens if course completed
    (if is-completed
        (begin 
            (try! (award-completion-tokens course-id))
            (ok completion-percentage)
        )
        (ok completion-percentage)
    )))
)

;; Award tokens for course completion
(define-private (award-completion-tokens (course-id uint))
    (let (
        (course (unwrap! (map-get? courses course-id) ERR_COURSE_NOT_FOUND))
        (progress (unwrap! (map-get? student-progress {course-id: course-id, student: tx-sender}) ERR_NOT_ENROLLED))
        (user-profile (unwrap! (map-get? user-profiles tx-sender) ERR_NOT_AUTHORIZED))
        (average-score (/ (get total-score progress) (get lessons-completed progress)))
        (current-streak (update-user-streak tx-sender))
        (base-reward (get reward-amount course))
        (bonus-tokens (calculate-bonus-tokens base-reward average-score current-streak))
        (total-reward (+ base-reward bonus-tokens))
        (current-balance (default-to u0 (map-get? token-balances tx-sender)))
    )
    
    ;; Award LITERACY tokens
    (map-set token-balances tx-sender (+ current-balance total-reward))
    (var-set total-literacy-tokens (+ (var-get total-literacy-tokens) total-reward))
    
    ;; Update user profile
    (let (
        (new-total-tokens (+ (get total-tokens-earned user-profile) total-reward))
        (new-achievement-level (get-achievement-level new-total-tokens))
    )
    (map-set user-profiles tx-sender
        (merge user-profile {
            total-tokens-earned: new-total-tokens,
            courses-completed: (+ (get courses-completed user-profile) u1),
            achievement-level: new-achievement-level,
            reputation-score: (+ (get reputation-score user-profile) (* average-score u10))
        })
    )
    )
    
    (ok total-reward))
)

;; =============================================================================
;; PUBLIC FUNCTIONS - CERTIFICATES
;; =============================================================================

;; Issue completion certificate
(define-public (issue-certificate (course-id uint))
    (let (
        (progress (unwrap! (map-get? student-progress {course-id: course-id, student: tx-sender}) ERR_NOT_ENROLLED))
        (course (unwrap! (map-get? courses course-id) ERR_COURSE_NOT_FOUND))
        (certificate-id (var-get next-certificate-id))
    )
    (asserts! (is-some (get completed-at progress)) ERR_COURSE_NOT_COMPLETED)
    (asserts! (not (get certificate-issued progress)) ERR_CERTIFICATE_ALREADY_ISSUED)
    
    (let (
        (final-score (/ (get total-score progress) (get lessons-completed progress)))
        (cert-hash (generate-certificate-hash course-id tx-sender final-score))
    )
    
    ;; Create certificate record
    (map-set certificates certificate-id {
        course-id: course-id,
        student: tx-sender,
        issued-at: stacks-block-height,
        final-score: final-score,
        certificate-hash: cert-hash
    })
    
    ;; Update progress to mark certificate issued
    (map-set student-progress {course-id: course-id, student: tx-sender}
        (merge progress { certificate-issued: true })
    )
    
    (var-set next-certificate-id (+ certificate-id u1))
    (ok certificate-id)))
)

;; =============================================================================
;; PUBLIC FUNCTIONS - RATINGS & FEEDBACK
;; =============================================================================

;; Rate a completed course
(define-public (rate-course (course-id uint) (rating uint))
    (let (
        (progress (unwrap! (map-get? student-progress {course-id: course-id, student: tx-sender}) ERR_NOT_ENROLLED))
        (course (unwrap! (map-get? courses course-id) ERR_COURSE_NOT_FOUND))
    )
    (asserts! (is-some (get completed-at progress)) ERR_COURSE_NOT_COMPLETED)
    (asserts! (and (>= rating u1) (<= rating u5)) ERR_INVALID_SCORE)
    
    ;; Store individual rating
    (map-set course-ratings {course-id: course-id, student: tx-sender} rating)
    
    ;; Update progress with rating
    (map-set student-progress {course-id: course-id, student: tx-sender}
        (merge progress { rating: rating })
    )
    
    (ok true))
)

;; =============================================================================
;; PUBLIC FUNCTIONS - TOKEN OPERATIONS
;; =============================================================================

;; Transfer LITERACY tokens between users
(define-public (transfer-tokens (amount uint) (recipient principal))
    (let (
        (sender-balance (default-to u0 (map-get? token-balances tx-sender)))
        (recipient-balance (default-to u0 (map-get? token-balances recipient)))
    )
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_PAYMENT)
    
    (map-set token-balances tx-sender (- sender-balance amount))
    (map-set token-balances recipient (+ recipient-balance amount))
    
    (ok true))
)

;; =============================================================================
;; READ-ONLY FUNCTIONS
;; =============================================================================

;; Get course information
(define-read-only (get-course (course-id uint))
    (map-get? courses course-id)
)

;; Get student progress
(define-read-only (get-student-progress (course-id uint) (student principal))
    (map-get? student-progress {course-id: course-id, student: student})
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles user)
)

;; Get token balance
(define-read-only (get-token-balance (user principal))
    (default-to u0 (map-get? token-balances user))
)

;; Get certificate information
(define-read-only (get-certificate (certificate-id uint))
    (map-get? certificates certificate-id)
)

;; Get course rating
(define-read-only (get-course-rating (course-id uint) (student principal))
    (map-get? course-ratings {course-id: course-id, student: student})
)

;; Get instructor earnings
(define-read-only (get-instructor-earnings (instructor principal))
    (default-to u0 (map-get? instructor-earnings instructor))
)

;; Get next course ID
(define-read-only (get-next-course-id)
    (var-get next-course-id)
)

;; Get total LITERACY tokens in circulation
(define-read-only (get-total-tokens)
    (var-get total-literacy-tokens)
)

;; Get platform statistics
(define-read-only (get-platform-stats)
    {
        total-courses: (- (var-get next-course-id) u1),
        total-certificates: (- (var-get next-certificate-id) u1),
        total-literacy-tokens: (var-get total-literacy-tokens),
        platform-fee: (var-get platform-fee-percentage)
    }
)

