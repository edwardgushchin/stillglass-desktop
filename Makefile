.PHONY: check stage stage-check status

check:
	./tests/test-layout.sh
	./tests/test-lock.sh
	./tests/test-stage-contract.sh

stage:
	./scripts/stage.sh

stage-check:
	./scripts/verify-stage.sh

status:
	./scripts/status.sh
