// OpenCode v2 Bloat & Secret Firewall Plugin
// Mirrors ~/.gemini/config/plugins/agy-coding-kit/scripts/token-guard.sh
// Flat layout (~/.config/opencode/plugins/token-guard.ts) matching rtk.ts & cmux-session.js.
// Blocks accidental reads of lockfiles (e.g. 1.06 MB uv.lock), vendored/build trees,
// and secret files (.env, private keys), while permitting .env.example/.sample/.template,
// safe single git status/add/restore commands, and normal rg/grep pattern searches.

const BLOCKED_PATH_PATTERNS: RegExp[] = [
  /(^|\/)(uv\.lock|package-lock\.json|yarn\.lock|pnpm-lock\.yaml|cargo\.lock|poetry\.lock)$/i,
  /(^|\/)(\.venv|venv|node_modules|dist|build|__pycache__|\.pytest_cache|\.ruff_cache)(\/|$)/i,
  /\.min\.(js|css)$/i,
  /(^|\/)\.env($|\.(?!example$|sample$|template$)[a-z0-9._-]+$)/i,
  /\.(pem|key|p12|pfx|jks)$/i,
  /(^|\/)(id_rsa|id_ed25519|id_ecdsa|id_dsa)$/i,
];

const SHELL_META_RE = /[\n;|&><`]|(\$\()/;
const SAFE_SINGLE_GIT_CMD =
  /^\s*(rtk\s+)?git\s+(status|add|restore|ls-files|check-ignore)(\s|$)|^\s*(rtk\s+)?git\s+diff\s+.*--stat(\s|$)/;

const PURE_READ_PROGS = new Set([
  "cat", "head", "tail", "less", "more", "bat", "strings", "base64",
  "xxd", "hexdump", "od", "nl", "tac", "cut", "tr", "wc", "file", "pbcopy",
]);
const EXPR_READ_PROGS = new Set(["sed", "awk", "gawk", "jq", "yq"]);
const SEARCH_PROGS = new Set(["grep", "egrep", "fgrep", "rg", "ag"]);
const WRAPPERS = new Set(["command", "env", "exec", "sudo", "time", "nice", "nohup", "rtk"]);

function stripQuotes(s: string): string {
  return s.replace(/^['"]|['"]$/g, "");
}

function isBlockedPath(target: string): boolean {
  const cleaned = stripQuotes(target).replace(/\/+$/, "");
  if (!cleaned) return false;
  if (/(^|\/)\.env\.(example|sample|template)$/i.test(cleaned)) return false;
  return BLOCKED_PATH_PATTERNS.some((re) => re.test(cleaned));
}

function checkSegment(rawSeg: string): boolean {
  const seg = rawSeg.replace(/^\s*\(+/, "").replace(/\)+(?:\s*)$/, "");
  const spaced = seg.replace(/</g, " < ").trim();
  if (!spaced) return false;
  const toks = spaced.split(/\s+/);

  // 1. Always check input redirection targets ('< target')
  for (let i = 0; i < toks.length - 1; i++) {
    if (toks[i] === "<" && isBlockedPath(toks[i + 1])) return true;
  }

  // 2. Skip VAR=val prefixes and wrappers
  let idx = 0;
  while (idx < toks.length) {
    const w = toks[idx];
    if (/^[A-Za-z_][A-Za-z0-9_]*=/.test(w) || WRAPPERS.has(w)) {
      idx++;
      continue;
    }
    break;
  }
  if (idx >= toks.length) return false;

  const prog = stripQuotes(toks[idx]).split("/").pop()?.toLowerCase() ?? "";
  idx++;

  if (PURE_READ_PROGS.has(prog)) {
    for (; idx < toks.length; idx++) {
      const tok = toks[idx];
      if (tok === "<" || tok.startsWith("-")) continue;
      if (isBlockedPath(tok)) return true;
    }
    return false;
  }

  if (EXPR_READ_PROGS.has(prog)) {
    let sawExpr = false;
    for (; idx < toks.length; idx++) {
      const tok = toks[idx];
      if (tok === "<") continue;
      if (["-e", "-f", "--expression", "--file", "--from-file"].includes(tok)) {
        sawExpr = true;
        if ((tok === "-f" || tok === "--file" || tok === "--from-file") && idx + 1 < toks.length) {
          if (isBlockedPath(toks[idx + 1])) return true;
        }
        idx++;
        continue;
      }
      if (tok.startsWith("--file=") || tok.startsWith("--from-file=")) {
        sawExpr = true;
        if (isBlockedPath(tok.slice(tok.indexOf("=") + 1))) return true;
        continue;
      }
      if (tok.startsWith("-f") && tok.length > 2) {
        sawExpr = true;
        if (isBlockedPath(tok.slice(2))) return true;
        continue;
      }
      if (tok === "--slurpfile" || tok === "--rawfile") {
        if (idx + 2 < toks.length && isBlockedPath(toks[idx + 2])) return true;
        idx += 2;
        continue;
      }
      if (["--arg", "--argjson", "-v"].includes(tok)) {
        idx += 2;
        continue;
      }
      if (tok.startsWith("-")) continue;
      if (!sawExpr) {
        sawExpr = true;
        continue;
      }
      if (isBlockedPath(tok)) return true;
    }
    return false;
  }

  if (SEARCH_PROGS.has(prog)) {
    let sawPat = false;
    for (; idx < toks.length; idx++) {
      const tok = toks[idx];
      if (tok === "<") continue;
      if (["-e", "--regexp"].includes(tok)) {
        sawPat = true;
        idx++;
        continue;
      }
      if (tok.startsWith("--regexp=")) {
        sawPat = true;
        continue;
      }
      if (tok === "-f" || tok === "--file") {
        sawPat = true;
        if (idx + 1 < toks.length && isBlockedPath(toks[idx + 1])) return true;
        idx++;
        continue;
      }
      if (tok.startsWith("--file=")) {
        sawPat = true;
        if (isBlockedPath(tok.slice(tok.indexOf("=") + 1))) return true;
        continue;
      }
      if (tok.startsWith("-f") && tok.length > 2) {
        sawPat = true;
        if (isBlockedPath(tok.slice(2))) return true;
        continue;
      }
      if (
        ["-m", "-A", "-B", "-C", "-g", "-t", "-T", "--glob", "--iglob", "--type", "--type-not", "--max-count", "--max-depth"].includes(tok)
      ) {
        idx++;
        continue;
      }
      if (tok.startsWith("-")) continue;
      if (!sawPat) {
        sawPat = true;
        continue;
      }
      if (isBlockedPath(tok)) return true;
    }
    return false;
  }

  if (["python", "python3", "node", "perl", "ruby"].includes(prog) && /\s(-c|-e)(\s|['"]|$)/.test(seg)) {
    const low = seg
      .toLowerCase()
      .replace(/\.env\.(example|sample|template)(?=[^a-z0-9._-]|$)/g, "SAFE_ENV_TEMPLATE");
    if (/['"\/](uv\.lock|package-lock\.json|yarn\.lock|pnpm-lock\.yaml|cargo\.lock|poetry\.lock|id_rsa|id_ed25519|id_ecdsa|id_dsa)['"\)]/.test(low)) {
      return true;
    }
    if (/['"][^\s'"]*\.(pem|key|p12|pfx|jks)['"]/.test(low)) return true;
    if (/['"\/]\.env(['"\)]|\.[a-z0-9._-]+['"\)])/.test(low)) return true;
  }

  return false;
}

function isBlockedInlineScript(cmd: string): boolean {
  const low = cmd.toLowerCase();
  if (!/(^|[\s;|&(`])([a-z0-9_./-]*\/)?(python|python3|node|perl|ruby)\s+([^\s]+\s+)*(-c|-e)(\s|['"]|$)/.test(low)) {
    return false;
  }
  const sanitized = low.replace(/\.env\.(example|sample|template)(?=[^a-z0-9._-]|$)/g, "SAFE_ENV_TEMPLATE");
  if (/['"\/](uv\.lock|package-lock\.json|yarn\.lock|pnpm-lock\.yaml|cargo\.lock|poetry\.lock|id_rsa|id_ed25519|id_ecdsa|id_dsa)['"\)]/.test(sanitized)) {
    return true;
  }
  if (/['"][^\s'"]*\.(pem|key|p12|pfx|jks)['"]/.test(sanitized)) return true;
  if (/['"\/]\.env(['"\)]|\.[a-z0-9._-]+['"\)])/.test(sanitized)) return true;
  return false;
}

