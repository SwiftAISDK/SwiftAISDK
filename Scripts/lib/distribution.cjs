const {ensure} = require('./catalog.cjs');
const {accepts, compare} = require('./release.cjs');

function providerPair(units, latest, pins, closure) {
  const providers = units.filter(p => p.kind === 'provider' && latest.has(p.id));
  const core = pins.get('swift-ai-core');
  const floor = p => p.dependencies.find(d => d.package === 'swift-ai-core')?.from;
  let transition;
  for (const {id: older} of providers) {
    const published = latest.get(older);
    const from = floor(published);
    ensure(from, 'Missing published Core requirement for ' + older);
    for (const {id: newer} of providers) {
      if (older === newer || closure(older).has(newer) || closure(newer).has(older)) continue;
      if (accepts(from, core)) return {older, newer};
      if (compare(core, from) > 0 && !transition) {
        const upper = (Number(from.split('.')[0]) + 1) + '.0.0';
        transition = {older, newer, conflict: log =>
          log.includes('Dependencies could not be resolved') &&
          log.includes(`'${older}' ${published.version} depends on 'swift-ai-core' ${from}..<${upper}`) &&
          log.includes(`depends on 'swift-ai-core' ${core}.`)};
      }
    }
  }
  ensure(transition && providers.every(p => !accepts(floor(latest.get(p.id)), core) &&
    compare(core, floor(latest.get(p.id))) > 0 && accepts(floor(p), core)),
    'Need two independent providers on a compatible Core or a coordinated major migration');
  return transition;
}

module.exports = {providerPair};
