MEGALINTER_VERSION := $(strip $(shell cat version.txt))
LINTERS_FILE       := linters.txt

LINTERS := $(shell sed -e 's/\#.*//' \
	-e 's/[[:space:]]//g' \
	-e '/^$$/d' $(LINTERS_FILE) | paste -sd ',' -)

.PHONY: setup list-linters

setup:
	npx mega-linter-runner@$(MEGALINTER_VERSION) \
		--custom-flavor-setup \
		--custom-flavor-linters "$(LINTERS)"

list-linters:
	@printf '%s\n' "$(LINTERS)" | tr ',' '\n'

list-version:
	@printf '%s\n' "$(MEGALINTER_VERSION)" | tr ',' '\n'

