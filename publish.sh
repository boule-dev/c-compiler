#!/bin/bash
# What publish.yml does. With DRY_RUN=1 it only says what it would do.
set -euo pipefail
REPOSITORY=${GITHUB_REPOSITORY:-boule-dev/c-compiler}
work=$(mktemp -d)
gh api -X GET -H "Accept: application/vnd.github.raw+json" repos/boule-dev/boule/contents/src/Boule.StandardLibrary/lib/boule/c_compiler.rb -f ref="${BOULE:-main}" >"$work/c_compiler.rb"
version=$(sed -n 's/^    VERSION = "\([0-9]*\)"$/\1/p' "$work/c_compiler.rb")
sed -n '/^    SUMS = {/,/^    }/s/^ *"\([a-z0-9_-]*\)" => "\([0-9a-f]\{64\}\)",*$/\1 \2/p' "$work/c_compiler.rb" >"$work/sums"
[ -n "$version" ] && [ -s "$work/sums" ] || { echo "c_compiler.rb has no VERSION or no SUMS" >&2; exit 1; }

# Everything is checked before anything is published
release=$(gh api "repos/$REPOSITORY/releases" --jq ".[] | select(.tag_name == \"$version\") | .id")
: >"$work/published"
[ -z "$release" ] || gh api "repos/$REPOSITORY/releases/$release/assets?per_page=100" --jq '.[] | "\(.name) \(.state) \(.digest) \(.id)"' >"$work/published"
new=()
unfinished=()
while read -r platform sum; do
    file=c-compiler-$version-$platform.tar.gz
    read -r state there id < <(sed -n "s/^$file //p" "$work/published") || true
    there=${there#sha256:}
    if [ "${state:-}" = uploaded ]; then
        [ "$there" = "$sum" ] || { echo "$file is published with the checksum $there, but Boule wants $sum. That needs a new VERSION" >&2; exit 1; }
        echo "$file is published already"
        continue
    fi
    artifact=$(gh api "repos/$REPOSITORY/actions/artifacts?name=${file%.tar.gz}-$sum" --jq '[.artifacts[] | select(.expired | not)][0] | select(. != null) | "\(.id) \(.workflow_run.id)"')
    [ -n "$artifact" ] || { echo "no run of the workflow build has made $file with the checksum $sum in the last 90 days" >&2; exit 1; }
    gh api "repos/$REPOSITORY/actions/artifacts/${artifact% *}/zip" >"$work/$file.zip"
    unzip -q -o "$work/$file.zip" "$file" -d "$work"
    echo "$sum  $work/$file" | sha256sum -c - >/dev/null
    echo "$file is from https://github.com/$REPOSITORY/actions/runs/${artifact#* }"
    # What is left of an upload that was cut off. Nobody can download it, but its name is taken
    [ -z "${state:-}" ] || unfinished+=("$id")
    new+=("$file")
    echo "- \`$file\`, SHA-256 \`$sum\`, made by [this run](https://github.com/$REPOSITORY/actions/runs/${artifact#* })" >>"$work/notes"
done <"$work/sums"

touch "$work/notes"
if [ -n "${DRY_RUN:-}" ]; then
    cat "$work/notes"
    exit
fi
cd "$work"
if [ -z "$release" ]; then
    # a draft until all of them are there
    release=$(gh api "repos/$REPOSITORY/releases" -f tag_name="$version" -f name="$version" -F draft=true --jq .id)
fi
for id in ${unfinished[@]+"${unfinished[@]}"}; do
    gh api -X DELETE "repos/$REPOSITORY/releases/assets/$id"
done
if [ ${#new[@]} != 0 ]; then
    gh release upload "$version" --repo "$REPOSITORY" "${new[@]}" # refuses files that are there
    { gh api "repos/$REPOSITORY/releases/$release" --jq '.body // ""'; echo; cat notes; } >all
    gh api -X PATCH "repos/$REPOSITORY/releases/$release" -F body=@all --silent
else
    echo "nothing is missing"
fi
# Also if an earlier run was cut off before this
gh api -X PATCH "repos/$REPOSITORY/releases/$release" -F draft=false --jq '"published: " + .html_url'
