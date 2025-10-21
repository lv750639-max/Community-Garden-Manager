;; Plot Coordinator Contract
;; Manage garden plot assignments and availability

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_INVALID_PARAMS (err u102))
(define-constant ERR_PLOT_OCCUPIED (err u103))
(define-constant ERR_PLOT_NOT_AVAILABLE (err u104))
(define-constant ERR_INVALID_SEASON (err u105))
(define-constant ERR_ALREADY_ASSIGNED (err u106))

;; Plot status constants
(define-constant STATUS_AVAILABLE u1)
(define-constant STATUS_OCCUPIED u2)
(define-constant STATUS_MAINTENANCE u3)
(define-constant STATUS_RESERVED u4)
(define-constant STATUS_INACTIVE u5)

;; Season constants
(define-constant SEASON_SPRING u1)
(define-constant SEASON_SUMMER u2)
(define-constant SEASON_FALL u3)
(define-constant SEASON_WINTER u4)

;; Plot size categories
(define-constant SIZE_SMALL u1)  ;; < 50 sq ft
(define-constant SIZE_MEDIUM u2) ;; 50-150 sq ft
(define-constant SIZE_LARGE u3)  ;; 150-300 sq ft
(define-constant SIZE_EXTRA_LARGE u4) ;; > 300 sq ft

;; Data Variables
(define-data-var next-plot-id uint u1)
(define-data-var next-assignment-id uint u1)
(define-data-var total-plots uint u0)
(define-data-var total-assignments uint u0)
(define-data-var contract-enabled bool true)
(define-data-var current-season uint SEASON_SPRING)
(define-data-var current-year uint u2025)

;; Garden plots registry
(define-map plots
    uint ;; plot-id
    {
        plot-name: (string-ascii 50),
        description: (string-ascii 200),
        size-sqft: uint,
        size-category: uint,
        location-zone: (string-ascii 30),
        soil-type: (string-ascii 20),
        sun-exposure: (string-ascii 20), ;; "full", "partial", "shade"
        water-access: bool,
        status: uint,
        maintenance-required: bool,
        last-maintenance: (optional uint),
        plot-features: (string-ascii 200), ;; Special features like raised beds, trellises
        created-at: uint,
        created-by: principal,
        rental-price: uint, ;; Price per season in microSTX
        accessibility-friendly: bool,
        organic-certified: bool,
        previous-crops: (string-ascii 200)
    }
)

;; Plot assignments
(define-map plot-assignments
    uint ;; assignment-id
    {
        plot-id: uint,
        gardener: principal,
        season: uint,
        year: uint,
        start-date: uint,
        end-date: uint,
        assignment-type: (string-ascii 20), ;; "seasonal", "annual", "temporary"
        planned-crops: (string-ascii 300),
        gardening-experience: (string-ascii 20), ;; "beginner", "intermediate", "expert"
        special-requirements: (optional (string-ascii 200)),
        payment-status: (string-ascii 20), ;; "pending", "paid", "overdue"
        plot-condition-start: (string-ascii 100),
        plot-condition_end: (optional (string-ascii 100)),
        assignment-notes: (optional (string-ascii 300)),
        mentor-assigned: (optional principal),
        productivity-score: (optional uint), ;; 1-100
        completed: bool,
        renewal-requested: bool
    }
)

;; Waiting list for plot requests
(define-map waiting-list
    uint ;; request-id
    {
        gardener: principal,
        requested-plot-id: (optional uint), ;; Specific plot or any available
        preferred-size: uint,
        preferred-location: (optional (string-ascii 30)),
        special-needs: (optional (string-ascii 200)),
        experience-level: (string-ascii 20),
        request-date: uint,
        priority-score: uint,
        contact-info: (string-ascii 100),
        availability-start: uint,
        max-rent-budget: uint,
        companion-gardener: (optional principal), ;; If requesting adjacent plots
        request-notes: (optional (string-ascii 200)),
        status: (string-ascii 20) ;; "pending", "matched", "declined", "expired"
    }
)

