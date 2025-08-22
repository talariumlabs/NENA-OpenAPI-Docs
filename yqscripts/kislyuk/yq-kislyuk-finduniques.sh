find . -type f \( -iname '*.yaml' -o -iname '*.yml' \) -exec \
  sh -c '
    for f do
      printf "==> %s\n" "$f"
      ./yqscripts/kislyuk/yq-kislyuk-unique.sh "$f"
    done
  ' _ {} +
