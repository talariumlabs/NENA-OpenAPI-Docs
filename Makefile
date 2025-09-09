# Directory for Github repos cloned from https://github.com/NENA911
NENA_DIR = NENA911
# OpenAPI files are copied from $NENA_DIR to here, used as a working directory
# Files copied here should have the same directory structure as $NENA_DIR
# Furthermore, i3-common.yaml must be copied to the same directory as any OpenAPI files in this directory
# because most NENA OpenAPI files refer to this file (with a path interpreted relative to the OpenAPI .yaml file itself)
OPENAPI_DIR  := _openapis
# All OpenAPI files get bundled (have their non-local $refs resolved) and are placed in this directory
BUNDLED_DIR  = _bundled
# Documentation files (*.html) generated from bundled OpenAPI files are placed under here
REDOCLY_DIR  = _redocly
# The set of *.yaml files that contain the text "openapi:" that are recursively found under $NENA_DIR
#OPENAPI_SRC_FILES := $(shell grep -rl --include='*.yaml' --exclude-dir=EIDO-JSON -e 'openapi:' '$(NENA_DIR)' 2>/dev/null)
OPENAPI_SRC_FILES := $(shell grep -rl --include='*.yaml' -e 'openapi:' '$(NENA_DIR)' 2>/dev/null)
# All $OPENAPI_SRC_FILES, where $NENA_DIR is replaced with $OPENAPI_DIR
OPENAPI_OUT_FILES := $(patsubst $(NENA_DIR)/%,$(OPENAPI_DIR)/%,$(OPENAPI_SRC_FILES))
# All $OPENAPI_OUT_FILES, where $OPENAPI_DIR is replaced with $BUNDLED_DIR
BUNDLED_FILES := $(patsubst $(OPENAPI_DIR)/%.yaml, $(BUNDLED_DIR)/%.yaml, $(OPENAPI_OUT_FILES))
# All $BUNDLED_FILES, where $BUNDLED_DIR is replaced with $REDOCLY_DIR and ".yaml" extensions are replaced with ".html"
REDOCLY_FILES := $(patsubst $(BUNDLED_DIR)/%.yaml, $(REDOCLY_DIR)/%.html, $(BUNDLED_FILES))
# Path to redocly
REDOCLY := node_modules/.bin/redocly
# Output directory for $NENA_DIR/EIDO-JSON, which is very large and treated specially
EIDOJSON := _eido-json


# Default target
all: bundled docs indexpage

.PHONY: all

################################################################################
# Initialization
################################################################################
clone-nena-repos:
	 ./clone-nena-repos.sh

update-nena-repos:
	./update-nena-repos.sh

copy-eido-json:
	cp -r $(NENA_DIR)/EIDO-JSON/Schema/ $(EIDOJSON)

initialize: clone-nena-repos

.PHONY: clone-nena-repos update-nena-repos copy-eido-json copy-openapi-files initialize

################################################################################
# Show shell-defined variables
################################################################################
show-openapi-src:
	@echo $(OPENAPI_SRC_FILES)

show-openapi:
	@echo $(OPENAPI_OUT_FILES)

show-bundled:
	@echo $(BUNDLED_FILES)

show-redocly:
	@echo $(REDOCLY_FILES)

.PHONY: show-openapi show-bundled show-docs

################################################################################
# Generate bundled OpenAPI files and HTML documentation
################################################################################
$(OPENAPI_DIR)/%: $(NENA_DIR)/%
	@mkdir -p "$(@D)"
	@cp -f "$<" "$@"
	@cp $(NENA_DIR)/i3-Common/i3-common.yaml "$(@D)"
	#^ Copy i3-common.yaml to the same directory where we just put the target
	#^ This is required for every OpenAPI document published by NENA except EIDO-JSON
	@cp -r $(<D)/* $(@D)
	#^ Recursively copy the entire contents of this directory (ensuring that external $refs can be resolved)
	#^ Currently, this is only required for EIDO-JSON

openapi-files: $(OPENAPI_OUT_FILES)
	@echo "Copied $(words $(OPENAPI_OUT_FILES)) file(s) into $(OPENAPI_DIR)/"

# Generate all bundled files
bundled: $(BUNDLED_FILES)

$(BUNDLED_DIR)/%.yaml: $(OPENAPI_DIR)/%.yaml
	@echo "Bundling $< into $@"
	$(REDOCLY) bundle --dereferenced $< --output $@

$(EIDOJSON)/openapi_bundled.yaml:
	$(REDOCLY) bundle $(EIDOJSON)/openapi.yaml --output $@

$(EIDOJSON)/openapi_deref.yaml:
	$(REDOCLY) bundle -d $(EIDOJSON)/openapi.yaml --output $@

$_markdown/eido-json.html:
	$(REDOCLY) bundle -d $(EIDOJSON)/openapi.yaml --output $@

# Generate all HTML documentation
redocly: $(REDOCLY_FILES) indexpage

$(REDOCLY_DIR)/%.html: $(BUNDLED_DIR)/%.yaml
	@echo "Generating HTML docs for $< into $@"
	$(REDOCLY) build-docs $< --output $@ -t templates/redocly/template.hbs

# Generate top-level index.html
# Rule to generate the index.html file
$(REDOCLY_DIR)/index.html: index.mustache generate_index.js
	@echo "Generating index.html with Mustache..."
	node generate_index.js
	@echo "index.html created successfully."

indexpage: $(REDOCLY_DIR)/index.html

# Clean up generated files
clean:
	@echo "Cleaning up generated files..."
	rm -Rf $(OPENAPI_DIR)
	rm -Rf $(BUNDLED_DIR)
	rm -Rf $(REDOCLY_DIR)

nuke: clean
	rm -Rf $(YAML_DIR)

.PHONY: bundled docs indexpage clean nuke
