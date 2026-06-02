#!/usr/bin/env node
/**
 * Writes reports/summary.md for CircleCI artifacts from JUnit output.
 */
const fs = require('fs');
const path = require('path');

const reportsDir = path.join(__dirname, '..', 'reports');
const junitPath = path.join(reportsDir, 'junit.xml');
const summaryPath = path.join(reportsDir, 'summary.md');

function parseJUnit(xml) {
  const suiteMatch = xml.match(/<testsuite[^>]*>/);
  if (!suiteMatch) return null;

  const attrs = suiteMatch[0];
  const get = (name) => {
    const m = attrs.match(new RegExp(`${name}="([^"]*)"`));
    return m ? m[1] : '';
  };

  const failures = [];
  const caseRegex = /<testcase[^>]*name="([^"]*)"[^>]*>([\s\S]*?)<\/testcase>/g;
  let match;
  while ((match = caseRegex.exec(xml)) !== null) {
    const name = match[1];
    const body = match[2];
    if (body.includes('<failure') || body.includes('<error')) {
      const msg = body.match(/<failure[^>]*>([\s\S]*?)<\/failure>/) ||
        body.match(/<error[^>]*>([\s\S]*?)<\/error>/);
      failures.push({ name, message: msg ? msg[1].trim().slice(0, 500) : 'Unknown error' });
    }
  }

  return {
    name: get('name') || 'car-oil-change',
    tests: Number(get('tests') || 0),
    failures: Number(get('failures') || 0),
    errors: Number(get('errors') || 0),
    time: get('time') || '',
    failedCases: failures,
  };
}

function main() {
  const buildUrl = process.env.CIRCLE_BUILD_URL || '(local)';
  const branch = process.env.CIRCLE_BRANCH || '(local)';
  const job = process.env.CIRCLE_JOB || 'car-oil-change-e2e';
  const workflowId = process.env.CIRCLE_WORKFLOW_ID || '';

  let parsed = null;
  if (fs.existsSync(junitPath)) {
    parsed = parseJUnit(fs.readFileSync(junitPath, 'utf8'));
  }

  const passed = parsed
    ? parsed.failures === 0 && parsed.errors === 0 && parsed.tests > 0
    : false;

  const lines = [
    '# Car oil change – E2E test results',
    '',
    `| Field | Value |`,
    `| --- | --- |`,
    `| Status | **${passed ? 'PASSED' : 'FAILED'}** |`,
    `| Job | \`${job}\` |`,
    `| Branch | \`${branch}\` |`,
    `| Build | ${buildUrl} |`,
  ];

  if (parsed) {
    lines.push(
      `| Tests | ${parsed.tests} |`,
      `| Failures | ${parsed.failures} |`,
      `| Errors | ${parsed.errors} |`,
      `| Duration (s) | ${parsed.time} |`
    );
  } else {
    lines.push('', '_No JUnit report found at `reports/junit.xml`._');
  }

  lines.push(
    '',
    '## Scenario',
    '',
    '1. Open **Maintenance Tracker**',
    '2. Tap **Car** → **Oil Change**',
    '3. Confirm maintenance completed',
    '4. Tap **Set Reminder**',
    '5. Assert **Reminder set** confirmation and **Next service due**',
    '',
    '## Artifacts',
    '',
    '- `reports/junit.xml` – machine-readable results (CircleCI **Tests** tab)',
    '- `reports/summary.md` – this file',
    '- `appium-logs/appium.log` – Appium server log (on failure or always per config)',
    ''
  );

  if (parsed?.failedCases?.length) {
    lines.push('## Failure details', '');
    for (const f of parsed.failedCases) {
      lines.push(`### ${f.name}`, '', '```', f.message, '```', '');
    }
  }

  if (workflowId) {
    lines.push(`_Workflow ID: \`${workflowId}\`_`, '');
  }

  fs.mkdirSync(reportsDir, { recursive: true });
  fs.writeFileSync(summaryPath, lines.join('\n'));
  console.log(`Wrote ${summaryPath}`);
  console.log(`Result: ${passed ? 'PASSED' : 'FAILED'}`);
}

main();
