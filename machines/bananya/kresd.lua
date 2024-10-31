cache.size = 10 * MB

modules = {
    "policy",
    "serve_stale < cache",
    "stats",
    "predict",
    "http",
}

http.config({ tls = false })
http.prometheus.namespace = 'kresd_'

net.listen('127.0.0.1', 8453, { kind = 'webmgmt' })

-- FIXME: DoH or something
policy.add(policy.all(policy.FORWARD('192.168.0.1')))

-- FIXME: dnstap -> policy routing