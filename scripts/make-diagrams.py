# Usage: python3 scripts/make-diagrams.py fig
# Generates the bipartite (individual -> behaviors) diagrams for the deck.
# Geometry only: colours live in style.scss (svg.diagram rules).
import os, sys
out = sys.argv[1]
B = ["Alcohol", "Tobacco", "Marijuana"]

def block(x0, on, new=(), person_cls="person", person_label="", y0=0, w=150, h=46, gap=72, px=None):
    """One individual with three behaviors. on/new: sets of behavior indices."""
    px = x0 + 40 if px is None else px
    rx = x0 + 120
    cy0 = y0 + 30
    py = cy0 + gap
    s = []
    for k, b in enumerate(B):
        cy = cy0 + k * gap
        if k in on or k in new:
            cls = "tie-new" if k in new else "tie"
            s.append(f'<line class="{cls}" x1="{px}" y1="{py}" x2="{rx}" y2="{cy}"/>')
    s.append(f'<circle class="{person_cls}" cx="{px}" cy="{py}" r="17"/>')
    if person_label:
        s.append(f'<text class="person-label" x="{px}" y="{py + 6}" text-anchor="middle">{person_label}</text>')
    for k, b in enumerate(B):
        cy = cy0 + k * gap
        active = k in on or k in new
        s.append(f'<rect class="{"behavior" if active else "behavior-off"}" x="{rx}" y="{cy - h/2}" width="{w}" height="{h}" rx="6"/>')
        s.append(f'<text class="{"behavior-text" if active else "behavior-off-text"}" x="{rx + w/2}" y="{cy + 7}" text-anchor="middle">{b}</text>')
    return "\n  ".join(s)

def svg(name, vb, body, label):
    with open(os.path.join(out, name), "w") as f:
        f.write(f'<svg class="diagram defm" viewBox="{vb}" role="img" aria-label="{label}">\n  {body}\n</svg>\n')

# Motif cards ----------------------------------------------------------------
svg("diag-motif-intercept.svg", "0 0 280 200", block(0, {0}),
    "Motif {y0}: the individual uses alcohol.")
svg("diag-motif-covariate.svg", "0 0 280 200",
    block(0, {0}, person_cls="person-alt", person_label="F"),
    "Motif {y0} x Female: a female individual uses alcohol.")
svg("diag-motif-cooccurrence.svg", "0 0 280 200", block(0, {0, 1}),
    "Motif {y0, y1}: the individual uses alcohol and tobacco.")
svg("diag-motif-triad.svg", "0 0 280 200", block(0, {0, 1, 2}),
    "Motif {y0, y1, y2}: the individual uses all three.")
trans = (block(0, {0}) +
         '\n  <line class="step" x1="282" y1="102" x2="318" y2="102" marker-end="url(#motif-arrow)"/>' +
         '\n  ' + block(330, {0}, new={1}) +
         '\n  <text class="small muted" x="140" y="236" text-anchor="middle">t − 1</text>' +
         '\n  <text class="small muted" x="470" y="236" text-anchor="middle">t</text>')
trans = ('<defs><marker id="motif-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
         '<path d="M0,0 L10,5 L0,10 z" class="arrowhead"/></marker></defs>\n  ' + trans)
svg("diag-motif-transition.svg", "0 0 610 245", trans,
    "Motif {y0, 0y1} > {y0, y1}: alcohol but no tobacco at t-1, then both at t.")

# Data structure, health version ---------------------------------------------
w1 = block(60, {1})
w2 = block(480, {1}, new={0})
axis = ('<line class="axis" x1="40" y1="250" x2="850" y2="250" marker-end="url(#data-arrow)"/>'
        '<line class="axis" x1="255" y1="240" x2="255" y2="260"/>'
        '<line class="axis" x1="675" y1="240" x2="675" y2="260"/>'
        '<text class="small muted" x="255" y="285" text-anchor="middle">Wave 1</text>'
        '<text class="small muted" x="675" y="285" text-anchor="middle">Wave 2</text>'
        '<text class="small muted" x="860" y="256">Time</text>')
data = ('<defs><marker id="data-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
        '<path d="M0,0 L10,5 L0,10 z" class="arrowhead"/></marker></defs>\n  ' +
        axis + '\n  <g>\n  ' + w1 + '\n  </g>\n  <g class="fragment">\n  ' + w2 + '\n  </g>')
svg("diag-defm-data.svg", "0 0 920 295", data,
    "One adolescent as a bipartite network: tobacco at wave 1; tobacco and alcohol at wave 2, with the new alcohol tie highlighted.")
