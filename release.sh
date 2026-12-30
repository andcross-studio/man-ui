#!/bin/bash
# A release: ./release.sh v1.2.3, on the commit to release, once ./test.sh has passed on a Mac and on Linux.
# It runs ./test.sh, tags this commit and pushes the tag. Then it checks what a newcomer gets: a new project from nothing, by the README's own commands, and a list made in it.
# For a tag that is out already it does only that last check.
set -euo pipefail
cd "$(dirname "$0")"
tag=${1:?which version, as v1.2.3}
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
sed -n '/^## Add it to your project/,/^```$/p' README.md | sed -n '/^```sh$/,/^```$/p' | grep -v '^```' >"$work/steps.sh"
grep -q "man-ui@$tag " "$work/steps.sh" || { echo "release.sh: the README doesn't say how to add $tag" >&2; exit 1; }

if ! git ls-remote --exit-code origin "refs/tags/$tag" >/dev/null; then
    git fetch -q origin main
    [ -z "$(git status --porcelain)" ] && [ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "release.sh: this isn't main as it is on GitHub, without changes" >&2; exit 1; }
    ./test.sh
    git tag "$tag"; git push -q origin "refs/tags/$tag"
fi

here=$PWD
cd "$work"; blood new page; cd page
set -x
. "$work/steps.sh"
cat >main.blood <<'END'
namespace page

pub fn main() -> u8 {
    let l = man.List.new(600.0)
    l.scroll.step(0.0)
    let (from, end) = l.wants()
    if end > from { 0 } else { 1 }
}
END
blood build -o ../page-app
../page-app
{ set +x; } 2>/dev/null
echo "all is well: $tag works for a newcomer"
