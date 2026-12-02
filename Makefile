all: ita en

ita: AnalisiUnoFonts.pdf AnalisiUno.pdf README.md

en: AnalisiUnoEn.pdf

README.md: make-docs.sh chapters/00_introduzione.tex
	bash $<

AnalisiUnoFonts.pdf: AnalisiUno.pdf
	gs -o AnalisiUnoFonts.pdf -sDEVICE=pdfwrite -dEmbedAllFonts=true AnalisiUno.pdf

AnalisiUno.pdf AnalisiUno.myaux: AnalisiUno.tex *.tex chapters/*.tex chapters/*/*.tex figures/* code/* figures/figurePJAinside.tex figures/figurePJBinside.tex figures/figurePJAoutside.tex figures/figurePJBoutside.tex
	latexmk -pdf -file-line-error -halt-on-error -interaction=nonstopmode $<

AnalisiUnoEn.pdf AnalisiUnoEn.myaux: AnalisiUnoEn.tex *.tex chapters/*.tex chapters/*/*.tex figures/* code/* figures/figurePJAinside.tex figures/figurePJBinside.tex figures/figurePJAoutside.tex figures/figurePJBoutside.tex
	latexmk -pdf -file-line-error -halt-on-error -interaction=nonstopmode $<

Fondamenti.pdf::
	latexmk -pdf Fondamenti.tex

strutture.pdf: strutture.gv
	dot -Tpdf $< -o $@

check_repeated_labels:
	grep 'label{.*}' -o chapters/*.tex | cut -f 2 -d{ | cut -f1 -d} | sort | uniq -d

clean:
	latexmk -C AnalisiUno.tex
	@rm *.mw

# versione HTML (make4ht, vedi html/AnalisiUnoHtml.tex), output in html/out/
# formule composte con KaTeX (html/katex_render.js, richiede node e npm)
.PHONY: html html-en html-plastex
HTML_BUILD = html/build
HTML_OUT = html/out
FIG_SVG = $(patsubst %.pdf,%.svg,$(wildcard figures/*.pdf))
KATEX = html/node_modules/katex/dist
html: $(HTML_BUILD)/macros.tex $(KATEX) $(FIG_SVG)
	rm -rf $(HTML_OUT)
	mkdir -p $(HTML_BUILD) $(HTML_OUT)
	cp html/style.css $(HTML_BUILD)/
	make4ht -B $(HTML_BUILD) -d $(HTML_OUT) -c html/config.cfg -e html/build.lua \
		-f html5+common_domfilters html/AnalisiUnoHtml.tex "3"
	cp html/statistiche.js $(HTML_OUT)/
	python3 html/postprocess.py $(HTML_BUILD)/AnalisiUnoHtml.aux $(HTML_OUT)
	python3 html/sito.py html/rimandi.json $(HTML_OUT)
	node html/katex_render.js $(HTML_BUILD)/macros.tex $(HTML_OUT)
	mkdir -p $(HTML_OUT)/katex/fonts
	cp $(KATEX)/katex.min.css $(HTML_OUT)/katex/
	cp $(KATEX)/fonts/*.woff2 $(HTML_OUT)/katex/fonts/

# versione HTML inglese (html/AnalisiUnoHtmlEn.tex), output in html/out/en/
# (da lanciare dopo make html, che svuota html/out)
# niente trattini nel nome: make4ht usa il percorso come pattern Lua
HTML_BUILD_EN = html/build_en
HTML_OUT_EN = $(HTML_OUT)/en
html-en: $(HTML_BUILD_EN)/macros.tex $(KATEX) $(FIG_SVG)
	rm -rf $(HTML_OUT_EN)
	mkdir -p $(HTML_BUILD_EN) $(HTML_OUT_EN)
	cp html/style.css $(HTML_BUILD_EN)/
	make4ht -B $(HTML_BUILD_EN) -d $(HTML_OUT_EN) -c html/config.cfg -e html/build.lua \
		-f html5+common_domfilters html/AnalisiUnoHtmlEn.tex "3"
	cp html/statistiche.js $(HTML_OUT_EN)/
	python3 html/postprocess.py $(HTML_BUILD_EN)/AnalisiUnoHtmlEn.aux $(HTML_OUT_EN)
	python3 html/sito.py html/rimandi.json $(HTML_OUT_EN) en
	node html/katex_render.js $(HTML_BUILD_EN)/macros.tex $(HTML_OUT_EN)
	mkdir -p $(HTML_OUT_EN)/katex/fonts
	cp $(KATEX)/katex.min.css $(HTML_OUT_EN)/katex/
	cp $(KATEX)/fonts/*.woff2 $(HTML_OUT_EN)/katex/fonts/

$(HTML_BUILD_EN)/macros.tex: html/tex_macros.py AnalisiUno-custom.tex
	mkdir -p $(HTML_BUILD_EN)
	python3 $< AnalisiUno-custom.tex $@ english

figures/%.svg: figures/%.pdf
	pdftocairo -svg $< $@

$(HTML_BUILD)/macros.tex: html/tex_macros.py AnalisiUno-custom.tex
	mkdir -p $(HTML_BUILD)
	python3 $< AnalisiUno-custom.tex $@

$(KATEX): html/package.json
	cd html && npm install --no-audit --no-fund
	touch $@

# vecchio esperimento con plasTeX
# devi scaricare il renderer MathJax e installarlo:
# sudo mv MathJax MathJaxS5 /usr/local/lib/python3.8/dist-packages/
html-plastex:
	plastex --renderer=MathJax --imager gspdfpng --split-level=1 PlasTex.tex

build_site: all
