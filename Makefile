# make help lists the targets.
SEED    ?= practice
PAPER   ?= ordinary
MODEL   ?= unnamed
ANSWERS ?= answers.jsonl
IMAGE   ?= cobexam
OUT     ?= results/$(shell echo '$(MODEL)' | tr -c 'A-Za-z0-9.\n' '-')$(if $(filter honours,$(PAPER)),-honours)-$(SEED).json
ROOM     = docker run --rm --network none --read-only --tmpfs /tmp:exec,size=2g \
           --memory 4g --pids-limit 512 --cap-drop ALL --security-opt no-new-privileges

.DEFAULT_GOAL := help
.PHONY: help image exam grade selfcheck test site

help: ## list the targets
	@grep -hE '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  make %-10s %s\n", $$1, $$2}'

image: ## build the container that everything runs in
	docker build -q -t $(IMAGE) .

exam: image ## write exam.jsonl, the questions for SEED (PAPER=honours: the harder ones)
	$(ROOM) $(IMAGE) build --paper '$(PAPER)' --seed '$(SEED)' --out - > exam.jsonl

grade: image ## grade ANSWERS for SEED and MODEL into results/
	$(ROOM) -v '$(abspath $(ANSWERS)):/answers.jsonl:ro' $(IMAGE) \
	  grade /answers.jsonl --paper '$(PAPER)' --seed '$(SEED)' --model '$(MODEL)' --out - > '$(OUT)'
	@echo "wrote $(OUT)"

selfcheck: ## every reference answer passes, every lazy answer fails (needs cobc and rustc)
	python3 -m cobexam selfcheck
	python3 -m cobexam selfcheck --paper honours

test: ## unit tests of the grader (needs cobc and rustc)
	python3 -m unittest discover -s tests

site: ## build the site into _site (needs cobc and rustc)
	python3 site/build.py --out _site
