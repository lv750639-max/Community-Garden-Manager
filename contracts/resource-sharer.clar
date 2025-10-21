;; Resource Sharer Contract
;; Facilitate sharing of tools and gardening resources

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_NOT_FOUND (err u201))
(define-constant ERR_INVALID_PARAMS (err u202))
(define-constant ERR_RESOURCE_UNAVAILABLE (err u203))
(define-constant ERR_ALREADY_BOOKED (err u204))
(define-constant ERR_INVALID_DATES (err u205))
(define-constant ERR_INSUFFICIENT_RATING (err u206))

;; Resource categories
(define-constant CATEGORY_HAND_TOOLS u1)
(define-constant CATEGORY_POWER_TOOLS u2)
(define-constant CATEGORY_SEEDS u3)
(define-constant CATEGORY_FERTILIZER u4)
(define-constant CATEGORY_EQUIPMENT u5)
(define-constant CATEGORY_CONTAINERS u6)
(define-constant CATEGORY_BOOKS u7)
(define-constant CATEGORY_OTHER u8)

;; Resource status
(define-constant STATUS_AVAILABLE u1)
(define-constant STATUS_BORROWED u2)
(define-constant STATUS_MAINTENANCE u3)
(define-constant STATUS_RETIRED u4)
(define-constant STATUS_RESERVED u5)

;; Condition ratings
(define-constant CONDITION_EXCELLENT u5)
(define-constant CONDITION_GOOD u4)
(define-constant CONDITION_FAIR u3)
(define-constant CONDITION_POOR u2)
(define-constant CONDITION_BROKEN u1)

;; Booking status
(define-constant BOOKING_ACTIVE u1)
(define-constant BOOKING_COMPLETED u2)
(define-constant BOOKING_CANCELLED u3)
(define-constant BOOKING_OVERDUE u4)

;; Data Variables
(define-data-var next-resource-id uint u1)
(define-data-var next-booking-id uint u1)
(define-data-var total-resources uint u0)
(define-data-var total-bookings uint u0)
(define-data-var contract-enabled bool true)
(define-data-var max-booking-days uint u14) ;; Maximum 2 weeks

;; Community resources registry
(define-map resources
    uint ;; resource-id
    {
        resource-name: (string-ascii 100),
        category: uint,
        description: (string-ascii 300),
        owner: principal,
        brand: (optional (string-ascii 50)),
        model: (optional (string-ascii 50)),
        purchase-date: (optional uint),
        purchase-price: (optional uint),
        current-condition: uint,
        condition-notes: (string-ascii 200),
        status: uint,
        availability-schedule: (string-ascii 200), ;; JSON-like schedule
        location-stored: (string-ascii 100),
        usage-instructions: (string-ascii 400),
        safety-notes: (optional (string-ascii 300)),
        maintenance-schedule: (string-ascii 200),
        last-maintenance: (optional uint),
        total-bookings: uint,
        total-usage-days: uint,
        requires-training: bool,
        insurance-value: (optional uint),
        replacement-cost: uint,
        sharing-fee: uint, ;; Fee per day in microSTX
        minimum-borrower-rating: uint, ;; 1-100 required rating
        created-at: uint,
        retired-date: (optional uint)
    }
)

;; Resource bookings
(define-map bookings
    uint ;; booking-id
    {
        resource-id: uint,
        borrower: principal,
        booking-start: uint,
        booking-end: uint,
        actual-start: (optional uint),
        actual-end: (optional uint),
        booking-purpose: (string-ascii 200),
        special-requests: (optional (string-ascii 200)),
        pickup-arranged: bool,
        return-arranged: bool,
        condition-at-pickup: (optional uint),
        condition-at-return: (optional uint),
        damage-reported: bool,
        damage-description: (optional (string-ascii 300)),
        late-fee: uint,
        total-fee: uint,
        payment-status: (string-ascii 20), ;; "pending", "paid", "waived"
        rating-given: (optional uint), ;; 1-100
        review-notes: (optional (string-ascii 300)),
        booking-status: uint,
        approved-by: (optional principal),
        created-at: uint,
        completed-at: (optional uint)
    }
)

