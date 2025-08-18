import subprocess
import sys
from collections import defaultdict

def run_git_log():
    result = subprocess.run(
        ['git', 'log', '--graph', '--pretty=format:%h %d %s', '--all'],
        stdout=subprocess.PIPE,
        text=True,
        check=True
    )
    return result.stdout.splitlines()

def parse_git_log(lines):
    commits = []
    for line in lines:
        graph_prefix = ""
        if line.startswith("*") or line.startswith("|") or line.startswith("/") or line.startswith("\\"):
            parts = line.split(" ", 1)
            graph_prefix = parts[0]
            line = parts[1] if len(parts) > 1 else ""
        hash_part, rest = line[:7], line[8:]
        msg = rest.strip()
        commits.append((hash_part, msg))
    return commits

def to_mermaid(commits):
    mermaid_lines = ['gitGraph', '   commit id: "Start"']
    for h, msg in reversed(commits):
        safe_msg = msg.replace('"', "'")
        mermaid_lines.append(f'   commit id: "{safe_msg}"')
    return '\n'.join(mermaid_lines)

if __name__ == '__main__':
    try:
        lines = run_git_log()
        commits = parse_git_log(lines)
        mermaid = to_mermaid(commits)
        print(mermaid)
    except subprocess.CalledProcessError as e:
        print("Error running git. Are you in a Git repo?", file=sys.stderr)
        sys.exit(1)

