yq -r '
  def jptr($p):
    "/" + ($p | map(tostring | gsub("~";"~0") | gsub("/";"~1")) | join("/"));
  path(.. | objects | select(has("$ref"))) as $p
  | "\((jptr($p)))\t\((getpath($p)["$ref"]))"
' $1
