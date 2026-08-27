.PHONY: check status

check:
	./tests/test-layout.sh
	./tests/test-lock.sh

status:
	./scripts/status.sh
