(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))

(define-map dashboards
  { dashboard-id: uint }
  {
    client: principal,
    dashboard-name: (string-ascii 100),
    visualization-type: (string-ascii 50),
    data-source: (string-ascii 200),
    refresh-interval: uint,
    created-at: uint
  }
)

(define-map chart-configs
  { dashboard-id: uint, chart-id: uint }
  {
    chart-type: (string-ascii 50),
    data-metrics: (string-ascii 200),
    is-interactive: bool,
    last-updated: uint
  }
)

(define-map analytics-queries
  { query-id: uint }
  {
    dashboard-id: uint,
    query-name: (string-ascii 100),
    calculation-logic: (string-ascii 300),
    created-at: uint
  }
)

(define-data-var dashboard-counter uint u0)
(define-data-var query-counter uint u0)

(define-public (create-dashboard (client principal) (name (string-ascii 100)) (viz-type (string-ascii 50)) (source (string-ascii 200)) (refresh uint))
  (let
    (
      (new-id (+ (var-get dashboard-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set dashboards
      { dashboard-id: new-id }
      {
        client: client,
        dashboard-name: name,
        visualization-type: viz-type,
        data-source: source,
        refresh-interval: refresh,
        created-at: stacks-block-height
      }
    )
    (var-set dashboard-counter new-id)
    (ok new-id)
  )
)

(define-public (add-chart-config (dashboard-id uint) (chart-id uint) (chart-type (string-ascii 50)) (metrics (string-ascii 200)) (interactive bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set chart-configs
      { dashboard-id: dashboard-id, chart-id: chart-id }
      {
        chart-type: chart-type,
        data-metrics: metrics,
        is-interactive: interactive,
        last-updated: stacks-block-height
      }
    ))
  )
)

(define-public (create-analytics-query (dashboard-id uint) (query-name (string-ascii 100)) (calculation (string-ascii 300)))
  (let
    (
      (new-query-id (+ (var-get query-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set analytics-queries
      { query-id: new-query-id }
      {
        dashboard-id: dashboard-id,
        query-name: query-name,
        calculation-logic: calculation,
        created-at: stacks-block-height
      }
    )
    (var-set query-counter new-query-id)
    (ok new-query-id)
  )
)

(define-public (update-refresh-interval (dashboard-id uint) (new-interval uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? dashboards { dashboard-id: dashboard-id })
      dashboard (ok (map-set dashboards
        { dashboard-id: dashboard-id }
        (merge dashboard { refresh-interval: new-interval })
      ))
      err-not-found
    )
  )
)

(define-read-only (get-dashboard (dashboard-id uint))
  (map-get? dashboards { dashboard-id: dashboard-id })
)

(define-read-only (get-chart-config (dashboard-id uint) (chart-id uint))
  (map-get? chart-configs { dashboard-id: dashboard-id, chart-id: chart-id })
)

(define-read-only (get-analytics-query (query-id uint))
  (map-get? analytics-queries { query-id: query-id })
)

(define-read-only (get-dashboard-count)
  (ok (var-get dashboard-counter))
)
