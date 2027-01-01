#!/usr/bin/env node
// 使い方（リポジトリ直下で実行する）:
//   cli.js select <plugins/name> <記録ファイル>                 対象のケース名を1行ずつ出す
//   cli.js record <plugins/name> <記録ファイル> <結果のJSON>    結果を記録ファイルに反映する
const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const { selectTargets, judgeCase, parseState, formatState, skillOf } = require('./targets');

const treeHash = (p) => execFileSync('git', ['rev-parse', `HEAD:${p}`], { encoding: 'utf8' }).trim();

// ケースと対象の skill の中身が同じなら同じ値。skill のタグがなければ全 skill を見る。
function caseKeys(plugin) {
  const evals = path.join(plugin, 'evals');
  const keys = {};
  for (const name of fs.readdirSync(evals)) {
    const promptPath = path.join(evals, name, 'prompt.md');
    if (!fs.existsSync(promptPath)) continue;
    const skill = skillOf(fs.readFileSync(promptPath, 'utf8'));
    const target = skill ? `${plugin}/skills/${skill}` : `${plugin}/skills`;
    keys[name] = `${treeHash(`${plugin}/evals/${name}`)}:${treeHash(target)}`;
  }
  return keys;
}

function main([command, pluginArg, stateFile, resultFile]) {
  const plugin = pluginArg.replace(/\/+$/, '');
  const state = fs.existsSync(stateFile) ? parseState(fs.readFileSync(stateFile, 'utf8')) : {};
  const keys = caseKeys(plugin);
  if (command === 'select') {
    for (const name of selectTargets(keys, state)) console.log(name);
  } else if (command === 'record') {
    for (const result of JSON.parse(fs.readFileSync(resultFile, 'utf8')).cases) {
      state[result.name] = { key: keys[result.name], status: judgeCase(result) };
    }
    fs.writeFileSync(stateFile, formatState(state));
  } else {
    throw new Error(`Unknown command: ${command}`);
  }
}

main(process.argv.slice(2));
