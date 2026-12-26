const test = require('node:test');
const assert = require('node:assert/strict');
const {minimumGraph, independentUpgrade} = require('../lib/public-graphs.cjs');

function unit(id, version, dependencies = {}) {
  return {package: id, version, dependencies: Object.entries(dependencies).map(([name, from]) => ({package: name, from}))};
}
function history(...rows) {
  const versions = new Map();
  for (const p of rows) {
    if (!versions.has(p.package)) versions.set(p.package, []);
    versions.get(p.package).push(p);
  }
  return versions;
}

test('minimum graph discards obsolete transitive dependencies after a floor increases', () => {
  const root = unit('provider', '1.0.0', {a:'1.0.0', b:'1.0.0'});
  const graph = minimumGraph(root, history(root, unit('a','1.0.0',{old:'1.0.0'}),
    unit('a','1.1.0',{current:'1.0.0'}), unit('a','1.2.0'), unit('b','1.0.0',{a:'1.1.0'}),
    unit('old','1.0.0'), unit('current','1.0.0')));
  assert.deepEqual([...graph.keys()].sort(), ['a','b','current','provider']);
  assert.equal(graph.get('a').version, '1.1.0');
});
test('minimum graph rejects missing and incompatible bounds', () => {
  const root = unit('p','1.0.0',{a:'1.0.0', b:'1.0.0'});
  assert.throws(() => minimumGraph(root, history(root)), /No published minimum/);
  assert.throws(() => minimumGraph(root, history(root, unit('a','1.0.0'),unit('a','2.0.0'),
    unit('b','1.0.0',{a:'2.0.0'}))), /No published minimum/);
});

test('independent upgrade stays in one Core major and prefers the latest eligible generation', () => {
  const c='swift-ai-core', a='swift-ai-anthropic', o='swift-ai-openai';
  const provider=(name,v,from)=>unit(name,v,{[c]:from});
  const versions=history(unit(c,'1.10.0'),unit(c,'2.0.0'),provider(a,'1.0.0','1.0.0'),
    provider(a,'1.8.0','1.9.0'),provider(a,'1.9.0','2.0.0'),provider(o,'1.8.0','1.9.0'),provider(o,'1.9.0','2.0.0'));
  const pair=independentUpgrade(versions);
  assert.equal(pair.pins.get(c).version,'1.10.0');
  assert.equal(pair.pins.get(o).version,'1.8.0');
  assert.deepEqual([pair.before.version,pair.after.version],['1.0.0','1.8.0']);
  versions.get(a).push(provider(a,'1.9.1','2.0.0'));
  const current=independentUpgrade(versions);
  assert.equal(current.pins.get(c).version,'2.0.0');
  assert.equal(current.pins.get(o).version,'1.9.0');
  assert.deepEqual([current.before.version,current.after.version],['1.9.0','1.9.1']);
  versions.get(a).splice(1,1);
  versions.get(a).pop();
  assert.throws(()=>independentUpgrade(versions),/No two published/);
});
