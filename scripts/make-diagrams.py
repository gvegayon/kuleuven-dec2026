# Usage: python3 scripts/make-diagrams.py fig
# Generates the bipartite (individual -> behaviors) diagrams for the deck.
# Geometry only: colours live in style.scss (svg.diagram rules).
import os, sys
out = sys.argv[1]
B = ["Alcohol", "Tobacco", "Marijuana"]

def block(x0, on, new=(), person_cls="person", person_label="", y0=0, w=150, h=46, gap=72, px=None,
          labels=B, gone=()):
    """One individual with its outcomes. on/new/gone: sets of outcome indices
    (gone = a tie that just ended, drawn dashed to an inactive outcome)."""
    px = x0 + 40 if px is None else px
    rx = x0 + 120
    cy0 = y0 + 30
    py = cy0 + gap * (len(labels) - 1) / 2
    s = []
    for k, b in enumerate(labels):
        cy = cy0 + k * gap
        if k in on or k in new or k in gone:
            cls = "tie-new" if k in new else ("tie-gone" if k in gone else "tie")
            s.append(f'<line class="{cls}" x1="{px}" y1="{py}" x2="{rx}" y2="{cy}"/>')
    s.append(f'<circle class="{person_cls}" cx="{px}" cy="{py}" r="17"/>')
    if person_label:
        s.append(f'<text class="person-label" x="{px}" y="{py + 6}" text-anchor="middle">{person_label}</text>')
    for k, b in enumerate(labels):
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

# Data structure, general case (outcomes A-D) ----------------------------------
G = ["A", "B", "C", "D"]
g0 = block(250, {0, 2, 3}, labels=G, w=60, gap=64)
g1 = block(570, {0, 2}, new={1}, gone={3}, labels=G, w=60, gap=64)
gaxis = ('<line class="axis" x1="200" y1="290" x2="760" y2="290" marker-end="url(#gen-arrow)"/>'
         '<line class="axis" x1="400" y1="280" x2="400" y2="300"/>'
         '<line class="axis" x1="720" y1="280" x2="720" y2="300"/>'
         '<text class="small muted" x="400" y="325" text-anchor="middle">0</text>'
         '<text class="small muted" x="720" y="325" text-anchor="middle">1</text>'
         '<text class="small muted" x="770" y="296">Time</text>')
gnotes = (
    '<path class="note-arrow" d="M150,62 C200,60 260,90 360,94" marker-end="url(#gen-note)"/>'
    '<text class="small muted" x="10" y="40">Data: presence or</text>'
    '<text class="small muted" x="10" y="62">absence of ties</text>'
    '<text class="small muted" x="10" y="84">to outcomes</text>'
    '<path class="note-arrow" d="M120,212 C150,180 230,140 268,128" marker-end="url(#gen-note)"/>'
    '<text class="small muted" x="10" y="236">Individuals are</text>'
    '<text class="small muted" x="10" y="258">modeled individually</text>'
    '<text class="small muted" x="770" y="100">From 0 to 1, the</text>'
    '<text class="small muted" x="770" y="122">individual <tspan class="rust">started B</tspan></text>'
    '<text class="small muted" x="770" y="144">and <tspan class="ended">ended D</tspan></text>')
gdefs = ('<defs>'
         '<marker id="gen-arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
         '<path d="M0,0 L10,5 L0,10 z" class="arrowhead"/></marker>'
         '<marker id="gen-note" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto">'
         '<path d="M0,0 L10,5 L0,10 z" class="arrowhead"/></marker></defs>')
gen = (gdefs + '\n  ' + gaxis + '\n  <g>\n  ' + g0 + '\n  </g>\n  <g class="fragment">\n  ' + g1 +
       '\n  </g>\n  <g class="fragment">' + gnotes + '</g>')
svg("diag-defm-general.svg", "0 0 940 335", gen,
    "General case: one individual and outcomes A to D at times 0 and 1; between 0 and 1 the individual started B and ended D.")
