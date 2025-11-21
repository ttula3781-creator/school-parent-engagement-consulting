
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED u1)
(define-constant ERR-NOT-FOUND u2)
(define-constant ERR-INVALID-INPUT u3)

(define-map volunteers
  {principal: principal}
  {name: (string-ascii 100), hours-contributed: uint, status: (string-ascii 20)})

(define-map feedback-entries
  {feedback-id: uint}
  {submitter: principal, content: (string-ascii 500), timestamp: uint})

(define-map partnerships
  {partner-id: uint}
  {organization: (string-ascii 100), contact: (string-ascii 100), engagement-level: uint})

(define-map communication-channels
  {channel-id: uint}
  {name: (string-ascii 50), members: uint, active: bool})

(define-data-var volunteer-counter uint u0)
(define-data-var feedback-counter uint u0)
(define-data-var partnership-counter uint u0)
(define-data-var channel-counter uint u0)

(define-public (register-volunteer (name (string-ascii 100)))
  (let ((volunteer-id (+ (var-get volunteer-counter) u1)))
    (if (is-eq tx-sender CONTRACT-OWNER)
      (begin
        (map-set volunteers
          {principal: tx-sender}
          {name: name, hours-contributed: u0, status: "active"})
        (var-set volunteer-counter volunteer-id)
        (ok volunteer-id))
      (err ERR-UNAUTHORIZED))))

(define-public (log-volunteer-hours (recipient principal) (hours uint))
  (if (is-eq tx-sender CONTRACT-OWNER)
    (let ((volunteer (map-get? volunteers {principal: recipient})))
      (match volunteer
        current-volunteer
          (begin
            (map-set volunteers
              {principal: recipient}
              {name: (get name current-volunteer),
               hours-contributed: (+ (get hours-contributed current-volunteer) hours),
               status: (get status current-volunteer)})
            (ok true))
        (err ERR-NOT-FOUND)))
    (err ERR-UNAUTHORIZED)))

(define-public (submit-feedback (content (string-ascii 500)))
  (let ((feedback-id (+ (var-get feedback-counter) u1)))
    (begin
      (map-set feedback-entries
        {feedback-id: feedback-id}
        {submitter: tx-sender, content: content, timestamp: u0})
      (var-set feedback-counter feedback-id)
      (ok feedback-id))))

(define-public (create-partnership (organization (string-ascii 100)) (contact (string-ascii 100)))
  (if (is-eq tx-sender CONTRACT-OWNER)
    (let ((partner-id (+ (var-get partnership-counter) u1)))
      (begin
        (map-set partnerships
          {partner-id: partner-id}
          {organization: organization, contact: contact, engagement-level: u0})
        (var-set partnership-counter partner-id)
        (ok partner-id)))
    (err ERR-UNAUTHORIZED)))

(define-public (open-communication-channel (name (string-ascii 50)))
  (if (is-eq tx-sender CONTRACT-OWNER)
    (let ((channel-id (+ (var-get channel-counter) u1)))
      (begin
        (map-set communication-channels
          {channel-id: channel-id}
          {name: name, members: u0, active: true})
        (var-set channel-counter channel-id)
        (ok channel-id)))
    (err ERR-UNAUTHORIZED)))

(define-read-only (get-volunteer-info (volunteer principal))
  (map-get? volunteers {principal: volunteer}))

(define-read-only (get-feedback (feedback-id uint))
  (map-get? feedback-entries {feedback-id: feedback-id}))

(define-read-only (get-partnership (partner-id uint))
  (map-get? partnerships {partner-id: partner-id}))

(define-read-only (get-communication-channel (channel-id uint))
  (map-get? communication-channels {channel-id: channel-id}))

(define-read-only (get-volunteer-count)
  (var-get volunteer-counter))

(define-read-only (get-feedback-count)
  (var-get feedback-counter))

(define-read-only (get-partnership-count)
  (var-get partnership-counter))

(define-read-only (get-channel-count)
  (var-get channel-counter))

