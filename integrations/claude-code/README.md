# pare plugin for Claude Code

This plugin teaches Claude Code to use pare, a Unix filter that
summarizes command output (test runs, builds, logs) to fit a token
budget. The agent sees a short summary instead of thousands of lines,
and nothing is lost: the full output is saved to a run file that the
summary names and the agent can expand.

## What it adds

A skill (`/pare:pare`) that tells the agent to run commands whose output
can be long through pare, how to read the summary, and how to get
omitted lines back from the run file by template or by line range. The
plugin has no hooks, scripts or programs: it is instructions only.

## Requirements

The plugin does not include pare itself, which has to be on the
computer already, where Claude Code can find it. pare's repository,
linked as this plugin's homepage, says how to get it.

## License

MIT or Apache-2.0, at your option, the same as pare.
