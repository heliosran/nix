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

-- needs to be routed via the tunnel explicitly
policy.add(policy.domains(policy.ANSWER({
    [kres.type.A] = {
        rdata = kres.str2ip('10.11.0.1'),
        ttl = 300
    }
}, 1, true), policy.todnames({'ts.0upti.me'})))

splitoff('ts.0upti.me', '100.100.100.100')

policy.add(policy.all(policy.TLS_FORWARD({{
    '1.1.1.1',
    hostname = 'cloudflare-dns.com'
}, {
    '1.0.0.1',
    hostname = 'cloudflare-dns.com'
}})))

dnstap.config({
    socket_path = "/run/splitbrain/dnstap",
    client = {
        log_responses = true
    }
})
