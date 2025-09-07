yq -r '
  . as $d | paths(objects) as $p
  | $d | getpath($p)
  | select(has("allOf") or has("oneOf") or has("anyOf") or has("not"))
  | $p | join("/")
' ./openapi.yaml
