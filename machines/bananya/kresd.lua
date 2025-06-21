log_level("info")

cache.size = 256 * MB

modules = {"policy", "serve_stale < cache", "stats", "http", "dnstap"}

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

-- default = policy.TLS_FORWARD({
--     -- {'1.1.1.1', hostname='cloudflare-dns.com'},
--     -- {'1.0.0.1', hostname='cloudflare-dns.com'},
--     -- {'2606:4700:4700::1111', hostname='cloudflare-dns.com'},
--     -- {'2606:4700:4700::1001', hostname='cloudflare-dns.com'},

--     -- {'8.8.8.8', hostname='dns.google'},
--     -- {'8.8.4.4', hostname='dns.google'},
--     -- {'2001:4860:4860::8888', hostname='dns.google'},
--     -- {'2001:4860:4860::8844', hostname='dns.google'},

--     {'9.9.9.9', hostname='dns.quad9.net'},
--     {'149.112.112.112', hostname='dns.quad9.net'},
--     {'2620:fe::fe', hostname='dns.quad9.net'},
--     {'2620:fe::9', hostname='dns.quad9.net'},
-- })

default = policy.FORWARD({
    '9.9.9.9',
    '149.112.112.112',
    '2620:fe::fe',
    '2620:fe::9',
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
