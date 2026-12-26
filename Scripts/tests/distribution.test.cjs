const test = require('node:test');
const assert = require('node:assert/strict');
const {providerPair} = require('../lib/distribution.cjs');
const provider = (id, from) => ({id, kind:'provider', version:'1.4.0',
  dependencies:[{package:'swift-ai-core', from}]});
const candidates = ['a','b','c'].map(id => provider(id, '2.0.0'));
const pins = new Map([['swift-ai-core','2.0.0']]);
const published = new Map(candidates.map(({id}) => [id, provider(id,'1.9.0')]));
const closure = id => new Set(id === 'a' ? ['a','b'] : [id]);

test('mixed verification prefers an independent compatible published provider', () => {
  const latest = new Map(published).set('b', provider('b','2.0.0'));
  assert.deepEqual(providerPair(candidates, latest, pins, closure), {older:'b', newer:'c'});
});
test('a coordinated major migration expects only the specific SwiftPM dependency conflict', () => {
  const {older,newer,conflict} = providerPair(candidates, published, pins, closure);
  assert.deepEqual([older,newer], ['a','c']);
  const log = "Dependencies could not be resolved because 'a' 1.4.0 depends on 'swift-ai-core' 1.9.0..<2.0.0 and 'consumer' depends on 'swift-ai-core' 2.0.0.";
  assert(conflict(log));
  for (const cause of ['network error', log.replace('1.9.0','1.8.0'), log.replace('2.0.0.', '2.0.1.'), log.replace("'a'", "'b'")]) {
    assert(!conflict(cause));
  }
  assert.throws(() => providerPair([...candidates, provider('d','1.0.0')],
    new Map(published).set('d',provider('d','1.0.0')), pins, closure), /coordinated/);
  assert.throws(() => providerPair(candidates, published, new Map([['swift-ai-core','1.8.0']]), closure), /coordinated/);
});
