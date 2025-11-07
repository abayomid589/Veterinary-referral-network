;; Veterinary Referral Network Coordinator
;; Coordinates specialist referrals, medical records transfer, appointments, treatment plans, and multi-practice care

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-not-registered (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-not-authorized-practice (err u107))

;; Data Variables
(define-data-var next-patient-id uint u1)
(define-data-var next-referral-id uint u1)
(define-data-var next-record-id uint u1)
(define-data-var next-appointment-id uint u1)
(define-data-var next-plan-id uint u1)
(define-data-var total-practices uint u0)
(define-data-var total-referrals uint u0)

;; Data Maps

;; Practices Registry
(define-map practices
    { practice: principal }
    {
        practice-name: (string-ascii 50),
        specialty: (string-ascii 30),
        is-specialist: bool,
        active: bool,
        referrals-received: uint,
        referrals-sent: uint
    }
)

;; Patients
(define-map patients
    { patient-id: uint }
    {
        owner: principal,
        primary-vet: principal,
        species: (string-ascii 20),
        breed: (string-ascii 30),
        active: bool,
        registration-date: uint
    }
)

;; Referrals
(define-map referrals
    { referral-id: uint }
    {
        patient-id: uint,
        referring-vet: principal,
        specialist: principal,
        specialty-type: (string-ascii 30),
        reason: (string-ascii 200),
        urgency: (string-ascii 20),
        status: (string-ascii 20),
        created-date: uint,
        completed-date: (optional uint)
    }
)

;; Medical Records
(define-map medical-records
    { record-id: uint }
    {
        patient-id: uint,
        practice: principal,
        record-hash: (buff 32),
        record-type: (string-ascii 30),
        transfer-authorized: bool,
        authorized-recipients: (list 5 principal),
        created-date: uint,
        last-updated: uint
    }
)

;; Appointments
(define-map appointments
    { appointment-id: uint }
    {
        referral-id: uint,
        patient-id: uint,
        specialist: principal,
        scheduled-time: uint,
        duration-minutes: uint,
        status: (string-ascii 20),
        confirmed: bool,
        notes: (string-ascii 200)
    }
)

;; Treatment Plans
(define-map treatment-plans
    { plan-id: uint }
    {
        patient-id: uint,
        referral-id: uint,
        specialist: principal,
        diagnosis: (string-ascii 100),
        treatment-description: (string-ascii 200),
        start-date: uint,
        end-date: (optional uint),
        status: (string-ascii 20),
        progress-notes: (string-ascii 200)
    }
)

;; Read-only functions
(define-read-only (get-practice-info (practice principal))
    (map-get? practices { practice: practice })
)

(define-read-only (get-patient-info (patient-id uint))
    (map-get? patients { patient-id: patient-id })
)

(define-read-only (get-referral-info (referral-id uint))
    (map-get? referrals { referral-id: referral-id })
)

(define-read-only (get-record-info (record-id uint))
    (map-get? medical-records { record-id: record-id })
)

(define-read-only (get-appointment-info (appointment-id uint))
    (map-get? appointments { appointment-id: appointment-id })
)

(define-read-only (get-treatment-plan-info (plan-id uint))
    (map-get? treatment-plans { plan-id: plan-id })
)

(define-read-only (is-registered-practice (practice principal))
    (is-some (map-get? practices { practice: practice }))
)

(define-read-only (get-total-practices)
    (ok (var-get total-practices))
)

(define-read-only (get-total-referrals)
    (ok (var-get total-referrals))
)

;; Private functions
(define-private (is-active-practice (practice principal))
    (match (get-practice-info practice)
        practice-data (get active practice-data)
        false
    )
)

(define-private (is-primary-vet (patient-id uint) (vet principal))
    (match (get-patient-info patient-id)
        patient-data (is-eq (get primary-vet patient-data) vet)
        false
    )
)

(define-private (is-patient-owner (patient-id uint) (owner principal))
    (match (get-patient-info patient-id)
        patient-data (is-eq (get owner patient-data) owner)
        false
    )
)

;; Public functions

;; Practice Management
(define-public (register-practice (practice-name (string-ascii 50)) (specialty (string-ascii 30)) (is-specialist bool))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? practices { practice: caller })) err-already-exists)
        (map-set practices
            { practice: caller }
            {
                practice-name: practice-name,
                specialty: specialty,
                is-specialist: is-specialist,
                active: true,
                referrals-received: u0,
                referrals-sent: u0
            }
        )
        (var-set total-practices (+ (var-get total-practices) u1))
        (ok true)
    )
)

