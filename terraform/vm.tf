data "cloudstack_template" "ubuntu" {
  template_filter = "featured"

  filter {
    name  = "name"
    value = "^Ubuntu_24[.]04$"
  }
}

data "cloudstack_service_offering" "small" {
  filter {
    name  = "name"
    value = "Small"
  }
}

resource "cloudstack_instance" "test" {
  count            = 2
  name             = format("phish-rebuild-web%02d", count.index + 1)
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
    packages:
      - nginx
    write_files:
      - path: /var/www/html/phishing.html
        permissions: "0644"
        content: |
          <!doctype html>
          <meta charset="utf-8">
          <h1>[모의 공지] 학내 사칭 이메일 주의</h1>
          <p>공지 버전: v4</p>
          <p>의심스러운 링크를 열기 전에 학교 공식 안내를 확인하세요.</p>

      - path: /etc/nginx/conf.d/served-by.conf
        defer: true
        permissions: "0644"
        content: |
          add_header X-Served-By $hostname always;
    runcmd:
      - [systemctl, enable, --now, nginx]
      - "nginx -t && systemctl reload nginx"
  YAML
}

moved {
  from = cloudstack_instance.test
  to   = cloudstack_instance.test[0]
}
