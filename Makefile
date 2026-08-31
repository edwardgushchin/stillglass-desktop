.PHONY: check live-status package package-check stage stage-check status

check:
	./tests/test-layout.sh
	./tests/test-lock.sh
	./tests/test-deployment-contract.sh
	./tests/test-packaging-contract.sh
	./tests/test-stage-contract.sh
	./tests/test-readme-gallery-contract.sh

live-status:
	./scripts/live-status.sh

package: stage
	./scripts/package-arch.sh

package-check:
	./scripts/verify-packages.sh

stage:
	./scripts/stage.sh

stage-check:
	./scripts/verify-stage.sh

status:
	./scripts/status.sh
