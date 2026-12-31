#!/usr/bin/env node
// 処理待ちの会話の記録の一覧（.git/stock-pending）を扱う。stock-sync.sh から呼ぶ。
// 使い方: node stock-queue.js enqueue|count|list|extract|done <一覧のパス> [引数]
//   enqueue: 標準入力の SessionEnd の JSON から、セッション識別子とパスを追記する（同じ識別子は追記しない）
//   count / list: 件数 / 識別子の一覧
//   extract <識別子> <番号>: 会話の記録から、ユーザーと AI の発言のテキストだけを、200行ごとの n 番目を出す
//   done <識別子>: 一覧から消す
// 一覧の1行: 識別子<TAB>パス<TAB>追記した時刻
const fs = require('fs');
const [cmd, file, a1, a2] = process.argv.slice(2);
const CHUNK = 200;

const read = () => (fs.existsSync(file) ? fs.readFileSync(file, 'utf8').split('\n').filter(Boolean).map((l) => l.split('\t')) : []);
const write = (rows) => fs.writeFileSync(file, rows.map((r) => r.join('\t') + '\n').join(''));

function text(content) {
  if (typeof content === 'string') return content;
  if (!Array.isArray(content)) return '';
  return content.filter((b) => b && b.type === 'text' && typeof b.text === 'string').map((b) => b.text).join('\n');
}

function lines(path) {
  const out = [];
  for (const raw of fs.readFileSync(path, 'utf8').split('\n')) {
    let d; try { d = JSON.parse(raw); } catch { continue; }
    if ((d.type !== 'user' && d.type !== 'assistant') || d.isMeta || d.isSidechain) continue;
    const t = text(d.message && d.message.content).trim();
    if (!t || /^<(system-reminder|command-|local-command)/.test(t)) continue;
    const who = d.type === 'user' ? 'ユーザー' : 'AI';
    t.split('\n').forEach((l, i) => out.push(i === 0 ? `${who}: ${l}` : l));
  }
  return out;
}

try {
  if (cmd === 'enqueue') {
    const d = JSON.parse(fs.readFileSync(0, 'utf8'));
    if (!d.session_id || !d.transcript_path) throw new Error('session_id か transcript_path が無い');
    const rows = read();
    if (!rows.some((r) => r[0] === d.session_id)) {
      fs.appendFileSync(file, [d.session_id, d.transcript_path, new Date().toISOString()].join('\t') + '\n');
    }
  } else if (cmd === 'count') {
    console.log(read().length);
  } else if (cmd === 'list') {
    read().forEach((r) => console.log(r[0]));
  } else if (cmd === 'extract') {
    const row = read().find((r) => r[0] === a1);
    if (!row) { console.error(`一覧に ${a1} が無い`); process.exit(1); }
    if (!fs.existsSync(row[1])) {
      write(read().filter((r) => r[0] !== a1));
      console.error(`会話の記録が無いので、一覧から消した: ${a1}`);
      process.exit(1);
    }
    const all = lines(row[1]);
    const total = Math.max(1, Math.ceil(all.length / CHUNK));
    const n = Number(a2);
    if (!(n >= 1 && n <= total)) { console.error(`番号は 1〜${total}`); process.exit(1); }
    console.log(`# 抜粋 ${n}/${total}`);
    console.log(all.slice((n - 1) * CHUNK, n * CHUNK).join('\n'));
  } else if (cmd === 'done') {
    write(read().filter((r) => r[0] !== a1));
  } else {
    console.error('使い方: stock-queue.js enqueue|count|list|extract|done <一覧のパス>');
    process.exit(1);
  }
} catch (e) {
  console.error(`stock-queue: ${e.message}`);
  process.exit(1);
}
