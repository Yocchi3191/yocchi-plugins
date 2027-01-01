const test = require('node:test');
const assert = require('node:assert');
const { selectTargets, judgeCase, parseState, formatState, skillOf } = require('./targets');

test('変更があったケースを先に、次に記録がないか未採点のケースを選ぶ', () => {
  const keys = { new_case: 'n', changed: 'c2', unscored: 'u', passed: 'p', failed: 'f' };
  const state = {
    changed: { key: 'c1', status: 'passed' },
    unscored: { key: 'u', status: 'unscored' },
    passed: { key: 'p', status: 'passed' },
    failed: { key: 'f', status: 'failed' },
  };
  assert.deepStrictEqual(selectTargets(keys, state), ['changed', 'new_case', 'unscored']);
});

test('全runが合格ならpassed、1つでも不合格ならfailed', () => {
  const run = (passed) => ({ passed, error: null, skippedPaidGraders: false });
  assert.strictEqual(judgeCase({ runsPerCase: 2, arms: { with: [run(true), run(true)] } }), 'passed');
  assert.strictEqual(judgeCase({ runsPerCase: 2, arms: { with: [run(true), run(false)] } }), 'failed');
});

test('エラー、採点の省略、runの不足はunscored', () => {
  const ok = { passed: true, error: null, skippedPaidGraders: false };
  assert.strictEqual(judgeCase({ runsPerCase: 1, arms: { with: [{ ...ok, error: 'api' }] } }), 'unscored');
  assert.strictEqual(judgeCase({ runsPerCase: 1, arms: { with: [{ ...ok, skippedPaidGraders: true }] } }), 'unscored');
  assert.strictEqual(judgeCase({ runsPerCase: 3, arms: { with: [ok] } }), 'unscored');
});

test('記録はコメント本文との間で往復できる。空の本文は空の記録', () => {
  const state = { a: { key: 'k', status: 'passed' } };
  assert.deepStrictEqual(parseState(formatState(state)), state);
  assert.deepStrictEqual(parseState(''), {});
});

test('skillのタグからskill名を取る', () => {
  assert.strictEqual(skillOf('---\ntags: [issue-1, skill-recall-decision]\n---\n'), 'recall-decision');
  assert.strictEqual(skillOf('---\ntags: [issue-1]\n---\n'), null);
});