;; Resource sharing members
(define-map sharing-members
    principal
    {
        member-name: (string-ascii 100),
        contact-info: (string-ascii 200),
        membership-start: uint,
        membership-type: (string-ascii 20), ;; "basic", "premium", "lifetime"
        trust-rating: uint, ;; 1-100
        resources-owned: uint,
        resources-borrowed: uint,
        total-sharing-score: uint, ;; Community contribution score
        overdue-incidents: uint,
        damage-incidents: uint,
        positive-reviews: uint,
        negative-reviews: uint,
        security-deposit: uint, ;; Amount held as security
        preferred-categories: (list 8 uint),
        emergency-contact: (string-ascii 100),
        pickup-availability: (string-ascii 200),
        special-skills: (string-ascii 300),
        tools-can-repair: (string-ascii 200),
        membership-status: (string-ascii 20), ;; "active", "suspended", "terminated"
        last-activity: uint
    }
)

;; Resource maintenance records
(define-map maintenance-log
    { resource-id: uint, maintenance-id: uint }
    {
        maintenance-type: (string-ascii 30), ;; "routine", "repair", "upgrade", "inspection"
        performed-by: principal,
        maintenance-date: uint,
        description: (string-ascii 300),
        parts-replaced: (string-ascii 200),
        cost: uint,
        time-spent: uint, ;; Minutes
        condition-before: uint,
        condition-after: uint,
        next-maintenance-due: (optional uint),
        warranty-work: bool,
        external-service: bool,
        photos-hash: (optional (string-ascii 64)), ;; IPFS hash
        approved-by: (optional principal)
    }
)

;; Donation tracking
(define-map donations
    uint ;; donation-id
    {
        donor: principal,
        resource-id: uint,
        donation-value: uint,
        donation-date: uint,
        donation-type: (string-ascii 20), ;; "new", "used", "monetary"
        tax-deductible: bool,
        acknowledgment-sent: bool,
        recognition-level: (string-ascii 20), ;; "bronze", "silver", "gold", "platinum"
        donation-notes: (optional (string-ascii 200)),
        receipt-hash: (optional (string-ascii 64))
    }
)

;; Community sharing analytics
(define-map sharing-analytics
    uint ;; period (year-month)
    {
        total-bookings: uint,
        total-resources-shared: uint,
        total-sharing-hours: uint,
        most-popular-category: uint,
        average-booking-duration: uint,
        total-fees-collected: uint,
        total-damages-reported: uint,
        member-satisfaction: uint, ;; 1-100 average
        resource-utilization: uint, ;; percentage
        new-members-joined: uint,
        resources-added: uint,
        resources-retired: uint,
        maintenance-costs: uint,
        donation-value: uint
    }
)

;; Resource categories metadata
(define-map category-info
    uint ;; category
    {
        category-name: (string-ascii 50),
        description: (string-ascii 200),
        typical-booking-duration: uint, ;; Days
        requires-training: bool,
        insurance-required: bool,
        safety-level: uint, ;; 1-5 risk level
        maintenance-frequency: uint, ;; Days between maintenance
        popular-items: (string-ascii 200),
        average-cost: uint,
        sharing-fee-range: (string-ascii 50)
    }
)

;; Private Functions

;; Validate resource category
(define-private (valid-category (category uint))
    (and (>= category u1) (<= category u8))
)

;; Validate condition rating
(define-private (valid-condition (condition uint))
    (and (>= condition u1) (<= condition u5))
)

;; Check if dates are valid
(define-private (valid-booking-dates (start uint) (end uint))
    (and 
        (> end start)
        (<= (- end start) (* (var-get max-booking-days) u1440)) ;; Within max days
    )
)

;; Check if resource is available for booking period
(define-private (resource-available-for-period (resource-id uint) (start uint) (end uint))
    (match (map-get? resources resource-id)
        resource 
            (and 
                (is-eq (get status resource) STATUS_AVAILABLE)
                (not (has-conflicting-booking resource-id start end))
            )
        false
    )
)

;; Check for conflicting bookings (simplified)
(define-private (has-conflicting-booking (resource-id uint) (start uint) (end uint))
    ;; Simplified - would normally check all active bookings for resource
    false ;; Assume no conflicts for now
)

