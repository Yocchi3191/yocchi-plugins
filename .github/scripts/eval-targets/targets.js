// eval の日次実行で、対象のケースを選び、結果を記録するための関数。
const STATE_MARKER = '<!-- eval-state -->';

// 変更があったケースを先に、次に記録がないか未採点のケースを返す。
function selectTargets(keys, state) {
  const names = Object.keys(keys).sort();
  const changed = names.filter((n) => state[n] && state[n].key !== keys[n]);
  const pending = names.filter(
    (n) => !state[n] || (state[n].key === keys[n] && state[n].status === 'unscored'),
  );
  return [...changed, ...pending];
}

function judgeCase(result) {
  const runs = result.arms.with;
  if (runs.length < result.runsPerCase || runs.some((r) => r.error || r.skippedPaidGraders)) {
    return 'unscored';
  }
  return runs.every((r) => r.passed) ? 'passed' : 'failed';
}

function parseState(text) {
  const match = text.match(/```json\r?\n([\s\S]*?)\r?\n```/);
  return match ? JSON.parse(match[1]) : {};
}

function formatState(state) {
  return `${STATE_MARKER}\neval の実行記録（日次実行が更新する）\n\n\`\`\`json\n${JSON.stringify(state, null, 1)}\n\`\`\`\n`;
}

function skillOf(prompt) {
  const match = prompt.match(/^tags:.*?\bskill-([a-z0-9-]+)/m);
  return match ? match[1] : null;
}

module.exports = { selectTargets, judgeCase, parseState, formatState, skillOf };
