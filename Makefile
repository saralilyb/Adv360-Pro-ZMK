DOCKER := $(shell command -v podman || command -v docker)
IMAGE := adv360-pro-zmk
export COMMIT := $(shell git describe --always --exclude '*' --dirty)
export BRANCH := $(shell git rev-parse --abbrev-ref HEAD)

ifneq ($(shell uname),Darwin)
SELINUX1 := :z
SELINUX2 := ,z
endif

.PHONY: all left clique clean_firmware clean_image clean

all left clique clean_image: require_engine

.PHONY: require_engine
require_engine:
	@test -n "$(DOCKER)" || { echo "Podman or Docker is required." >&2; exit 1; }

all left clique:
	$(DOCKER) build --tag $(IMAGE) --file Dockerfile .
	$(DOCKER) run --rm \
		-v "$(CURDIR)/firmware:/app/firmware$(SELINUX1)" \
		-v "$(CURDIR)/config:/app/input:ro$(SELINUX2)" \
		-e COMMIT -e BRANCH -e CONFIG_INPUT=/app/input \
		-e BUILD_RIGHT=$(if $(filter left,$@),false,true) \
		$(IMAGE) $(if $(filter clique,$@),clique,no-clique)

clean_firmware:
	rm -f firmware/*.uf2

clean_image:
	$(DOCKER) image rm $(IMAGE)

clean: clean_firmware clean_image
