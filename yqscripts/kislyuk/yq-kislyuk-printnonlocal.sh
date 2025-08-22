yq -r '
  def jptr($p):
    "/" + ($p | map(tostring | gsub("~";"~0") | gsub("/";"~1")) | join("/"));
  path(.. | objects | select(has("$ref"))) as $p
  | select( (getpath($p)["$ref"] | startswith("#")) | not )
  | "\((jptr($p)))\t\((getpath($p)["$ref"]))"
' $1
