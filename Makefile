# The commands of Cephas: `make` alone lists them. Works with the make that comes with macOS (3.81).

PORT ?= 8080
MARIA ?= ../Maria
PAUL ?= ../Paul
COMPOSE = docker compose
PAGE = http://127.0.0.1:$(PORT)/
BACKUP := backups/$(shell date +%Y-%m-%d-%H%M%S).tar
# Runs a command next to the datasets, without starting anything else.
DATA = $(COMPOSE) run --rm --no-deps -T data
# Builds the images of one tool.
BUILD = APP=$(1) $(COMPOSE) build
export PORT

.DEFAULT_GOAL := help
.PHONY: help maria joseph paul john matthew judas stop update status logs backup restore check docker

help: ## Show this list
	@awk -F ':.*## ' '/^[a-z]+:.*## / { printf "  make %-9s %s\n", $$1, $$2 }' Makefile
	@echo
	@echo "Another port: make maria PORT=9000"

maria: docker ## Open Maria, in place of the tool that was running
	@$(call start,maria)

joseph: docker ## Open Joseph, in place of the tool that was running
	@$(call start,joseph)

paul: docker ## Open Paul, in place of the tool that was running
	@$(call start,paul)

john: docker ## Open John, in place of the tool that was running
	@$(call start,john)

matthew: docker ## Open Matthew, in place of the tool that was running
	@$(call start,matthew)

judas: docker ## Open Judas, in place of the tool that was running
	@$(call start,judas)

stop: docker ## Stop everything; your data and the model stay
	@$(COMPOSE) down

update: docker ## Download and build the latest Hesychia, Maria, Joseph, Paul, John, Matthew and Judas
	@$(call BUILD,maria) && APP=joseph $(COMPOSE) build app && APP=paul $(COMPOSE) build app && APP=john $(COMPOSE) build app && APP=matthew $(COMPOSE) build app && APP=judas $(COMPOSE) build app
	@tool=$$($(COMPOSE) ps app --format '{{.Names}}'); \
	if [ -n "$$tool" ]; then APP=$$tool $(COMPOSE) up -d; else echo "Up to date. Next: make maria, make joseph, make paul, make john, make matthew or make judas."; fi

status: docker ## Show what is running, and whether the model is ready
	@$(COMPOSE) ps
	@case "$$($(COMPOSE) exec -T ai curl -fs http://127.0.0.1:4949/health 2> /dev/null)" in \
	*'"ready":true'*) echo "The model is ready." ;; \
	*ready*) echo "The model is not ready yet: make logs shows its download." ;; \
	*) echo "The model is not running." ;; esac

logs: docker ## Follow the messages, such as the download of the model (Ctrl-C to leave)
	@$(COMPOSE) logs -f --tail 50

backup: docker ## Save the data of the six tools in backups/
	@umask 077 && mkdir -p backups && $(DATA) tar -C /datasets -cf - maria joseph paul john matthew judas > $(BACKUP).part \
		&& mv $(BACKUP).part $(BACKUP) && echo "Saved in $(BACKUP). It holds Joseph's keys too: keep it for yourself."

restore: docker ## Put a backup back: make restore FROM=backups/name.tar
	@test -f "$(FROM)" || { echo "Say which backup: make restore FROM=backups/name.tar"; exit 1; }
	@tar -tf "$(FROM)" maria joseph > /dev/null || { echo "$(FROM) is not a backup."; exit 1; }
	@echo "What is there now is saved first."
	@$(MAKE) --no-print-directory backup
	@$(COMPOSE) down
	@$(DATA) tar -C /datasets -xf - < "$(FROM)"
	@echo "$(FROM) is back. Next: make maria, make joseph, make paul, make john, make matthew or make judas."

check: ## Test the program that holds the model, for people who change it
	@bash ai/tests/service.sh "$(MARIA)"
	@bash ai/tests/writing.sh "$(PAUL)"

docker:
	@docker info > /dev/null 2>&1 || { echo "Docker is not running: open Docker Desktop, then try again."; exit 1; }

# Builds a tool the first time, starts it, and opens its page once it answers.
define start
docker image inspect cephas-$(1) cephas-ai cephas-data cephas-nginx > /dev/null 2>&1 || $(call BUILD,$(1)) || exit 1; \
APP=$(1) $(COMPOSE) up -d || exit 1; \
curl -fs -o /dev/null --noproxy '*' --retry 30 --retry-delay 1 --retry-all-errors $(PAGE) || { echo "The page does not answer: see make logs."; exit 1; }; \
echo "Open $(PAGE)"; \
open $(PAGE) 2> /dev/null || xdg-open $(PAGE) > /dev/null 2>&1 || true
endef
