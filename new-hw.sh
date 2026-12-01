#!/usr/bin/env bash
# 从模板创建一份新作业：
#   _template/new-hw.sh hw02 "作业 2" [课程名]
# 会在本脚本所在目录的上一级创建 hw02/，写入 main.tex 的课程名/作业标题，
# 并把示例 diff 那行注释掉、删掉 sample.diff，给你一个干净的起点。
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
root=$(dirname "$here")
name=${1:-}
title=${2:-作业 1}
course=${3:-课程名称}

if [ -z "$name" ]; then
  echo "用法: $(basename "$0") <目录名> [作业标题] [课程名]" >&2
  exit 1
fi
dest="$root/$name"
if [ -e "$dest" ]; then
  echo "目标已存在: $dest" >&2
  exit 1
fi

cp -r "$here" "$dest"
cd "$dest"
rm -f main.aux main.log main.out main.pdf main.synctex.gz sample.diff

python3 - "$course" "$title" <<'PY'
import pathlib, sys
course, title = sys.argv[1], sys.argv[2]
p = pathlib.Path('main.tex')
out = []
for line in p.read_text(encoding='utf-8').splitlines():
    s = line.strip()
    if s.startswith('course'):
        line = '  course = %s,' % course
    elif s.startswith('title'):
        line = '  title  = %s,' % title
    elif s.startswith('\\diffinput'):
        line = '% ' + line + '   % 需要时改成 \\diffinput[title=你的diff.diff]{你的diff.diff}'
    out.append(line)
p.write_text('\n'.join(out) + '\n', encoding='utf-8')
PY

echo "已创建: $dest"
echo "接着: cd $dest && xelatex main.tex"