;; Calculate booking fee
(define-private (calculate-booking-fee (resource-id uint) (days uint))
    (match (map-get? resources resource-id)
        resource (* (get sharing-fee resource) days)
        u0
    )
)

;; Update member trust rating
(define-private (update-member-rating (member principal) (rating-change int))
    (match (map-get? sharing-members member)
        current-member
            (let 
                (
                    (current-rating (get trust-rating current-member))
                    (new-rating (if (> rating-change 0)
                                  (+ current-rating (to-uint rating-change))
                                  (- current-rating (to-uint (* rating-change -1)))))
                    (bounded-rating (if (> new-rating u100) u100 (if (< new-rating u1) u1 new-rating)))
                )
                (map-set sharing-members member
                    (merge current-member { trust-rating: bounded-rating })
                )
            )
        false
    )
)

;; Check if member meets borrowing requirements
(define-private (member-can-borrow (member principal) (resource-id uint))
    (match (map-get? sharing-members member)
        member-profile
            (match (map-get? resources resource-id)
                resource
                    (and 
                        (is-eq (get membership-status member-profile) "active")
                        (>= (get trust-rating member-profile) (get minimum-borrower-rating resource))
                        (< (get overdue-incidents member-profile) u3) ;; Less than 3 overdue incidents
                    )
                false
            )
        false
    )
)

;; Public Functions

;; Add a community resource
(define-public (add-community-resource
    (resource-name (string-ascii 100))
    (category uint)
    (description (string-ascii 300))
    (current-condition uint)
    (condition-notes (string-ascii 200))
    (location-stored (string-ascii 100))
    (usage-instructions (string-ascii 400))
    (replacement-cost uint)
    (sharing-fee uint)
    (minimum-borrower-rating uint)
)
    (let 
        (
            (resource-id (var-get next-resource-id))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len resource-name) u0) ERR_INVALID_PARAMS)
        (asserts! (valid-category category) ERR_INVALID_PARAMS)
        (asserts! (valid-condition current-condition) ERR_INVALID_PARAMS)
        (asserts! (> replacement-cost u0) ERR_INVALID_PARAMS)
        (asserts! (and (>= minimum-borrower-rating u1) (<= minimum-borrower-rating u100)) ERR_INVALID_PARAMS)
        
        (map-set resources resource-id {
            resource-name: resource-name,
            category: category,
            description: description,
            owner: tx-sender,
            brand: none,
            model: none,
            purchase-date: none,
            purchase-price: none,
            current-condition: current-condition,
            condition-notes: condition-notes,
            status: STATUS_AVAILABLE,
            availability-schedule: "Always available",
            location-stored: location-stored,
            usage-instructions: usage-instructions,
            safety-notes: none,
            maintenance-schedule: "Monthly inspection",
            last-maintenance: (some stacks-block-height),
            total-bookings: u0,
            total-usage-days: u0,
            requires-training: false,
            insurance-value: none,
            replacement-cost: replacement-cost,
            sharing-fee: sharing-fee,
            minimum-borrower-rating: minimum-borrower-rating,
            created-at: stacks-block-height,
            retired-date: none
        })
        
        (var-set next-resource-id (+ resource-id u1))
        (var-set total-resources (+ (var-get total-resources) u1))
        
        (ok resource-id)
    )
)

;; Register as sharing member
(define-public (register-sharing-member
    (member-name (string-ascii 100))
    (contact-info (string-ascii 200))
    (emergency-contact (string-ascii 100))
    (preferred-categories (list 8 uint))
    (special-skills (string-ascii 300))
)
    (begin
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len member-name) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len contact-info) u5) ERR_INVALID_PARAMS)
        (asserts! (is-none (map-get? sharing-members tx-sender)) ERR_INVALID_PARAMS) ;; Not already registered
        
        (map-set sharing-members tx-sender {
            member-name: member-name,
            contact-info: contact-info,
            membership-start: stacks-block-height,
            membership-type: "basic",
            trust-rating: u75, ;; Start with good rating
            resources-owned: u0,
            resources-borrowed: u0,
            total-sharing-score: u0,
            overdue-incidents: u0,
            damage-incidents: u0,
            positive-reviews: u0,
            negative-reviews: u0,
            security-deposit: u0,
            preferred-categories: preferred-categories,
            emergency-contact: emergency-contact,
            pickup-availability: "Weekends and evenings",
            special-skills: special-skills,
            tools-can-repair: "",
            membership-status: "active",
            last-activity: stacks-block-height
        })
        
        (ok true)
    )
)

