;; Merit Scoring System Contract
;; Handles transparent evaluation of scholarship applications based on multiple criteria

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-APPLICATION-NOT-FOUND (err u201))
(define-constant ERR-INVALID-SCORE (err u202))
(define-constant ERR-CRITERIA-NOT-FOUND (err u203))
(define-constant ERR-INVALID-WEIGHT (err u204))

;; Scoring criteria weights (out of 100)
(define-constant ACADEMIC-WEIGHT u40)
(define-constant EXTRACURRICULAR-WEIGHT u25)
(define-constant LEADERSHIP-WEIGHT u20)
(define-constant COMMUNITY-SERVICE-WEIGHT u15)

;; Score ranges
(define-constant MIN-SCORE u0)
(define-constant MAX-SCORE u100)
(define-constant PASSING-THRESHOLD u60)

;; Data Variables
(define-data-var evaluator-principal principal CONTRACT-OWNER)

;; Data Maps
(define-map merit-scores
  { application-id: uint }
  {
    academic-score: uint,
    extracurricular-score: uint,
    leadership-score: uint,
    community-service-score: uint,
    total-score: uint,
    evaluated-by: principal,
    evaluated-at: uint,
    is-final: bool
  }
)

(define-map scoring-criteria
  { criteria-type: (string-ascii 30) }
  {
    description: (string-ascii 500),
    max-points: uint,
    weight-percentage: uint,
    evaluation-guidelines: (string-ascii 1000)
  }
)

(define-map evaluator-permissions
  { evaluator: principal }
  { can-evaluate: bool, assigned-at: uint }
)

;; Initialize scoring criteria
(map-set scoring-criteria
  { criteria-type: "academic" }
  {
    description: "Academic performance including GPA, test scores, and academic achievements",
    max-points: u100,
    weight-percentage: ACADEMIC-WEIGHT,
    evaluation-guidelines: "GPA 4.0+ = 90-100pts, GPA 3.5-3.9 = 75-89pts, GPA 3.0-3.4 = 60-74pts, GPA 2.5-2.9 = 40-59pts, Below 2.5 = 0-39pts. Add bonus points for standardized test scores, academic awards, and research experience."
  }
)

(map-set scoring-criteria
  { criteria-type: "extracurricular" }
  {
    description: "Participation in clubs, sports, arts, and other activities",
    max-points: u100,
    weight-percentage: EXTRACURRICULAR-WEIGHT,
    evaluation-guidelines: "Leadership roles in activities = 80-100pts, Active participation in multiple activities = 60-79pts, Some participation = 40-59pts, Limited involvement = 20-39pts, No involvement = 0-19pts."
  }
)

(map-set scoring-criteria
  { criteria-type: "leadership" }
  {
    description: "Leadership experience and potential demonstrated through various roles",
    max-points: u100,
    weight-percentage: LEADERSHIP-WEIGHT,
    evaluation-guidelines: "Significant leadership roles with measurable impact = 85-100pts, Multiple leadership positions = 70-84pts, Some leadership experience = 50-69pts, Emerging leadership potential = 30-49pts, No demonstrated leadership = 0-29pts."
  }
)

(map-set scoring-criteria
  { criteria-type: "community-service" }
  {
    description: "Volunteer work and community involvement",
    max-points: u100,
    weight-percentage: COMMUNITY-SERVICE-WEIGHT,
    evaluation-guidelines: "Extensive volunteer work with leadership = 90-100pts, Regular volunteering = 70-89pts, Some volunteer experience = 50-69pts, Limited volunteering = 25-49pts, No volunteer work = 0-24pts."
  }
)

;; Read-only functions
(define-read-only (get-merit-score (application-id uint))
  (map-get? merit-scores { application-id: application-id })
)

(define-read-only (get-scoring-criteria (criteria-type (string-ascii 30)))
  (map-get? scoring-criteria { criteria-type: criteria-type })
)

(define-read-only (get-all-criteria)
  (list
    (unwrap-panic (get-scoring-criteria "academic"))
    (unwrap-panic (get-scoring-criteria "extracurricular"))
    (unwrap-panic (get-scoring-criteria "leadership"))
    (unwrap-panic (get-scoring-criteria "community-service"))
  )
)

(define-read-only (calculate-weighted-score
  (academic uint)
  (extracurricular uint)
  (leadership uint)
  (community-service uint))
  (let (
    (academic-weighted (/ (* academic ACADEMIC-WEIGHT) u100))
    (extracurricular-weighted (/ (* extracurricular EXTRACURRICULAR-WEIGHT) u100))
    (leadership-weighted (/ (* leadership LEADERSHIP-WEIGHT) u100))
    (community-weighted (/ (* community-service COMMUNITY-SERVICE-WEIGHT) u100))
  )
    (+ academic-weighted extracurricular-weighted leadership-weighted community-weighted)
  )
)

(define-read-only (is-passing-score (total-score uint))
  (>= total-score PASSING-THRESHOLD)
)

(define-read-only (get-score-grade (total-score uint))
  (if (>= total-score u90)
    "A"
    (if (>= total-score u80)
      "B"
      (if (>= total-score u70)
        "C"
        (if (>= total-score u60)
          "D"
          "F"
        )
      )
    )
  )
)