(define-public (update-practice-status (practice principal) (status bool))
    (let
        (
            (practice-data (unwrap! (get-practice-info practice) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set practices
            { practice: practice }
            (merge practice-data { active: status })
        )
        (ok true)
    )
)

;; Patient Management
(define-public (register-patient (owner principal) (species (string-ascii 20)) (breed (string-ascii 30)))
    (let
        (
            (caller tx-sender)
            (patient-id (var-get next-patient-id))
        )
        (asserts! (is-active-practice caller) err-not-authorized-practice)
        (map-set patients
            { patient-id: patient-id }
            {
                owner: owner,
                primary-vet: caller,
                species: species,
                breed: breed,
                active: true,
                registration-date: block-height
            }
        )
        (var-set next-patient-id (+ patient-id u1))
        (ok patient-id)
    )
)

(define-public (update-primary-vet (patient-id uint) (new-vet principal))
    (let
        (
            (caller tx-sender)
            (patient-data (unwrap! (get-patient-info patient-id) err-not-found))
        )
        (asserts! (or (is-patient-owner patient-id caller) (is-primary-vet patient-id caller)) err-unauthorized)
        (asserts! (is-active-practice new-vet) err-not-authorized-practice)
        (map-set patients
            { patient-id: patient-id }
            (merge patient-data { primary-vet: new-vet })
        )
        (ok true)
    )
)

;; Referral Management
(define-public (create-referral (patient-id uint) (specialist principal) (specialty-type (string-ascii 30)) (reason (string-ascii 200)) (urgency (string-ascii 20)))
    (let
        (
            (caller tx-sender)
            (referral-id (var-get next-referral-id))
            (patient-data (unwrap! (get-patient-info patient-id) err-not-found))
            (referring-practice (unwrap! (get-practice-info caller) err-not-registered))
            (specialist-practice (unwrap! (get-practice-info specialist) err-not-found))
        )
        (asserts! (is-primary-vet patient-id caller) err-unauthorized)
        (asserts! (is-active-practice caller) err-not-authorized-practice)
        (asserts! (is-active-practice specialist) err-not-authorized-practice)
        (asserts! (get is-specialist specialist-practice) err-invalid-input)
        (map-set referrals
            { referral-id: referral-id }
            {
                patient-id: patient-id,
                referring-vet: caller,
                specialist: specialist,
                specialty-type: specialty-type,
                reason: reason,
                urgency: urgency,
                status: "pending",
                created-date: block-height,
                completed-date: none
            }
        )
        (map-set practices
            { practice: caller }
            (merge referring-practice { referrals-sent: (+ (get referrals-sent referring-practice) u1) })
        )
        (map-set practices
            { practice: specialist }
            (merge specialist-practice { referrals-received: (+ (get referrals-received specialist-practice) u1) })
        )
        (var-set next-referral-id (+ referral-id u1))
        (var-set total-referrals (+ (var-get total-referrals) u1))
        (ok referral-id)
    )
)

(define-public (update-referral-status (referral-id uint) (new-status (string-ascii 20)))
    (let
        (
            (caller tx-sender)
            (referral-data (unwrap! (get-referral-info referral-id) err-not-found))
        )
        (asserts! (or (is-eq caller (get specialist referral-data)) (is-eq caller (get referring-vet referral-data))) err-unauthorized)
        (map-set referrals
            { referral-id: referral-id }
            (merge referral-data { 
                status: new-status,
                completed-date: (if (is-eq new-status "completed") (some block-height) (get completed-date referral-data))
            })
        )
        (ok true)
    )
)

;; Medical Records Management
(define-public (create-medical-record (patient-id uint) (record-hash (buff 32)) (record-type (string-ascii 30)))
    (let
        (
            (caller tx-sender)
            (record-id (var-get next-record-id))
            (patient-data (unwrap! (get-patient-info patient-id) err-not-found))
        )
        (asserts! (is-primary-vet patient-id caller) err-unauthorized)
        (map-set medical-records
            { record-id: record-id }
            {
                patient-id: patient-id,
                practice: caller,
                record-hash: record-hash,
                record-type: record-type,
                transfer-authorized: false,
                authorized-recipients: (list),
                created-date: block-height,
                last-updated: block-height
            }
        )
        (var-set next-record-id (+ record-id u1))
        (ok record-id)
    )
)

(define-public (authorize-record-transfer (record-id uint) (recipient principal))
    (let
        (
            (caller tx-sender)
            (record-data (unwrap! (get-record-info record-id) err-not-found))
            (patient-id (get patient-id record-data))
        )
        (asserts! (or (is-patient-owner patient-id caller) (is-eq caller (get practice record-data))) err-unauthorized)
        (asserts! (is-active-practice recipient) err-not-authorized-practice)
        (map-set medical-records
            { record-id: record-id }
            (merge record-data {
                transfer-authorized: true,
                authorized-recipients: (unwrap! (as-max-len? (append (get authorized-recipients record-data) recipient) u5) err-invalid-input),
                last-updated: block-height
            })
        )
        (ok true)
    )
)

;; Appointment Scheduling
(define-public (schedule-appointment (referral-id uint) (scheduled-time uint) (duration-minutes uint) (notes (string-ascii 200)))
    (let
        (
            (caller tx-sender)
            (appointment-id (var-get next-appointment-id))
            (referral-data (unwrap! (get-referral-info referral-id) err-not-found))
        )
        (asserts! (is-eq caller (get specialist referral-data)) err-unauthorized)
        (asserts! (> scheduled-time block-height) err-invalid-input)
        (asserts! (> duration-minutes u0) err-invalid-input)
        (map-set appointments
            { appointment-id: appointment-id }
            {
                referral-id: referral-id,
                patient-id: (get patient-id referral-data),
                specialist: caller,
                scheduled-time: scheduled-time,
                duration-minutes: duration-minutes,
                status: "scheduled",
                confirmed: false,
                notes: notes
            }
        )
        (var-set next-appointment-id (+ appointment-id u1))
        (ok appointment-id)
    )
)

(define-public (confirm-appointment (appointment-id uint))
    (let
        (
            (caller tx-sender)
            (appointment-data (unwrap! (get-appointment-info appointment-id) err-not-found))
            (patient-id (get patient-id appointment-data))
        )
        (asserts! (or (is-patient-owner patient-id caller) (is-primary-vet patient-id caller)) err-unauthorized)
        (map-set appointments
            { appointment-id: appointment-id }
            (merge appointment-data { confirmed: true })
        )
        (ok true)
    )
)

(define-public (update-appointment-status (appointment-id uint) (new-status (string-ascii 20)))
    (let
        (
            (caller tx-sender)
            (appointment-data (unwrap! (get-appointment-info appointment-id) err-not-found))
        )
        (asserts! (is-eq caller (get specialist appointment-data)) err-unauthorized)
        (map-set appointments
            { appointment-id: appointment-id }
            (merge appointment-data { status: new-status })
        )
        (ok true)
    )
)

;; Treatment Plan Management
(define-public (create-treatment-plan (referral-id uint) (diagnosis (string-ascii 100)) (treatment-description (string-ascii 200)) (progress-notes (string-ascii 200)))
    (let
        (
            (caller tx-sender)
            (plan-id (var-get next-plan-id))
            (referral-data (unwrap! (get-referral-info referral-id) err-not-found))
        )
        (asserts! (is-eq caller (get specialist referral-data)) err-unauthorized)
        (map-set treatment-plans
            { plan-id: plan-id }
            {
                patient-id: (get patient-id referral-data),
                referral-id: referral-id,
                specialist: caller,
                diagnosis: diagnosis,
                treatment-description: treatment-description,
                start-date: block-height,
                end-date: none,
                status: "active",
                progress-notes: progress-notes
            }
        )
        (var-set next-plan-id (+ plan-id u1))
        (ok plan-id)
    )
)

(define-public (update-treatment-plan (plan-id uint) (new-status (string-ascii 20)) (progress-notes (string-ascii 200)))
    (let
        (
            (caller tx-sender)
            (plan-data (unwrap! (get-treatment-plan-info plan-id) err-not-found))
            (patient-id (get patient-id plan-data))
        )
        (asserts! (or (is-eq caller (get specialist plan-data)) (is-primary-vet patient-id caller)) err-unauthorized)
        (map-set treatment-plans
            { plan-id: plan-id }
            (merge plan-data {
                status: new-status,
                progress-notes: progress-notes,
                end-date: (if (is-eq new-status "completed") (some block-height) (get end-date plan-data))
            })
        )
        (ok true)
    )
)

