# 학내 피싱 긴급 공지 실습
CloudStack에 Terraform으로 웹 서버 2대와 HAProxy 로드 밸런서를 배포하는 학내 모의 피싱 공지 실습입니다. 실험 로그와 보고서는 과제 제출본에서 확인할 수 있습니다.

1. 학교 VPN에 연결하고 Terraform 1.17.x와 k6를 준비한다.
2. terraform 폴더에서 terraform init, terraform fmt -check, terraform validate, tflint를 실행한다.
3. terraform.tfvars.example을 참고해 네트워크 ID와 SSH 공개키를 준비한다. API 키·시크릿은 Terraform 입력 프롬프트 또는 로컬 환경변수로 전달하고 제출물에 포함하지 않는다.
4. terraform plan으로 추가 대상 3대를 확인하고 terraform apply로 배포한다. Shared Network에서 이름 충돌이 나면 두 리소스의 호스트 이름 접두사를 고유하게 변경한다.
5. 첫 부팅 후 로드 밸런서 IP를 terraform output -raw lb_ip로 확인한다. VPN에서 http://해당_IP/phishing.html을 열고 v4와 X-Served-By를 확인한다. 동일 URL에 GET 요청을 반복해 Age 헤더를 확인한다.
6. terraform 폴더의 PowerShell에서 다음처럼 실행한다.

    $lbIp = terraform output -raw lb_ip
    k6 run -e RPS=10 -e "TARGET_URL=http://$lbIp/phishing.html" -e EXPECTED_VERSION=v4 ..\tests\notice.js

캐시가 꺼진 실험을 재현하려면 별도 실험 환경 HAProxy의 cache-use 및 cache-store 규칙을 제외하고 나머지 조건을 동일하게 유지한다. S1은 반복 조회 중 본인 web01의 Nginx만 중지하고 관측 직후 재시작한다. 종료 후에는 본인이 배포한 VM만 삭제 계획으로 확인하여 정리한다.
