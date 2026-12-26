const {ensure} = require('./catalog.cjs');
const {accepts} = require('./release.cjs');

// The version lists are sorted from the oldest release to the newest.
// A historical version may have its own dependencies. Recompute the reachable
// set each time a newly discovered lower bound changes a selected receipt.
function minimumGraph(root, versions) {
  let selected = new Map([[root.package, root]]);
  for (let pass = 0; pass <= versions.size; pass++) {
    const floors = new Map(), seen = new Set();
    function visit(id) {
      if (seen.has(id) || !selected.has(id)) return;
      seen.add(id);
      for (const dep of selected.get(id).dependencies) {
        if (!floors.has(dep.package)) floors.set(dep.package, new Set());
        floors.get(dep.package).add(dep.from);
        visit(dep.package);
      }
    }
    visit(root.package);
    const next = new Map([[root.package, root]]);
    for (const [id, bounds] of floors) {
      const match = versions.get(id)?.find(p => [...bounds].every(from => accepts(from, p.version)));
      ensure(match, 'No published minimum for ' + id + ' reachable from ' + root.package);
      next.set(id, match);
    }
    if (next.size === selected.size && [...next].every(([id,p]) => selected.get(id) === p)) return next;
    selected = next;
  }
  throw new Error('Public minimum dependencies did not stabilize for ' + root.package);
}

// Exercise one independent provider bump while every other pin stays fixed.
// On the first release of a Core major there can be only one compatible
// Anthropic tag. In that case run the independent bump in the prior generation.
// The latest generation is always exercised separately by MixedProviders.
function independentUpgrade(versions) {
  const core = 'swift-ai-core', independent = 'swift-ai-anthropic';
  const entries = versions.get(independent) ?? [];
  if (entries.length < 2) return null;
  for (const base of [...versions.get(core)].reverse()) {
    const withCore = item => item.dependencies.some(dep =>
      dep.package === core && accepts(dep.from, base.version));
    const candidates = entries.filter(withCore);
    if (candidates.length < 2) continue;
    const pins = new Map([[core, base]]);
    for (const [id, list] of versions) {
      if (id === core) continue;
      const chosen = list.filter(withCore).at(-1);
      if (chosen) pins.set(id, chosen);
    }
    if (!pins.has('swift-ai-openai')) continue;
    return {independent, pins, before: candidates[0], after: candidates.at(-1)};
  }
  throw new Error('No two published Anthropic tags share a Core version with OpenAI');
}
module.exports = {minimumGraph, independentUpgrade};