;; Gardener profiles
(define-map gardeners
    principal
    {
        gardener-name: (string-ascii 100),
        contact-email: (string-ascii 100),
        phone-number: (optional (string-ascii 20)),
        experience-years: uint,
        gardening-style: (string-ascii 30), ;; "organic", "traditional", "permaculture"
        preferred-crops: (string-ascii 300),
        available-tools: (string-ascii 200),
        mentoring-available: bool,
        volunteer-hours: uint,
        community-rating: uint, ;; 1-100
        plots-history: (list 20 uint), ;; Assignment IDs
        emergency-contact: (string-ascii 100),
        membership-start: uint,
        membership-status: (string-ascii 20), ;; "active", "inactive", "suspended"
        payment-history: (string-ascii 200),
        special-skills: (string-ascii 200), ;; "composting", "pest-management", etc.
        accessibility-needs: (optional (string-ascii 100))
    }
)

;; Seasonal planning
(define-map seasonal-plans
    { season: uint, year: uint }
    {
        planning-start: uint,
        assignment-deadline: uint,
        season-start: uint,
        season-end: uint,
        recommended-crops: (string-ascii 400),
        special-events: (string-ascii 300),
        maintenance-schedule: (string-ascii 200),
        weather-considerations: (string-ascii 200),
        community-goals: (string-ascii 300),
        budget-allocated: uint,
        plots-available: uint,
        expected-participants: uint
    }
)

;; Plot maintenance records
(define-map maintenance-records
    { plot-id: uint, maintenance-id: uint }
    {
        maintenance-type: (string-ascii 30), ;; "soil-test", "repair", "improvement"
        description: (string-ascii 200),
        performed-by: principal,
        date-performed: uint,
        cost: uint,
        materials-used: (string-ascii 200),
        next-maintenance-due: (optional uint),
        condition-before: (string-ascii 100),
        condition-after: (string-ascii 100),
        photos-hash: (optional (string-ascii 64)), ;; IPFS hash for photos
        approved-by: (optional principal)
    }
)

;; Community analytics
(define-map garden-analytics
    uint ;; year
    {
        total-plots-used: uint,
        total-gardeners: uint,
        average-plot-size: uint,
        most-popular-crops: (string-ascii 200),
        total-harvest-reported: uint, ;; in lbs
        community-events: uint,
        volunteer-hours: uint,
        maintenance-costs: uint,
        revenue-generated: uint,
        waiting-list-peak: uint,
        plot-utilization-rate: uint, ;; percentage
        gardener-retention-rate: uint ;; percentage
    }
)

;; Private Functions

;; Calculate plot size category
(define-private (get-size-category (size-sqft uint))
    (if (< size-sqft u50) SIZE_SMALL
    (if (< size-sqft u150) SIZE_MEDIUM
    (if (< size-sqft u300) SIZE_LARGE SIZE_EXTRA_LARGE)))
)

;; Validate season
(define-private (valid-season (season uint))
    (and (>= season u1) (<= season u4))
)

;; Check if user is gardener
(define-private (is-registered-gardener (user principal))
    (is-some (map-get? gardeners user))
)

;; Calculate priority score for waiting list
(define-private (calculate-priority-score (experience-level (string-ascii 20)) (volunteer-hours uint) (request-date uint))
    (let 
        (
            (experience-points (if (is-eq experience-level "beginner") u30
                              (if (is-eq experience-level "intermediate") u20 u10)))
            (volunteer-points (/ volunteer-hours u10))
            (time-points (/ (- stacks-block-height request-date) u144)) ;; Days waiting
        )
        (+ experience-points volunteer-points time-points)
    )
)

;; Update plot status
(define-private (update-plot-status (plot-id uint) (new-status uint))
    (match (map-get? plots plot-id)
        plot (map-set plots plot-id (merge plot { status: new-status }))
        false
    )
)

