DC ?= ldc2
FONTES := $(wildcard src/ara346/*.d)

.PHONY: build test demo grafico clean

build: build/ara346

build/ara346: $(FONTES)
	mkdir -p build
	$(DC) -O2 -of=build/ara346 $(FONTES)

test: build
	$(DC) -O2 -of=build/testes tests/testes.d $(filter-out src/ara346/app.d,$(FONTES))
	./build/testes

demo: build
	./bin/ara346 demo

grafico:
	mkdir -p build
	$(DC) -O2 -of=build/gerar_svg tools/gerar_svg.d src/ara346/svg.d
	./build/gerar_svg

clean:
	rm -rf build
