find . -type f \( -iname '*.yaml' -o -iname '*.yml' \) -exec \
  sh -c '
    for f do
      printf "==> %s\n" "$f"
      ./yqscripts/kislyuk/yq-kislyuk-printnonlocal.sh "$f"
    done
  ' _ {} +