function isBlockedCommand(cmd: string): boolean {
  if (!cmd) return false;
  if (!SHELL_META_RE.test(cmd) && SAFE_SINGLE_GIT_CMD.test(cmd)) return false;
  if (isBlockedInlineScript(cmd)) return true;

  const segments = cmd.replace(/\$\(/g, "\n").split(/[;|&`\n]+/);
  return segments.some((seg) => checkSegment(seg));
}

function enforceTokenGuard(rawTool: unknown, rawArgs: unknown): void {
  const tool = typeof rawTool === "string" ? rawTool.toLowerCase() : "";
  const args = (rawArgs && typeof rawArgs === "object" ? rawArgs : {}) as Record<string, unknown>;

  if (["read", "view", "list", "glob", "grep"].some((t) => tool.includes(t))) {
    // Check filesystem path args only (never grep search pattern, to avoid false positives on 'rg build src/')
    const candidates = [args.filePath, args.file_path, args.path, args.directory, args.dir, args.searchPath]
      .filter((v): v is string => typeof v === "string" && v.length > 0);
    for (const candidate of candidates) {
      if (isBlockedPath(candidate)) {
        throw new Error(
          `token-guard blocked ${tool} on '${candidate}': lockfile, build/venv tree, or secret file.`
        );
      }
    }
  }

  if (tool.includes("bash") || tool.includes("shell") || tool.includes("command")) {
    const cmd = String(args.command ?? args.CommandLine ?? "");
    if (isBlockedCommand(cmd)) {
      throw new Error(
        `token-guard blocked shell read of lockfile/venv/secret in command: ${cmd.slice(0, 120)}`
      );
    }
  }
}

// OpenCode 2.x + 1.x dual-shape plain-object plugin (matching rtk.ts / cmux-session.js)
const TokenGuardPlugin = {
  id: "token-guard",

  // OpenCode 2.x entrypoint: `{ tool, sessionID, agent, messageID, id, input }`
  async setup(ctx: any) {
    await ctx?.tool?.hook?.("execute.before", (e: any) => {
      enforceTokenGuard(e?.tool, e?.input ?? e?.args);
    });
  },

  // OpenCode 1.x fallback entrypoint
  async server() {
    return {
      "tool.execute.before": (input: any, output: any) => {
        enforceTokenGuard(input?.tool, output?.args);
      },
    };
  },
};

export default TokenGuardPlugin;
export { TokenGuardPlugin };