;; Book a resource
(define-public (book-resource
    (resource-id uint)
    (booking-start uint)
    (booking-end uint)
    (booking-purpose (string-ascii 200))
    (special-requests (optional (string-ascii 200)))
)
    (let 
        (
            (booking-id (var-get next-booking-id))
            (resource (unwrap! (map-get? resources resource-id) ERR_NOT_FOUND))
            (days (/ (- booking-end booking-start) u1440)) ;; Calculate days
            (total-fee (calculate-booking-fee resource-id days))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (valid-booking-dates booking-start booking-end) ERR_INVALID_DATES)
        (asserts! (resource-available-for-period resource-id booking-start booking-end) ERR_RESOURCE_UNAVAILABLE)
        (asserts! (member-can-borrow tx-sender resource-id) ERR_INSUFFICIENT_RATING)
        (asserts! (> (len booking-purpose) u0) ERR_INVALID_PARAMS)
        
        (map-set bookings booking-id {
            resource-id: resource-id,
            borrower: tx-sender,
            booking-start: booking-start,
            booking-end: booking-end,
            actual-start: none,
            actual-end: none,
            booking-purpose: booking-purpose,
            special-requests: special-requests,
            pickup-arranged: false,
            return-arranged: false,
            condition-at-pickup: none,
            condition-at-return: none,
            damage-reported: false,
            damage-description: none,
            late-fee: u0,
            total-fee: total-fee,
            payment-status: "pending",
            rating-given: none,
            review-notes: none,
            booking-status: BOOKING_ACTIVE,
            approved-by: none,
            created-at: stacks-block-height,
            completed-at: none
        })
        
        ;; Update resource status
        (map-set resources resource-id
            (merge resource {
                status: STATUS_RESERVED,
                total-bookings: (+ (get total-bookings resource) u1)
            })
        )
        
        (var-set next-booking-id (+ booking-id u1))
        (var-set total-bookings (+ (var-get total-bookings) u1))
        
        (ok booking-id)
    )
)

;; Confirm resource pickup
(define-public (confirm-pickup
    (booking-id uint)
    (condition-at-pickup uint)
    (pickup-notes (optional (string-ascii 200)))
)
    (let 
        (
            (booking (unwrap! (map-get? bookings booking-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get borrower booking) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get booking-status booking) BOOKING_ACTIVE) ERR_INVALID_PARAMS)
        (asserts! (valid-condition condition-at-pickup) ERR_INVALID_PARAMS)
        
        (map-set bookings booking-id
            (merge booking {
                actual-start: (some stacks-block-height),
                condition-at-pickup: (some condition-at-pickup),
                pickup-arranged: true
            })
        )
        
        ;; Update resource status to borrowed
        (match (map-get? resources (get resource-id booking))
            resource
                (map-set resources (get resource-id booking)
                    (merge resource { status: STATUS_BORROWED })
                )
            false
        )
        
        (ok true)
    )
)

