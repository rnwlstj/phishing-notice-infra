resource "cloudstack_instance" "lb" {
  name             = "phish-rebuild-lb02"
  zone             = data.cloudstack_zone.dku.name
  template         = data.cloudstack_template.ubuntu.id
  service_offering = data.cloudstack_service_offering.small.id
  network_id       = var.shared_network_id
  root_disk_size   = 20

  user_data = <<-YAML
    #cloud-config
    users:
      - name: dkuops
        groups: [sudo]
        shell: /bin/bash
        sudo: "ALL=(ALL) NOPASSWD:ALL"
        lock_passwd: true
        ssh_authorized_keys:
          - ${jsonencode(var.ssh_public_key)}
    ssh_pwauth: false
    write_files:
      - path: /etc/haproxy-notice.cfg
        permissions: "0644"
        content: |
          defaults
              mode http
              timeout connect 2s
              timeout client 10s
              timeout server 10s

          frontend notices
              bind *:80
              http-request set-var(txn.cache_notice) str(yes) if { method GET } { path /phishing.html }
              http-request cache-use notice_cache if { var(txn.cache_notice) -m str yes }
              http-response cache-store notice_cache if { var(txn.cache_notice) -m str yes } { status 200 }
              default_backend web_servers

          backend web_servers
              balance roundrobin
              option httpchk GET /phishing.html
              http-check expect status 200
              server web01 ${cloudstack_instance.test[0].ip_address}:80 check inter 2s fall 2 rise 2
              server web02 ${cloudstack_instance.test[1].ip_address}:80 check inter 2s fall 2 rise 2

          cache notice_cache
              total-max-size 4
              max-age 5
    runcmd:
      - |
        set -eu
        export DEBIAN_FRONTEND=noninteractive
        apt-get -o Acquire::Retries=3 -o Acquire::http::Timeout=15 update
        apt-get -o Acquire::Retries=3 -o Acquire::http::Timeout=15 install -y haproxy
        haproxy -c -f /etc/haproxy-notice.cfg
        install -m 0644 /etc/haproxy-notice.cfg /etc/haproxy/haproxy.cfg
        systemctl enable haproxy
        systemctl restart haproxy
  YAML
}
