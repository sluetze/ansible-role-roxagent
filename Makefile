.PHONY: lint molecule molecule-default molecule-rhel10 test install

COLLECTIONS_PATH ?= .ansible/collections
MOLECULE_SCENARIOS ?= default rhel10

install:
	pip install -r requirements-dev.txt
	ansible-galaxy collection install -r requirements.yml -p $(COLLECTIONS_PATH)

lint: install
	yamllint .
	ANSIBLE_COLLECTIONS_PATH=$(COLLECTIONS_PATH) ansible-lint
	ANSIBLE_COLLECTIONS_PATH=$(COLLECTIONS_PATH) ansible-playbook --syntax-check tests/test.yml

molecule: install
	@for scenario in $(MOLECULE_SCENARIOS); do \
		echo "Running molecule scenario: $$scenario"; \
		ANSIBLE_COLLECTIONS_PATH=$(COLLECTIONS_PATH) molecule test -s $$scenario || exit $$?; \
	done

molecule-default: install
	ANSIBLE_COLLECTIONS_PATH=$(COLLECTIONS_PATH) molecule test -s default

molecule-rhel10: install
	ANSIBLE_COLLECTIONS_PATH=$(COLLECTIONS_PATH) molecule test -s rhel10

test: lint molecule
