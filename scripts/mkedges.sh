yq -r '
  .components.schemas // {}
  | to_entries[] as $s
  | ($s.value | .. | objects | select(has("$ref")) | .["$ref"]) as $ref
  | select($ref | startswith("#/components/schemas/"))
  | "\($s.key)\t\($ref | sub("^#/components/schemas/"; "") | split("/")[0])"
' openapi.yaml | sort -u > ./edges.tsv
