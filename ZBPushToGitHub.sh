#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

version=$(cat VERSION)
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "VERSION 应使用 x.y.z 格式" >&2
    exit 1
fi
if [[ -n "$(git status --porcelain)" ]]; then
    echo "请先提交待发布的改动" >&2
    exit 1
fi
branch=$(git symbolic-ref --short HEAD)
git tag -a "$version" -m "ZBFancyTableView $version"
git push --atomic origin "HEAD:refs/heads/$branch" "refs/tags/$version"