;; Check plot availability for season
(define-private (plot-available-for-season (plot-id uint) (season uint) (year uint))
    (match (map-get? plots plot-id)
        plot 
            (let 
                (
                    (plot-status (get status plot))
                    (existing-assignment (get-current-assignment plot-id season year))
                )
                (and 
                    (is-eq plot-status STATUS_AVAILABLE)
                    (is-none existing-assignment)
                )
            )
        false
    )
)

;; Get current assignment for plot
(define-private (get-current-assignment (plot-id uint) (season uint) (year uint))
    ;; Simplified - would normally search through assignments
    ;; Returns none for available plots, some assignment-id for occupied
    none
)

;; Public Functions

;; Register a new garden plot
(define-public (register-plot
    (plot-name (string-ascii 50))
    (description (string-ascii 200))
    (size-sqft uint)
    (location-zone (string-ascii 30))
    (soil-type (string-ascii 20))
    (sun-exposure (string-ascii 20))
    (water-access bool)
    (rental-price uint)
    (accessibility-friendly bool)
)
    (let 
        (
            (plot-id (var-get next-plot-id))
            (size-category (get-size-category size-sqft))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len plot-name) u0) ERR_INVALID_PARAMS)
        (asserts! (> size-sqft u0) ERR_INVALID_PARAMS)
        (asserts! (> (len location-zone) u0) ERR_INVALID_PARAMS)
        
        (map-set plots plot-id {
            plot-name: plot-name,
            description: description,
            size-sqft: size-sqft,
            size-category: size-category,
            location-zone: location-zone,
            soil-type: soil-type,
            sun-exposure: sun-exposure,
            water-access: water-access,
            status: STATUS_AVAILABLE,
            maintenance-required: false,
            last-maintenance: none,
            plot-features: "",
            created-at: stacks-block-height,
            created-by: tx-sender,
            rental-price: rental-price,
            accessibility-friendly: accessibility-friendly,
            organic-certified: false,
            previous-crops: ""
        })
        
        (var-set next-plot-id (+ plot-id u1))
        (var-set total-plots (+ (var-get total-plots) u1))
        
        (ok plot-id)
    )
)

;; Register as a gardener
(define-public (register-gardener
    (gardener-name (string-ascii 100))
    (contact-email (string-ascii 100))
    (experience-years uint)
    (gardening-style (string-ascii 30))
    (preferred-crops (string-ascii 300))
    (mentoring-available bool)
)
    (begin
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len gardener-name) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len contact-email) u5) ERR_INVALID_PARAMS)
        (asserts! (not (is-registered-gardener tx-sender)) ERR_ALREADY_ASSIGNED)
        
        (map-set gardeners tx-sender {
            gardener-name: gardener-name,
            contact-email: contact-email,
            phone-number: none,
            experience-years: experience-years,
            gardening-style: gardening-style,
            preferred-crops: preferred-crops,
            available-tools: "",
            mentoring-available: mentoring-available,
            volunteer-hours: u0,
            community-rating: u50, ;; Start with neutral rating
            plots-history: (list),
            emergency-contact: "",
            membership-start: stacks-block-height,
            membership-status: "active",
            payment-history: "",
            special-skills: "",
            accessibility-needs: none
        })
        
        (ok true)
    )
)

