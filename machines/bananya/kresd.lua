cache.size = 10 * MB

modules = {
    "policy",
    "serve_stale < cache",
    "stats",
    "predict",
    "http",
    "dnstap",
}

http.config({ tls = false })
http.prometheus.namespace = 'kresd_'

net.listen('127.0.0.1', 8453, { kind = 'webmgmt' })

tailnet = policy.todnames({'ts.0upti.me', 'nodes.ts.0upti.me'})

policy.add(
    policy.suffix(
        policy.FLAGS({'NO_CACHE'}),
        tailnet
    )
)

policy.add(
    policy.suffix(
        policy.STUB('100.100.100.100'),
        tailnet
    )
)

policy.add(
    policy.all(
        policy.STUB('10.11.0.1')
    )
)

dnstap.config({
    socket_path = "/run/splitbrain/dnstap",
    client = { log_responses = true },
})
