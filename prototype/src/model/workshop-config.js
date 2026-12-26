const relationTypes = new Set(['prerequisite', 'related', 'supports', 'applies', 'transfersTo']);
const taskKinds = new Set(['quantity', 'decomposition', 'bundle', 'unbundle', 'place', 'build']);

export function validateGraph(graph) {
  const ids = new Set(graph.competencies.map(item => item.id));
  if (ids.size !== graph.competencies.length || ids.has(undefined)) throw new Error('Invalid competency IDs');
  const prerequisites = new Map([...ids].map(id => [id, []]));
  for (const { from, to, type } of graph.relations) {
    if (!ids.has(from) || !ids.has(to) || !relationTypes.has(type)) {
      throw new Error('Invalid competency relation');
    }
    if (type === 'prerequisite') prerequisites.get(from).push(to);
  }
  const visiting = new Set();
  const checked = new Set();
  function visit(id) {
    if (visiting.has(id)) throw new Error('Cyclic competency prerequisite');
    if (checked.has(id)) return;
    visiting.add(id);
    prerequisites.get(id).forEach(visit);
    visiting.delete(id);
    checked.add(id);
  }
  ids.forEach(visit);
  return prerequisites;
}

export function validateNumberWorkshop(workshop, curriculum, graph, rules) {
  const competencies = validateGraph(graph);
  const ranges = workshop.ranges.map(range => range.max);
  if (new Set(ranges).size !== ranges.length || Math.max(...ranges) > 1000 ||
      !workshop.representations.includes(workshop.defaultRepresentation) ||
      !workshop.bundling.includes(workshop.defaultBundling)) {
    throw new Error('Invalid workshop defaults');
  }
  const taskIds = new Set();
  for (const { max, grades, tasks, ticks } of workshop.ranges) {
    if (!Number.isSafeInteger(max) || max <= 0 || !Number.isInteger(ticks) || ticks < 1 ||
        max % ticks !== 0 || !grades.length || grades.some(grade => !curriculum.grades.includes(grade)) ||
        !tasks.length || tasks.every(task => task.transfer)) {
      throw new Error('Invalid number range');
    }
    for (const { id, competency, kind, value, part } of tasks) {
      if (!id || taskIds.has(id) || !competencies.has(competency) || !taskKinds.has(kind) ||
          !Number.isSafeInteger(value) || value < 0 || value > max) {
        throw new Error('Invalid workshop task');
      }
      if (kind === 'decomposition' && (!Number.isSafeInteger(part) || part < 0 || part > value)) {
        throw new Error('Invalid decomposition part');
      }
      if (kind === 'bundle' && (!Number.isInteger(part) || part < 0 || part > 2 || value < 10 ** (part + 1))) {
        throw new Error('Invalid bundling level');
      }
      if (kind === 'unbundle' && (!Number.isInteger(part) || part < 1 || part > 3 || Math.floor(value / 10 ** part) % 10 === 0)) {
        throw new Error('Invalid unbundling level');
      }
      if (kind === 'bundle' && Math.floor(value / 10 ** (part + 1)) % 10 === 0) {
        throw new Error('Missing target bundle');
      }
      if (kind === 'place' && (!Number.isInteger(part) || part < 0 || part > 3)) {
        throw new Error('Invalid place value level');
      }
      taskIds.add(id);
    }
  }
  const limits = Object.entries(rules).filter(([key]) => key !== 'version');
  if (!rules.version || limits.some(([, value]) => !Number.isSafeInteger(value) || value < 1) ||
      rules.independentTasks > rules.consolidatedTasks || rules.consolidationDays < 2) {
    throw new Error('Invalid observation thresholds');
  }
}
