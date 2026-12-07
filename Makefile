SHELL := /bin/bash

VERSION := $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
EXECUTABLE := aer
WINDOWS := $(EXECUTABLE)_windows_amd64.exe
WINDOWS_ARM64 := $(EXECUTABLE)_windows_arm64.exe
LINUX := $(EXECUTABLE)_linux_amd64
LINUX_ARM64 := $(EXECUTABLE)_linux_arm64
DARWIN_AMD64 := $(EXECUTABLE)_darwin_amd64
DARWIN_ARM64 := $(EXECUTABLE)_darwin_arm64
WASM := aer.wasm
WASM_EXEC := wasm_exec.js
WASM_ZIP := aer_web_wasm_$(VERSION).zip
WASI_WASM := aer_wasi.wasm
WASI_WASM_ZIP := aer_wasi_wasm_$(VERSION).zip
ALL := $(WINDOWS) $(WINDOWS_ARM64) $(LINUX) $(LINUX_ARM64) $(DARWIN_AMD64) $(DARWIN_ARM64)
LICENSES := LICENSE third-party-licenses.txt
VERSIONED_ZIPS := $(addsuffix _$(VERSION).zip,$(basename $(ALL))) $(WASM_ZIP) $(WASI_WASM_ZIP)
RELEASE_ASSETS := $(VERSIONED_ZIPS) SHA256SUMS-$(VERSION)

# Every go command in this Makefile runs the toolchain named here: Go 1.27.4
# with the fix for golang/go issue 83693 (CL 870122), which makes the linker
# omit runtime.findfunctab on wasm. That table is 32 MB of aer.wasm. The go
# command runs the binary of this name on PATH and fails when there is none.
# Remove the line when aer builds with a Go release that contains the fix.
export GOTOOLCHAIN := go1.27.4-octoberswimmer.1

GO_BUILD_FLAGS := -trimpath
# RELEASE_DATE is the commit time of the release, in UTC. aer compares it with
# the cutoff in a business continuity licence to decide whether the licence
# covers this build. The linker ignores -X for a variable that does not exist,
# so this is harmless with an aer version that predates it.
RELEASE_DATE := $(shell TZ=UTC git log -1 --format=%cd --date=format-local:%Y-%m-%dT%H:%M:%SZ 2>/dev/null)
RELEASE_DATE_LDFLAG := -X github.com/octoberswimmer/aer/cmd.releaseDate=$(RELEASE_DATE)

GO_LDFLAGS := -X main.version=$(VERSION) $(RELEASE_DATE_LDFLAG) -s -w
GO_LDFLAGS_WASM := -X main.wasmRuntimeVersion=$(VERSION) $(RELEASE_DATE_LDFLAG) -s -w

.PHONY: default install install-debug dist clean checksum release publish check-tag tag

# Releases with an odd minor version or a pre-release suffix (e.g. v1.4.0-beta.1)
# are published as pre-releases.
PRERELEASE_FLAG = $(shell case "$(VERSION)" in (v*.*.*-*) echo --prerelease;; (v*.*.*) minor=$$(printf "%s" "$(VERSION)" | cut -d. -f2); [ "$$((minor % 2))" -eq 1 ] && echo --prerelease;; esac)

default:
	go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)"

install:
	go install $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)"

install-debug:
	go install $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -gcflags="all=-N -l"

$(WINDOWS): go.mod
	env CGO_ENABLED=0 GOOS=windows GOARCH=amd64 go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@

$(WINDOWS_ARM64): go.mod
	env CGO_ENABLED=0 GOOS=windows GOARCH=arm64 go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@

$(LINUX): go.mod
	env CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@

$(LINUX_ARM64): go.mod
	env CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@

$(DARWIN_AMD64): go.mod
	env CGO_ENABLED=0 GOOS=darwin GOARCH=amd64 go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@
	rcodesign sign --for-notarization --pem-file <(pass OctoberSwimmer/aer/codesign/combined) $@

$(DARWIN_ARM64): go.mod
	env CGO_ENABLED=0 GOOS=darwin GOARCH=arm64 go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@
	rcodesign sign --for-notarization --pem-file <(pass OctoberSwimmer/aer/codesign/combined) $@

$(WASM): go.mod
	env CGO_ENABLED=0 GOOS=js GOARCH=wasm go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS_WASM)" -o $@ github.com/octoberswimmer/aer/wasm

$(WASI_WASM): go.mod
	env CGO_ENABLED=0 GOOS=wasip1 GOARCH=wasm go build $(GO_BUILD_FLAGS) -ldflags "$(GO_LDFLAGS)" -o $@

$(WASM_EXEC):
	@set -euo pipefail; \
	goroot="$$(go env GOROOT)"; \
	if [ -f "$$goroot/lib/wasm/wasm_exec.js" ]; then \
		cp "$$goroot/lib/wasm/wasm_exec.js" "$@"; \
	elif [ -f "$$goroot/misc/wasm/wasm_exec.js" ]; then \
		cp "$$goroot/misc/wasm/wasm_exec.js" "$@"; \
	else \
		echo "Unable to locate wasm_exec.js under $$goroot"; \
		exit 1; \
	fi