;; Request plot assignment
(define-public (request-plot-assignment
    (plot-id uint)
    (season uint)
    (year uint)
    (planned-crops (string-ascii 300))
    (assignment-type (string-ascii 20))
    (special-requirements (optional (string-ascii 200)))
)
    (let 
        (
            (assignment-id (var-get next-assignment-id))
            (gardener-profile (unwrap! (map-get? gardeners tx-sender) ERR_NOT_FOUND))
            (plot (unwrap! (map-get? plots plot-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (valid-season season) ERR_INVALID_SEASON)
        (asserts! (plot-available-for-season plot-id season year) ERR_PLOT_NOT_AVAILABLE)
        (asserts! (> (len planned-crops) u0) ERR_INVALID_PARAMS)
        
        ;; Calculate season dates (simplified)
        (let 
            (
                (start-date (+ stacks-block-height u1440)) ;; Approximate start
                (end-date (+ start-date (* u30 u1440))) ;; Approximate 30-day season
            )
            
            (map-set plot-assignments assignment-id {
                plot-id: plot-id,
                gardener: tx-sender,
                season: season,
                year: year,
                start-date: start-date,
                end-date: end-date,
                assignment-type: assignment-type,
                planned-crops: planned-crops,
                gardening-experience: "intermediate",
                special-requirements: special-requirements,
                payment-status: "pending",
                plot-condition-start: "Good condition",
                plot-condition_end: none,
                assignment-notes: none,
                mentor-assigned: none,
                productivity-score: none,
                completed: false,
                renewal-requested: false
            })
            
            ;; Update plot status
            (update-plot-status plot-id STATUS_OCCUPIED)
            
            (var-set next-assignment-id (+ assignment-id u1))
            (var-set total-assignments (+ (var-get total-assignments) u1))
            
            (ok assignment-id)
        )
    )
)

;; Join waiting list
(define-public (join-waiting-list
    (preferred-size uint)
    (preferred-location (optional (string-ascii 30)))
    (special-needs (optional (string-ascii 200)))
    (contact-info (string-ascii 100))
    (max-rent-budget uint)
)
    (let 
        (
            (request-id (var-get next-assignment-id)) ;; Reusing counter
            (gardener (unwrap! (map-get? gardeners tx-sender) ERR_NOT_FOUND))
            (priority-score (calculate-priority-score 
                           "intermediate"
                           (get volunteer-hours gardener)
                           stacks-block-height))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (and (>= preferred-size SIZE_SMALL) (<= preferred-size SIZE_EXTRA_LARGE)) ERR_INVALID_PARAMS)
        (asserts! (> max-rent-budget u0) ERR_INVALID_PARAMS)
        
        (map-set waiting-list request-id {
            gardener: tx-sender,
            requested-plot-id: none,
            preferred-size: preferred-size,
            preferred-location: preferred-location,
            special-needs: special-needs,
            experience-level: "intermediate",
            request-date: stacks-block-height,
            priority-score: priority-score,
            contact-info: contact-info,
            availability-start: stacks-block-height,
            max-rent-budget: max-rent-budget,
            companion-gardener: none,
            request-notes: none,
            status: "pending"
        })
        
        (ok request-id)
    )
)

;; Complete plot assignment
(define-public (complete-assignment
    (assignment-id uint)
    (plot-condition-end (string-ascii 100))
    (productivity-score uint)
    (assignment-notes (string-ascii 300))
)
    (let 
        (
            (assignment (unwrap! (map-get? plot-assignments assignment-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get gardener assignment) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (not (get completed assignment)) ERR_INVALID_PARAMS)
        (asserts! (and (>= productivity-score u1) (<= productivity-score u100)) ERR_INVALID_PARAMS)
        
        (map-set plot-assignments assignment-id
            (merge assignment {
                plot-condition_end: (some plot-condition-end),
                productivity-score: (some productivity-score),
                assignment-notes: (some assignment-notes),
                completed: true
            })
        )
        
        ;; Update plot status back to available
        (update-plot-status (get plot-id assignment) STATUS_AVAILABLE)
        
        (ok true)
    )
)

;; Update plot maintenance
(define-public (update-plot-maintenance
    (plot-id uint)
    (maintenance-type (string-ascii 30))
    (description (string-ascii 200))
    (cost uint)
    (materials-used (string-ascii 200))
)
    (let 
        (
            (plot (unwrap! (map-get? plots plot-id) ERR_NOT_FOUND))
            (maintenance-id (var-get next-assignment-id)) ;; Reusing counter
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len maintenance-type) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len description) u0) ERR_INVALID_PARAMS)
        
        (map-set maintenance-records { plot-id: plot-id, maintenance-id: maintenance-id } {
            maintenance-type: maintenance-type,
            description: description,
            performed-by: tx-sender,
            date-performed: stacks-block-height,
            cost: cost,
            materials-used: materials-used,
            next-maintenance-due: (some (+ stacks-block-height u4320)), ;; ~30 days
            condition-before: "Required maintenance",
            condition-after: "Maintenance completed",
            photos-hash: none,
            approved-by: none
        })
        
        ;; Update plot maintenance status
        (map-set plots plot-id
            (merge plot {
                maintenance-required: false,
                last-maintenance: (some stacks-block-height)
            })
        )
        
        (ok maintenance-id)
    )
)

;; Create seasonal plan
(define-public (create-seasonal-plan
    (season uint)
    (year uint)
    (season-start uint)
    (season-end uint)
    (recommended-crops (string-ascii 400))
    (community-goals (string-ascii 300))
    (budget-allocated uint)
)
    (begin
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (valid-season season) ERR_INVALID_SEASON)
        (asserts! (< season-start season-end) ERR_INVALID_PARAMS)
        (asserts! (> (len recommended-crops) u0) ERR_INVALID_PARAMS)
        
        (map-set seasonal-plans { season: season, year: year } {
            planning-start: stacks-block-height,
            assignment-deadline: (+ stacks-block-height u1440), ;; ~10 days
            season-start: season-start,
            season-end: season-end,
            recommended-crops: recommended-crops,
            special-events: "",
            maintenance-schedule: "",
            weather-considerations: "",
            community-goals: community-goals,
            budget-allocated: budget-allocated,
            plots-available: (var-get total-plots),
            expected-participants: u0
        })
        
        (ok true)
    )
)

;; Read-Only Functions

;; Get plot information
(define-read-only (get-plot (plot-id uint))
    (map-get? plots plot-id)
)

;; Get assignment information
(define-read-only (get-assignment (assignment-id uint))
    (map-get? plot-assignments assignment-id)
)

;; Get gardener profile
(define-read-only (get-gardener (gardener principal))
    (map-get? gardeners gardener)
)

;; Get waiting list entry
(define-read-only (get-waiting-list-entry (request-id uint))
    (map-get? waiting-list request-id)
)

;; Get seasonal plan
(define-read-only (get-seasonal-plan (season uint) (year uint))
    (map-get? seasonal-plans { season: season, year: year })
)

;; Get maintenance record
(define-read-only (get-maintenance-record (plot-id uint) (maintenance-id uint))
    (map-get? maintenance-records { plot-id: plot-id, maintenance-id: maintenance-id })
)

;; Get available plots
(define-read-only (get-available-plots)
    ;; Simplified - would normally filter plots by status
    (list u1 u2 u3) ;; Example plot IDs
)

;; Get plots by size category
(define-read-only (get-plots-by-size (size-category uint))
    ;; Simplified - would normally filter plots by size
    (list u1 u2) ;; Example plot IDs
)

;; Get gardener assignments
(define-read-only (get-gardener-assignments (gardener principal))
    ;; Simplified - would normally filter assignments by gardener
    (list u1 u2) ;; Example assignment IDs
)

;; Get current season and year
(define-read-only (get-current-season)
    {
        season: (var-get current-season),
        year: (var-get current-year)
    }
)

;; Get garden statistics
(define-read-only (get-garden-stats)
    {
        total-plots: (var-get total-plots),
        total-assignments: (var-get total-assignments),
        next-plot-id: (var-get next-plot-id),
        contract-enabled: (var-get contract-enabled),
        current-season: (var-get current-season),
        current-year: (var-get current-year)
    }
)

;; Check if plot is available
(define-read-only (is-plot-available (plot-id uint))
    (match (map-get? plots plot-id)
        plot (is-eq (get status plot) STATUS_AVAILABLE)
        false
    )
)

;; Get yearly analytics
(define-read-only (get-yearly-analytics (year uint))
    (map-get? garden-analytics year)
)
