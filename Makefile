SKOPEO ?= skopeo

MEGALINTER_VERSION := $(strip $(shell cat version.txt))
LINTERS_FILE       := linters.txt
FLAVOR_LABEL := tex
FLAVOR_CONFIG := megalinter-custom-flavor.yml
IMAGE := ghcr.io/vonbraunbates/megalinter-custom-flavor-$(FLAVOR_LABEL)/megalinter-custom-flavor
IMAGE_TAG := v$(MEGALINTER_VERSION)

LINTERS := $(shell sed -e 's/\#.*//' \
	-e 's/[[:space:]]//g' \
	-e '/^$$/d' $(LINTERS_FILE) | paste -sd ',' -)

.PHONY: debug setup generate-flavour image-digest 

.DEFAULT_GOAL := debug

debug:
	@printf 'Megalinter version: %s\n' "$(MEGALINTER_VERSION)" | tr ',' '\n'
	@printf 'Linter list:\n%s\n' "$(LINTERS)" | tr ',' '\n'

setup:
	npx mega-linter-runner@$(MEGALINTER_VERSION) \
		--custom-flavor-setup \
		--custom-flavor-linters "$(LINTERS)"

generate-flavour: $(FLAVOR_CONFIG)

$(FLAVOR_CONFIG): $(LINTERS_FILE) Makefile
	@{ \
		printf '%s\n' '---'; \
		printf '%s\n' '# Generated from linters.txt. Do not edit.'; \
		printf 'label: %s\n' "$(FLAVOR_LABEL)"; \
		printf '%s\n' 'linters:'; \
		sed -e 's/\#.*//' \
		    -e 's/[[:space:]]//g' \
		    -e '/^$$/d' "$(LINTERS_FILE)" | \
		    sort -u | \
		    sed 's/^/  - /'; \
	} > "$@.tmp"
	mv "$@.tmp" "$@"

image-digest:
	@$(SKOPEO) inspect --format '{{.Digest}}' \
		"docker://$(IMAGE):$(IMAGE_TAG)"

