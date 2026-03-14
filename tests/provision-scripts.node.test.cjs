const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const repoRoot = path.resolve(__dirname, '..');
const careSenseRoot = 'D:/BaiduNetdiskDownload/Git/CareSense';

function runPsScript(scriptName, args = []) {
  const scriptPath = path.join(repoRoot, 'scripts', scriptName);
  const result = spawnSync(
    'powershell.exe',
    ['-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', scriptPath, ...args],
    { encoding: 'utf8' }
  );
  return { ...result, scriptPath };
}

test('single-node dry run prints CareSense provision.py command', () => {
  const result = runPsScript('provision-node.ps1', [
    '-CareSenseRoot', careSenseRoot,
    '-Port', 'COM6',
    '-Ssid', 'TestHotspot',
    '-Password', 'secret',
    '-TargetIp', '127.0.0.1',
    '-TargetPort', '5005',
    '-NodeId', '1',
    '-TdmSlot', '0',
    '-TdmTotal', '4',
    '-DryRun',
  ]);

  assert.equal(result.status, 0, result.stderr || result.stdout);
  assert.match(result.stdout, /firmware\/esp32-csi-node\/provision\.py/i);
  assert.match(result.stdout, /--node-id 1/);
  assert.match(result.stdout, /--target-port 5005/);
  assert.match(result.stdout, /--tdm-slot 0/);
});

test('flash dry run prints esptool command derived from CareSense build flash_args', () => {
  const result = runPsScript('flash-node.ps1', [
    '-CareSenseRoot', careSenseRoot,
    '-Port', 'COM6',
    '-DryRun',
  ]);

  assert.equal(result.status, 0, result.stderr || result.stdout);
  assert.match(result.stdout, /py -m esptool/i);
  assert.match(result.stdout, /0x0.+bootloader\/bootloader\.bin/is);
  assert.match(result.stdout, /0x8000.+partition_table\/partition-table\.bin/is);
  assert.match(result.stdout, /0xf000.+ota_data_initial\.bin/is);
  assert.match(result.stdout, /0x20000.+esp32-csi-node\.bin/is);
});

test('four-node dry run prints four unique node and TDM combinations', () => {
  const result = runPsScript('provision-four-nodes.ps1', [
    '-CareSenseRoot', careSenseRoot,
    '-Ports', 'COM6,COM7,COM8,COM9',
    '-Ssid', 'TestHotspot',
    '-Password', 'secret',
    '-TargetIp', '127.0.0.1',
    '-TargetPort', '5005',
    '-DryRun',
  ]);

  assert.equal(result.status, 0, result.stderr || result.stdout);
  assert.match(result.stdout, /--node-id 1.+--tdm-slot 0.+--tdm-total 4/is);
  assert.match(result.stdout, /--node-id 2.+--tdm-slot 1.+--tdm-total 4/is);
  assert.match(result.stdout, /--node-id 3.+--tdm-slot 2.+--tdm-total 4/is);
  assert.match(result.stdout, /--node-id 4.+--tdm-slot 3.+--tdm-total 4/is);
});

test('checklist mentions the 2 plus 2 USB workflow and external power', () => {
  const result = runPsScript('print-checklist.ps1');

  assert.equal(result.status, 0, result.stderr || result.stdout);
  assert.match(result.stdout, /2 \+ 2/i);
  assert.match(result.stdout, /外部供电|充电头|移动电源|external power|power bank/i);
  assert.match(result.stdout, /四块板同时在线|all four boards online/i);
});