;; Return resource
(define-public (return-resource
    (booking-id uint)
    (condition-at-return uint)
    (damage-reported bool)
    (damage-description (optional (string-ascii 300)))
    (return-notes (optional (string-ascii 200)))
)
    (let 
        (
            (booking (unwrap! (map-get? bookings booking-id) ERR_NOT_FOUND))
            (resource (unwrap! (map-get? resources (get resource-id booking)) ERR_NOT_FOUND))
            (is-overdue (> stacks-block-height (get booking-end booking)))
            (late-fee (if is-overdue u1000000 u0)) ;; 1 STX late fee if overdue
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get borrower booking) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (get pickup-arranged booking) ERR_INVALID_PARAMS)
        (asserts! (valid-condition condition-at-return) ERR_INVALID_PARAMS)
        
        (map-set bookings booking-id
            (merge booking {
                actual-end: (some stacks-block-height),
                condition-at-return: (some condition-at-return),
                damage-reported: damage-reported,
                damage-description: damage-description,
                late-fee: late-fee,
                total-fee: (+ (get total-fee booking) late-fee),
                booking-status: BOOKING_COMPLETED,
                completed-at: (some stacks-block-height)
            })
        )
        
        ;; Update resource condition and status
        (map-set resources (get resource-id booking)
            (merge resource {
                current-condition: condition-at-return,
                status: (if damage-reported STATUS_MAINTENANCE STATUS_AVAILABLE),
                total-usage-days: (+ (get total-usage-days resource) 
                                   (/ (- stacks-block-height (unwrap-panic (get actual-start booking))) u1440))
            })
        )
        
        ;; Update member stats
        (match (map-get? sharing-members tx-sender)
            member
                (map-set sharing-members tx-sender
                    (merge member {
                        resources-borrowed: (+ (get resources-borrowed member) u1),
                        overdue-incidents: (if is-overdue 
                                            (+ (get overdue-incidents member) u1)
                                            (get overdue-incidents member)),
                        damage-incidents: (if damage-reported
                                           (+ (get damage-incidents member) u1)
                                           (get damage-incidents member)),
                        last-activity: stacks-block-height
                    })
                )
            false
        )
        
        (ok true)
    )
)

;; Rate resource and sharing experience
(define-public (rate-resource-experience
    (booking-id uint)
    (rating uint)
    (review-notes (string-ascii 300))
)
    (let 
        (
            (booking (unwrap! (map-get? bookings booking-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get borrower booking) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get booking-status booking) BOOKING_COMPLETED) ERR_INVALID_PARAMS)
        (asserts! (and (>= rating u1) (<= rating u100)) ERR_INVALID_PARAMS)
        
        (map-set bookings booking-id
            (merge booking {
                rating-given: (some rating),
                review-notes: (some review-notes)
            })
        )
        
        ;; Update resource owner rating
        (match (map-get? resources (get resource-id booking))
            resource
                (update-member-rating (get owner resource) (if (> rating u75) 1 -1))
            false
        )
        
        (ok true)
    )
)

;; Perform maintenance on resource
(define-public (perform-maintenance
    (resource-id uint)
    (maintenance-type (string-ascii 30))
    (description (string-ascii 300))
    (parts-replaced (string-ascii 200))
    (cost uint)
    (time-spent uint)
    (condition-after uint)
)
    (let 
        (
            (resource (unwrap! (map-get? resources resource-id) ERR_NOT_FOUND))
            (maintenance-id (var-get next-booking-id)) ;; Reusing counter
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (> (len maintenance-type) u0) ERR_INVALID_PARAMS)
        (asserts! (> (len description) u0) ERR_INVALID_PARAMS)
        (asserts! (valid-condition condition-after) ERR_INVALID_PARAMS)
        
        (map-set maintenance-log { resource-id: resource-id, maintenance-id: maintenance-id } {
            maintenance-type: maintenance-type,
            performed-by: tx-sender,
            maintenance-date: stacks-block-height,
            description: description,
            parts-replaced: parts-replaced,
            cost: cost,
            time-spent: time-spent,
            condition-before: (get current-condition resource),
            condition-after: condition-after,
            next-maintenance-due: (some (+ stacks-block-height u4320)), ;; ~30 days
            warranty-work: false,
            external-service: (> cost u0),
            photos-hash: none,
            approved-by: none
        })
        
        ;; Update resource condition
        (map-set resources resource-id
            (merge resource {
                current-condition: condition-after,
                status: STATUS_AVAILABLE,
                last-maintenance: (some stacks-block-height)
            })
        )
        
        (ok maintenance-id)
    )
)

