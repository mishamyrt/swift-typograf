VERSION = 0.4.0

.PHONY: lint
lint: ## lint and fix the code
	@swiftlint lint --quiet

.PHONY: fmt
fmt: ## format the code
	@swiftformat Sources/

.PHONY: publish
publish: ## publish a new version
	@git add Makefile
	@git commit -m "chore: release ${VERSION} 🔥"
	@git tag "v${VERSION}"
	@git-cliff --offline -o CHANGELOG.md
	@git tag -d "v${VERSION}"
	@git add CHANGELOG.md
	@git commit --amend --no-edit
	@git tag -a "v${VERSION}" -m "release v${VERSION}"
	@git push
	@git push --tags

.PHONY: benchmark
benchmark: ## measure median processing time in an optimized build
	@mkdir -p .build
	@swiftc -O -whole-module-optimization Sources/Typograf/*.swift Benchmarks/main.swift -o .build/benchmark
	@.build/benchmark
