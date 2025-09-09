find NENA911 -type f \( -iname '*.yaml' -o -iname '*.yml' \) -exec \
  sh -c '
    for f do
      printf "==> %s\n" "$f"
      ./yqscripts/kislyuk/yq-kislyuk-paths.sh "$f"
    done
  ' _ {} +
