export const guidanceSteps = Object.freeze(['prompt', 'example']);

export const localCompanion = Object.freeze({
  request({ kind, step }) {
    return { kind, step };
  }
});

/**
 * A provider can only choose a prewritten guidance slot. Its response is never rendered.
 * No learner identifier, answer or event is passed across this interface.
 */
export function companionGuidance(context, provider = localCompanion) {
  if (!guidanceSteps.includes(context.step)) throw new Error('Invalid guidance step');
  const input = Object.freeze({ kind: context.kind, step: context.step });
  try {
    const reply = provider.request(input);
    if (reply?.kind === context.kind && reply.step === context.step &&
        Object.keys(reply).length === 2) return input;
  } catch {
    // Guidance remains available with the in-process provider.
  }
  return localCompanion.request(input);
}
