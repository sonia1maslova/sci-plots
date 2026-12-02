# Unified Scientific Plotting Guidelines (R-First Baseline + Open Innovation)

Researchers and AI coding agents can use this standalone style and usage guide. Apply these guidelines whenever designing, generating, modifying, or reviewing scientific figures across projects. Project-specific `agent_docs/figures.md` rules (e.g., brain surface renderers, mediation layouts, statistical test definitions) refine and take precedence for domain specifics.

## 1. Core Positioning: Quality Floor, Not a Ceiling
- **R-First Default**: For statistical figures (heatmaps, scatter/correlation, distributions, forest/lollipop, circular/polar, mediation, multi-panel layouts), prefer **R** (`ggplot2` / `patchwork` / `circlize`) because its grammar-of-graphics defaults provide a consistently high aesthetic floor. Use Python or other tools whenever they produce clearer or better-suited visuals.
- **Personal Plotting Kit Entry Points**:
  - R entry from the repository root: `r_plotting_kit.R`
  - Browse the [live gallery](https://sonia1maslova.github.io/sci-plots/) or [offline gallery](../gallery/index.html).
  - Palette files: [assets/colors/](../assets/colors/).
- **Reference Without Restriction (Encouraged Innovation)**:
  - Treat `r_plotting_kit` (theme `theme_yuhdua()`, palettes `load_palette()` / `load_colormap()`, 6 families × 16 variants, and `compare_variants()` for side-by-side try-on with identical data) as the **minimum quality & aesthetic baseline** and fast starting point.
  - **Do NOT blindly force every figure into existing templates.** If an evaluation of the data structure or scientific narrative suggests a more innovative, clearer, or better-suited visualization encoding, proactively propose and adopt it — as long as it meets or exceeds the core visual standards below.
- **Respect Existing Approved Scripts**: When revising existing figures or when a project already specifies an approved renderer (e.g., `plot_one_cifti.R` for brain surfaces), reuse and refine it rather than rewriting unnecessarily.
- **Feedback Loop (Grow the Kit)**: When a newly invented figure style works exceptionally well and is reusable across projects, suggest archiving it as a new variant in `r_plotting_kit` (following [HOW_TO_ADD_VARIANT.md](../HOW_TO_ADD_VARIANT.md)) and refreshing the gallery.

## 2. Core Visual Invariants (Minimum Standard Across All Styles)
Whether reusing a kit variant or designing an innovative new visualization, preserve these shared visual genes unless a specific figure explicitly requires an exception:
1. **PNG-Only by Default**: Export 300 DPI PNG by default (`save_pub_plot()` writes a companion `.meta.json` recording palette, dimensions, and provenance). Generate PDF or SVG **only** when explicitly requested via parameters (e.g., `formats = c("png", "pdf")`).
2. **Clean & Compact Layout**: White background, crisp black axes/text, keep only data-meaningful color, remove unnecessary gridlines and decorative clutter, and minimize wasted whitespace.
3. **All Text Labels Bold**: Figure titles, panel tags (`A`/`B`/`C`), axis titles and ticks, legend titles and items, colorbar titles and ticks, in-plot annotations, numeric labels, and significance markers must all be rendered bold.
4. **Typography & Math Notation**: Prefer Arial / sans bold for standard text; render mathematical and statistical symbols (*r*, *p*, *a*, *b*, *c*′ with proper prime glyph) in **bold italic** (e.g., R `plotmath` `bquote(bolditalic(...))`). Classify significance using unrounded *p* (`p < 0.001`, `p < 0.01`, `p < 0.05`; report exact value if non-significant).
5. **Consistent Physical Font Sizing**: Size figures and text relative to final publication width (e.g., single-column `85 mm`, 1.5-column `120 mm`, double-column `180 mm`) so visually equivalent text stays consistent across figures in the same manuscript.

## 3. Mandatory Delivery Checks
- Always inspect the actual exported PNG visually before finalizing (never rely solely on source code).
- Verify bold weights, bold-italic math symbols, absence of clipping/overlap, readable colorbar & tick sizing, and exact numeric agreement with the underlying statistical tables.
