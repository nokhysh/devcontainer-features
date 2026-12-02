#!/usr/bin/env bash
set -euo pipefail
source dev-container-features-test-lib
for tool in git ssh curl rg jq less ps node npm codex; do
  check "${tool} is available" bash -c "command -v '${tool}'"
done
check "ps can inspect processes" ps -p 1 -o pid=,comm=
check "Codex starts" codex --version
check "Git repository can be created" bash -c 'dir=$(mktemp -d); git -C "$dir" init -q; git -C "$dir" status --porcelain; rm -rf "$dir"'
check "Shared CLI functional workflows" python3 - <<'PYSMOKE'
import functools
import http.server
import json
import os
from pathlib import Path
import subprocess
import tempfile
import threading
from urllib.parse import urlparse, unquote


def run(args, *, cwd=None, env=None, input=None, timeout=35):
    result = subprocess.run(args, cwd=cwd, env=env, input=input, text=True, capture_output=True, timeout=timeout)
    if result.returncode:
        # Avoid logging database connection parameters or user configuration.
        raise AssertionError(f'{Path(args[0]).name}: exit {result.returncode}: {result.stderr[-500:]}')
    return result.stdout


with tempfile.TemporaryDirectory(prefix='shared-tools-smoke-') as directory:
    root = Path(directory)
    repo = root / 'repo'
    repo.mkdir()
    remote = root / 'remote.git'
    git_env = dict(os.environ, GIT_CONFIG_NOSYSTEM='1', GIT_CONFIG_GLOBAL='/dev/null')
    run(['git', 'init', '-q', str(repo)], env=git_env)
    run(['git', 'init', '--bare', '-q', str(remote)], env=git_env)
    (repo / 'sample.txt').write_text('sensor=42\n')
    run(['git', 'add', 'sample.txt'], cwd=repo, env=git_env)
    run(['git', '-c', 'user.name=Tool smoke test', '-c', 'user.email=tool-test@example.invalid', 'commit', '-qm', 'Verify tooling'], cwd=repo, env=git_env)
    run(['git', 'push', '-q', str(remote), 'HEAD:refs/heads/verify'], cwd=repo, env=git_env)
    assert run(['git', '--git-dir', str(remote), 'show', 'verify:sample.txt'], env=git_env) == 'sensor=42\n'
    print('PASS Git: init, commit, push to temporary local remote', flush=True)

    key = root / 'test-key'
    run(['ssh-keygen', '-q', '-t', 'ed25519', '-N', '', '-f', str(key)])
    assert run(['ssh-keygen', '-y', '-f', str(key)]).strip().startswith('ssh-ed25519 ')
    assert 'hostname example.invalid' in run(['ssh', '-G', '-F', '/dev/null', 'example.invalid'])
    print('PASS SSH: temporary key generation, public-key derivation, client configuration', flush=True)

    assert 'sensor=42' in run(['rg', '^sensor=', str(repo / 'sample.txt')])
    assert run(['jq', '-r', '.value + 1'], input='{"value":41}') .strip() == '42'
    assert 'sensor=42' in run(['less', '-F', '-X', str(repo / 'sample.txt')])
    print('PASS rg / jq / less: text search, JSON calculation, file display', flush=True)

    class QuietHandler(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *args):
            pass

    handler = functools.partial(QuietHandler, directory=str(repo))
    server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), handler)
    worker = threading.Thread(target=server.serve_forever, daemon=True)
    worker.start()
    try:
        assert run(['curl', '--fail', '--silent', '--show-error', f'http://127.0.0.1:{server.server_port}/sample.txt']) == 'sensor=42\n'
    finally:
        server.shutdown()
        server.server_close()
        worker.join()
    print('PASS curl: HTTP download from temporary local server', flush=True)

    assert run(['node', '-e', 'console.log(JSON.parse(process.argv[1]).value + 1)', '{"value":41}']).strip() == '42'
    package = root / 'package'
    package.mkdir()
    (package / 'package.json').write_text(json.dumps({'name':'shared-tool-smoke-fixture','version':'1.0.0','main':'index.js'}))
    (package / 'index.js').write_text('module.exports = 42;\n')
    project = root / 'node-project'
    project.mkdir()
    (project / 'package.json').write_text('{"name":"smoke-consumer","version":"1.0.0","private":true}')
    npm_env = dict(os.environ, npm_config_cache=str(root / 'npm-cache'))
    run(['npm', 'install', '--offline', '--ignore-scripts', '--no-audit', '--no-fund', str(package)], cwd=project, env=npm_env)
    assert run(['node', '-e', 'console.log(require("shared-tool-smoke-fixture"))'], cwd=project).strip() == '42'
    print('PASS Node.js / npm: execute JS, offline package install, require installed package', flush=True)

    pid = run(['ps', '-p', str(os.getpid()), '-o', 'pid=']).strip()
    assert pid == str(os.getpid())
    print('PASS ps: inspect the running test process', flush=True)

    codex_env = dict(os.environ, CODEX_HOME=str(root / 'codex-test'))
    Path(codex_env['CODEX_HOME']).mkdir()
    try:
        started = json.loads(run(['codex', 'app-server', 'daemon', 'start'], env=codex_env, timeout=40))
        running = json.loads(run(['codex', 'app-server', 'daemon', 'version'], env=codex_env))
        assert started['status'] in ('started', 'running')
        assert running['status'] == 'running'
    finally:
        run(['codex', 'app-server', 'daemon', 'stop'], env=codex_env, timeout=20)
    print('PASS Codex: start, check, stop isolated background server', flush=True)

    if os.environ.get('DATABASE_URL'):
        db = urlparse(os.environ['DATABASE_URL'])
        pg_env = dict(os.environ, PGHOST=db.hostname or '', PGPORT=str(db.port or 5432), PGUSER=unquote(db.username or ''), PGPASSWORD=unquote(db.password or ''), PGDATABASE=unquote(db.path.lstrip('/')), PGOPTIONS='-c default_transaction_read_only=on')
        assert run(['psql', '-X', '-v', 'ON_ERROR_STOP=1', '-At', '-c', 'SELECT 1'], env=pg_env).strip() == '1'
        print('PASS PostgreSQL client: read-only SELECT against existing project database', flush=True)
    else:
        print('SKIP PostgreSQL connection: DATABASE_URL is not configured', flush=True)
print('Shared tool functional checks completed.', flush=True)
PYSMOKE
reportResults