(define-read-only (can-evaluate (evaluator principal))
  (default-to false
    (get can-evaluate (map-get? evaluator-permissions { evaluator: evaluator })))
)

;; Public functions
(define-public (evaluate-application
  (application-id uint)
  (academic-score uint)
  (extracurricular-score uint)
  (leadership-score uint)
  (community-service-score uint))
  (let (
    (total-score (calculate-weighted-score academic-score extracurricular-score leadership-score community-service-score))
  )
    (asserts! (can-evaluate tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (<= academic-score MAX-SCORE) (>= academic-score MIN-SCORE)) ERR-INVALID-SCORE)
    (asserts! (and (<= extracurricular-score MAX-SCORE) (>= extracurricular-score MIN-SCORE)) ERR-INVALID-SCORE)
    (asserts! (and (<= leadership-score MAX-SCORE) (>= leadership-score MIN-SCORE)) ERR-INVALID-SCORE)
    (asserts! (and (<= community-service-score MAX-SCORE) (>= community-service-score MIN-SCORE)) ERR-INVALID-SCORE)

    (map-set merit-scores
      { application-id: application-id }
      {
        academic-score: academic-score,
        extracurricular-score: extracurricular-score,
        leadership-score: leadership-score,
        community-service-score: community-service-score,
        total-score: total-score,
        evaluated-by: tx-sender,
        evaluated-at: block-height,
        is-final: false
      }
    )

    (ok total-score)
  )
)

(define-public (finalize-score (application-id uint))
  (let ((score-data (unwrap! (get-merit-score application-id) ERR-APPLICATION-NOT-FOUND)))
    (asserts! (can-evaluate tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get evaluated-by score-data) tx-sender) ERR-NOT-AUTHORIZED)

    (map-set merit-scores
      { application-id: application-id }
      (merge score-data { is-final: true })
    )

    (ok true)
  )
)

(define-public (update-score-component
  (application-id uint)
  (criteria-type (string-ascii 30))
  (new-score uint))
  (let (
    (current-scores (unwrap! (get-merit-score application-id) ERR-APPLICATION-NOT-FOUND))
    (criteria (unwrap! (get-scoring-criteria criteria-type) ERR-CRITERIA-NOT-FOUND))
  )
    (asserts! (can-evaluate tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-final current-scores)) ERR-NOT-AUTHORIZED)
    (asserts! (and (<= new-score MAX-SCORE) (>= new-score MIN-SCORE)) ERR-INVALID-SCORE)

    (let (
      (updated-scores
        (if (is-eq criteria-type "academic")
          (merge current-scores { academic-score: new-score })
          (if (is-eq criteria-type "extracurricular")
            (merge current-scores { extracurricular-score: new-score })
            (if (is-eq criteria-type "leadership")
              (merge current-scores { leadership-score: new-score })
              (if (is-eq criteria-type "community-service")
                (merge current-scores { community-service-score: new-score })
                current-scores
              )
            )
          )
        )
      )
      (new-total (calculate-weighted-score
        (get academic-score updated-scores)
        (get extracurricular-score updated-scores)
        (get leadership-score updated-scores)
        (get community-service-score updated-scores)))
    )
      (map-set merit-scores
        { application-id: application-id }
        (merge updated-scores {
          total-score: new-total,
          evaluated-at: block-height
        })
      )

      (ok new-total)
    )
  )
)

(define-public (batch-evaluate-applications (evaluations (list 20 { application-id: uint, academic: uint, extracurricular: uint, leadership: uint, community-service: uint })))
  (let (
    (results (map evaluate-single-application evaluations))
  )
    (ok results)
  )
)

(define-private (evaluate-single-application (evaluation { application-id: uint, academic: uint, extracurricular: uint, leadership: uint, community-service: uint }))
  (evaluate-application
    (get application-id evaluation)
    (get academic evaluation)
    (get extracurricular evaluation)
    (get leadership evaluation)
    (get community-service evaluation)
  )
)

;; Administrative functions
(define-public (add-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set evaluator-permissions
      { evaluator: evaluator }
      { can-evaluate: true, assigned-at: block-height }
    )

    (ok true)
  )
)

(define-public (remove-evaluator (evaluator principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-set evaluator-permissions
      { evaluator: evaluator }
      { can-evaluate: false, assigned-at: block-height }
    )

    (ok true)
  )
)

(define-public (update-scoring-criteria
  (criteria-type (string-ascii 30))
  (description (string-ascii 500))
  (max-points uint)
  (weight-percentage uint)
  (evaluation-guidelines (string-ascii 1000)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (<= weight-percentage u100) ERR-INVALID-WEIGHT)
    (asserts! (<= max-points u100) ERR-INVALID-SCORE)

    (map-set scoring-criteria
      { criteria-type: criteria-type }
      {
        description: description,
        max-points: max-points,
        weight-percentage: weight-percentage,
        evaluation-guidelines: evaluation-guidelines
      }
    )

    (ok true)
  )
)

(define-public (reset-application-score (application-id uint))
  (let ((score-data (unwrap! (get-merit-score application-id) ERR-APPLICATION-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    (map-delete merit-scores { application-id: application-id })

    (ok true)
  )
)

;; Initialize contract owner as evaluator
(map-set evaluator-permissions
  { evaluator: CONTRACT-OWNER }
  { can-evaluate: true, assigned-at: u0 }
)
