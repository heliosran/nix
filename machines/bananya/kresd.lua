cache.size = 10 * MB

modules = {"policy", "serve_stale < cache", "stats", "predict", "http", "dnstap"}

http.config({
    tls = false
})
http.prometheus.namespace = 'kresd_'

net.listen('127.0.0.1', 8453, {
    kind = 'webmgmt'
})

function splitoff(name, server)
    names = policy.todnames({name})
    policy.add(policy.suffix(policy.FLAGS({'NO_CACHE'}), names))
    policy.add(policy.suffix(policy.STUB(server), names))
end

splitoff('home', '127.0.0.1@5353')

default = policy.TLS_FORWARD({
    {'1.1.1.1', hostname='cloudflare-dns.com'},
    {'1.0.0.1', hostname='cloudflare-dns.com'}
})

-- needs to be explicitly routed as normal to avoid prefix matching the next rule
-- while tailscale is down
policy.add(policy.domains(default, policy.todnames({'ts.0upti.me'})))
splitoff('ts.0upti.me', '100.100.100.100')

policy.add(policy.all(default))

dnstap.config({
    socket_path = "/run/splitbrain/dnstap",
    client = {
        log_responses = true
    }
})
