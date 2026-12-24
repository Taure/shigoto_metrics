# shigoto_metrics

Prometheus metrics and a Grafana dashboard for
[Shigoto](https://github.com/Taure/shigoto), the PostgreSQL job queue for
Erlang and Elixir.

It turns Shigoto's telemetry events into Prometheus counters and histograms.
It needs only `telemetry` and `prometheus`, opens no listener of its own, and
Shigoto takes no dependency on it.

## Quick start

```erlang
{deps, [{shigoto_metrics, "~> 0.1"}]}.
```

The application declares the metrics and attaches its handlers when it
starts. Serve `shigoto_metrics:scrape/0` from your web layer; on
[Nova](https://github.com/novaframework/nova):

```erlang
-module(metrics_controller).
-export([index/1]).

index(_Req) ->
    {status, 200, #{~"content-type" => ~"text/plain; version=0.0.4"},
        shigoto_metrics:scrape()}.
```

```erlang
{"/metrics", fun metrics_controller:index/1, #{methods => [get]}}
```

Elsewhere, return `scrape/0` from any HTTP handler you already run.

Point Prometheus at it and import
[`priv/grafana/shigoto.json`](priv/grafana/shigoto.json) into Grafana. Serve
it on a private interface or behind auth: worker and queue names are in it.

## Metrics

| Metric | Type | Labels |
| --- | --- | --- |
| `shigoto_jobs_inserted_total` | counter | `worker`, `queue` |
| `shigoto_jobs_claimed_total` | counter | `worker`, `queue` |
| `shigoto_jobs_completed_total` | counter | `worker`, `queue` |
| `shigoto_jobs_failed_total` | counter | `worker`, `queue` |
| `shigoto_jobs_snoozed_total` | counter | `worker`, `queue`, `reason` |
| `shigoto_jobs_discarded_total` | counter | `worker`, `queue` |
| `shigoto_jobs_cancelled_total` | counter | `worker`, `queue` |
| `shigoto_queue_polls_total` | counter | `queue` |
| `shigoto_queue_paused_total` | counter | `queue` |
| `shigoto_queue_resumed_total` | counter | `queue` |
| `shigoto_resilience_rate_limited_total` | counter | `worker` |
| `shigoto_resilience_circuit_open_total` | counter | `worker` |
| `shigoto_resilience_bulkhead_full_total` | counter | `worker` |
| `shigoto_resilience_load_shed_total` | counter | `priority` |
| `shigoto_batches_completed_total` | counter | none |
| `shigoto_cron_scheduled_total` | counter | `name`, `worker` |
| `shigoto_testing_mode_armed_total` | counter | `mode` |
| `shigoto_job_duration_seconds` | histogram | `worker`, `queue` |
| `shigoto_job_queue_wait_seconds` | histogram | `worker`, `queue` |
| `shigoto_resilience_retry_after_seconds` | histogram | `worker` |

`job_id` and `batch_id` stay out of the labels, and the per-job progress event
is not exported. Alert on `shigoto_testing_mode_armed_total` above zero in
production: it means a testing mode is armed and inserts are not persisted.
Label values must come from your code, not from user input: each new `queue`,
`priority` or snooze `reason` is a new time series.

## Configuration

| Key | Default | Meaning |
| --- | --- | --- |
| `auto_setup` | `true` | Declare the metrics and attach the handlers at start. With `false`, call `shigoto_metrics:setup/0` yourself |

For a live view of the jobs themselves, see
[shigoto_board](https://github.com/Taure/shigoto_board).

## License

MIT, see [LICENSE](https://github.com/Taure/shigoto_metrics/blob/main/LICENSE).
