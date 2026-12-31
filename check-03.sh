#!/usr/bin/env bash
# 3강 정리 확인: 켜진 모든 리전에서 내 ECR 저장소 lab<번호>-app을 센다.
# 어느 리전에도 없을 때만 정리 끝이라고 말한다.
# 쓰는 법: export LAB_NO=00; bash check-03.sh
set -euo pipefail

LAB_NO=${LAB_NO:-}

if [[ ! "$LAB_NO" =~ ^[0-9]{2}$ ]]; then
  echo "LAB_NO가 두 자리 숫자가 아닙니다. 이렇게 넣고 다시 실행하세요:"
  echo "  export LAB_NO=00"
  exit 1
fi

found=0
# 리전 목록은 공백으로 나뉘어 오므로 일부러 나눠 받는다.
# shellcheck disable=SC2046
for region in $(aws ec2 describe-regions --query 'Regions[].RegionName' --output text); do
  count=$(aws ecr describe-repositories --region "$region" \
    --query "length(repositories[?repositoryName=='lab${LAB_NO}-app'])" --output text)
  if [ "$count" -ne 0 ]; then
    echo "${region}: lab${LAB_NO}-app ${count}개"
    found=$((found + count))
  fi
done

if [ "$found" -eq 0 ]; then
  echo "내 ECR 저장소 lab${LAB_NO}-app이 모든 리전에서 0개입니다. 3강 정리 끝."
else
  echo "남은 저장소 ${found}개. 위 리전에서 지운 뒤 다시 실행하세요."
  exit 1
fi