$(WASM_ZIP): $(WASM) $(WASM_EXEC) $(LICENSES)
	@rm -f $@
	zip $@ $(WASM) $(WASM_EXEC) $(LICENSES)

$(WASI_WASM_ZIP): $(WASI_WASM) $(LICENSES)
	@rm -f $@
	zip $@ $(WASI_WASM) $(LICENSES)

$(basename $(WINDOWS))_$(VERSION).zip: $(WINDOWS) $(LICENSES)
	@rm -f $@
	zip $@ $< $(LICENSES)
	7za rn $@ $< $(EXECUTABLE).exe

$(basename $(WINDOWS_ARM64))_$(VERSION).zip: $(WINDOWS_ARM64) $(LICENSES)
	@rm -f $@
	zip $@ $< $(LICENSES)
	7za rn $@ $< $(EXECUTABLE).exe

$(basename $(DARWIN_AMD64))_$(VERSION).zip: $(DARWIN_AMD64) $(LICENSES)
	@rm -f $@
	zip $@ $< $(LICENSES)
	7za rn $@ $< $(EXECUTABLE)
	rcodesign notary-submit --api-key-file <(pass OctoberSwimmer/aer/codesign/api-key) $@

$(basename $(DARWIN_ARM64))_$(VERSION).zip: $(DARWIN_ARM64) $(LICENSES)
	@rm -f $@
	zip $@ $< $(LICENSES)
	7za rn $@ $< $(EXECUTABLE)
	rcodesign notary-submit --api-key-file <(pass OctoberSwimmer/aer/codesign/api-key) $@

%_$(VERSION).zip: % $(LICENSES)
	@rm -f $@
	zip $@ $< $(LICENSES)
	7za rn $@ $< $(EXECUTABLE)

dist: $(VERSIONED_ZIPS)

checksum: dist
	shasum -a 256 $(VERSIONED_ZIPS) > SHA256SUMS-$(VERSION)

# release builds the artifacts and records the release. publish gates on the
# approval and publishes. They are separate targets because approving is a
# decision a person makes between the two, and lodge approve exits unless
# standard input is a terminal, so it cannot be called from either.
#
# The record is written here rather than in tag because a tag before the build
# is a candidate, not a release. If tests fail after tagging, the tag is deleted
# and recreated at a new commit; a record written at tag time would name the
# abandoned commit, and records are written once under the version, so the
# commit that actually shipped could never be recorded. The artifact checksums
# do not exist until dist has run either.
release: check-tag checksum
	@if ! command -v lodge >/dev/null 2>&1; then \
		echo "lodge is required for 'make $@' to record the release: go install github.com/octoberswimmer/lodge@latest"; \
		exit 1; \
	fi
	LODGE_REPO=octoberswimmer/evidence-store lodge release --product aer --version "$(VERSION)" \
		--commit "$$(git rev-parse --short "refs/tags/$(VERSION)^{commit}")" \
		--checksums-file "SHA256SUMS-$(VERSION)" \
		--ci "built by make release from a clean tag" \
		--channels "GitHub Releases$(if $(PRERELEASE_FLAG),, and the October Swimmer Homebrew tap)"
	@echo
	@echo "Recorded. Approve it, then run 'make publish VERSION=$(VERSION)':"
	@echo "    lodge approve --product aer --version $(VERSION)"

publish:
	@if ! command -v gh >/dev/null 2>&1; then \
		echo "gh CLI is required for 'make $@'."; \
		exit 1; \
	fi
	@if ! command -v lodge >/dev/null 2>&1; then \
		echo "lodge is required for 'make $@': go install github.com/octoberswimmer/lodge@latest"; \
		exit 1; \
	fi
	@$(MAKE) --no-print-directory check-tag
	@for asset in $(RELEASE_ASSETS); do \
		if [ ! -f "$$asset" ]; then \
			echo "$$asset is missing. Run 'make release VERSION=$(VERSION)' first."; \
			exit 1; \
		fi; \
	done
	LODGE_REPO=octoberswimmer/evidence-store lodge check --product aer --version "$(VERSION)" --require-approval
	git push octoberswimmer "$(VERSION)"
	gh release create "$(VERSION)" --title "aer $(VERSION)" --notes-from-tag --verify-tag $(PRERELEASE_FLAG) $(RELEASE_ASSETS)
	@if [ -z "$(PRERELEASE_FLAG)" ]; then HOMEBREW_NO_AUTO_UPDATE=1 brew bump-cask-pr aer --version $(VERSION:v%=%); fi

# check-tag refuses a version that is not a published tag, so the recorded
# commit is the one the tag names rather than whatever is checked out.
check-tag:
	@if [ "$(VERSION)" = "dev" ] || printf "%s" "$(VERSION)" | grep -q "dirty"; then \
		echo "VERSION '$(VERSION)' is not a clean tag. Tag the commit or invoke 'make $@ VERSION=vX.Y.Z' with a published tag."; \
		exit 1; \
	fi
	@if ! git rev-parse --verify "refs/tags/$(VERSION)" >/dev/null 2>&1; then \
		echo "Tag '$(VERSION)' does not exist. Create the tag before releasing."; \
		exit 1; \
	fi