;; Donate resource to community
(define-public (donate-resource
    (resource-id uint)
    (donation-value uint)
    (tax-deductible bool)
    (donation-notes (optional (string-ascii 200)))
)
    (let 
        (
            (donation-id (var-get next-booking-id)) ;; Reusing counter
            (resource (unwrap! (map-get? resources resource-id) ERR_NOT_FOUND))
        )
        (asserts! (var-get contract-enabled) (err u999))
        (asserts! (is-eq (get owner resource) tx-sender) ERR_UNAUTHORIZED)
        (asserts! (> donation-value u0) ERR_INVALID_PARAMS)
        
        (map-set donations donation-id {
            donor: tx-sender,
            resource-id: resource-id,
            donation-value: donation-value,
            donation-date: stacks-block-height,
            donation-type: "used",
            tax-deductible: tax-deductible,
            acknowledgment-sent: false,
            recognition-level: (if (> donation-value u50000000) "gold"
                              (if (> donation-value u10000000) "silver" "bronze")),
            donation-notes: donation-notes,
            receipt-hash: none
        })
        
        ;; Transfer ownership to community (contract owner)
        (map-set resources resource-id
            (merge resource { owner: CONTRACT_OWNER })
        )
        
        ;; Update donor's community score
        (match (map-get? sharing-members tx-sender)
            member
                (map-set sharing-members tx-sender
                    (merge member {
                        total-sharing-score: (+ (get total-sharing-score member) u100)
                    })
                )
            false
        )
        
        (ok donation-id)
    )
)

;; Read-Only Functions

;; Get resource information
(define-read-only (get-resource (resource-id uint))
    (map-get? resources resource-id)
)

;; Get booking information
(define-read-only (get-booking (booking-id uint))
    (map-get? bookings booking-id)
)

;; Get member profile
(define-read-only (get-sharing-member (member principal))
    (map-get? sharing-members member)
)

;; Get maintenance record
(define-read-only (get-maintenance-record (resource-id uint) (maintenance-id uint))
    (map-get? maintenance-log { resource-id: resource-id, maintenance-id: maintenance-id })
)

;; Get donation record
(define-read-only (get-donation (donation-id uint))
    (map-get? donations donation-id)
)

;; Get available resources by category
(define-read-only (get-available-resources-by-category (category uint))
    ;; Simplified - would normally filter resources by category and availability
    (list u1 u2 u3) ;; Example resource IDs
)

;; Get member bookings
(define-read-only (get-member-bookings (member principal))
    ;; Simplified - would normally filter bookings by member
    (list u1 u2) ;; Example booking IDs
)

;; Get resource bookings
(define-read-only (get-resource-bookings (resource-id uint))
    ;; Simplified - would normally filter bookings by resource
    (list u1 u2) ;; Example booking IDs
)

;; Check resource availability
(define-read-only (is-resource-available (resource-id uint))
    (match (map-get? resources resource-id)
        resource (is-eq (get status resource) STATUS_AVAILABLE)
        false
    )
)

;; Get sharing statistics
(define-read-only (get-sharing-stats)
    {
        total-resources: (var-get total-resources),
        total-bookings: (var-get total-bookings),
        contract-enabled: (var-get contract-enabled),
        max-booking-days: (var-get max-booking-days)
    }
)

;; Get monthly analytics
(define-read-only (get-monthly-analytics (period uint))
    (map-get? sharing-analytics period)
)

;; Get category information
(define-read-only (get-category-info (category uint))
    (map-get? category-info category)
)

;; Calculate member trust score
(define-read-only (calculate-trust-score (member principal))
    (match (map-get? sharing-members member)
        member-profile
            (let 
                (
                    (base-rating (get trust-rating member-profile))
                    (positive-reviews (get positive-reviews member-profile))
                    (negative-reviews (get negative-reviews member-profile))
                    (overdue-penalty (* (get overdue-incidents member-profile) u5))
                    (damage-penalty (* (get damage-incidents member-profile) u10))
                    (bonus-points (+ (* positive-reviews u2) (/ (get total-sharing-score member-profile) u10)))
                )
                (some {
                    trust-rating: base-rating,
                    calculated-score: (+ base-rating bonus-points),
                    penalties: (+ overdue-penalty damage-penalty),
                    final-score: (if (> (+ base-rating bonus-points) (+ overdue-penalty damage-penalty))
                                  (- (+ base-rating bonus-points) (+ overdue-penalty damage-penalty))
                                  u1)
                })
            )
        none
    )
)
