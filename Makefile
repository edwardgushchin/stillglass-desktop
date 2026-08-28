.PHONY: check live-status package package-check stage stage-check status telegram-package

check:
	./tests/test-layout.sh
	./tests/test-lock.sh
	./tests/test-deployment-contract.sh
	./tests/test-packaging-contract.sh
	./tests/test-stage-contract.sh
	./tests/test-telegram-patch.sh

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

telegram-package:
	./scripts/package-telegram-arch.sh