tag:
	@set -euo pipefail; \
	if ! git diff --quiet || ! git diff --cached --quiet; then \
		echo "Working tree must be clean before running 'make tag'."; \
		exit 1; \
	fi; \
	module="github.com/octoberswimmer/aer"; \
	current_version=$$(go list -m -f '{{.Version}}' "$$module"); \
	tags=$$(git ls-remote --tags --refs https://github.com/octoberswimmer/aer.git \
		| awk '/refs\/tags\/v/{gsub("refs/tags/","",$$2); print $$2}' \
		| sed '/^v[0-9]*\.[0-9]*\.[0-9]*$$/s/$$/-zzz/' \
		| sort -V \
		| sed 's/-zzz$$//'); \
	next_version=""; \
	found_state=0; \
	for tag in $$tags; do \
		if [ $$found_state -eq 1 ]; then \
			next_version="$$tag"; \
			break; \
		fi; \
		if [ "$$tag" = "$$current_version" ]; then \
			found_state=1; \
		fi; \
	done; \
	if [ $$found_state -eq 0 ]; then \
		echo "Current version $$current_version not found upstream."; \
		exit 1; \
	fi; \
	if [ -z "$$next_version" ]; then \
		echo "Already on the latest aer tag."; \
		exit 1; \
	fi; \
	$(MAKE) "tag-$$next_version"

tag-%:
	@set -euo pipefail; \
	next_version="$*"; \
	if ! git diff --quiet || ! git diff --cached --quiet; then \
		echo "Working tree must be clean before running 'make tag-$$next_version'."; \
		exit 1; \
	fi; \
	module="github.com/octoberswimmer/aer"; \
	current_version=$$(go list -m -f '{{.Version}}' "$$module"); \
	echo "Updating $$module from $$current_version to $$next_version"; \
	tmpdir=$$(mktemp -d); \
	trap 'rm -rf "$$tmpdir"' EXIT; \
	git -C "$$tmpdir" init -q; \
	git -C "$$tmpdir" fetch --depth=1 https://github.com/octoberswimmer/aer.git tag "$$next_version" >/dev/null; \
	git -C "$$tmpdir" for-each-ref --format='%(contents)' "refs/tags/$$next_version" > "$$tmpdir/message"; \
	if [ ! -s "$$tmpdir/message" ]; then \
		echo "Release $$next_version" > "$$tmpdir/message"; \
	fi; \
	tag_message_file="$$tmpdir/message"; \
	go get "$$module@$$next_version"; \
	go mod tidy; \
	workflows=( \
		".github/workflows/oss-tests.yml" \
		".github/workflows/nppatch-tests.yml" \
	); \
	for workflow in "$${workflows[@]}"; do \
		tmp_workflow=$$(mktemp); \
		if ! sed -e "0,/^\([[:space:]]*AER_VERSION:\) v[0-9][0-9A-Za-z.+-]*/s//\1 $$next_version/" "$$workflow" > "$$tmp_workflow"; then \
			rm -f "$$tmp_workflow"; \
			exit 1; \
		fi; \
		if cmp -s "$$workflow" "$$tmp_workflow"; then \
			rm -f "$$tmp_workflow"; \
			echo "Failed to update AER_VERSION in $$workflow"; \
			exit 1; \
		fi; \
		mv "$$tmp_workflow" "$$workflow"; \
	done; \
	$(MAKE) VERSION="$$next_version" dist; \
	git add go.mod go.sum .github/workflows/oss-tests.yml .github/workflows/nppatch-tests.yml third-party-licenses.txt; \
	if git diff --cached --quiet; then \
		echo "No changes produced by the tag workflow."; \
		exit 1; \
	fi; \
	commit_message="Update aer to $$next_version"; \
	git commit -m "$$commit_message"; \
	if git rev-parse --verify --quiet "refs/tags/$$next_version" >/dev/null; then \
		echo "Tag $$next_version already exists locally."; \
		exit 1; \
	fi; \
	git tag -s "$$next_version" -F "$$tag_message_file"; \
	trap - EXIT; \
	rm -rf "$$tmpdir"

# Attributions for third-party material vendored into the aer repository that
# is not a Go module dependency, so go-licenses cannot find it by walking the
# module graph.
AER_MODULE_DIR = $(shell go list -m -f '{{.Dir}}' github.com/octoberswimmer/aer)

third-party-licenses.txt: go.mod licenses.tpl
	go tool go-licenses report ./... --ignore aer --ignore github.com/octoberswimmer --template licenses.tpl > $@
	@if ls $(AER_MODULE_DIR)/licenses/*.txt >/dev/null 2>&1; then cat $(AER_MODULE_DIR)/licenses/*.txt >> $@; fi

test:
	ghproxy --repo octoberswimmer/aer-dist -- act --env GIT_CONFIG_GLOBAL=/dev/null

clean:
	-rm -f $(EXECUTABLE) $(EXECUTABLE).exe $(EXECUTABLE)_* $(WASM) $(WASM_EXEC) $(WASI_WASM) *.zip SHA256SUMS-*
