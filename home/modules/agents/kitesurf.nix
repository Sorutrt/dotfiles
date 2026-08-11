{ config, pkgs, ... }:

let
  kitesurfMcp = pkgs.writeScriptBin "kitesurf-mcp" ''
    #!${pkgs.python312}/bin/python3
    import ast
    import json
    import os
    from pathlib import Path
    import sys

    REQUIRED = ("CLOUDFLARE_ACCOUNT_ID", "CLOUDFLARE_API_TOKEN")


    def read_dotenv(path):
        values = {}
        if not path.is_file():
            return values

        for raw_line in path.read_text(encoding="utf-8").splitlines():
            line = raw_line.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("export "):
                line = line[7:].lstrip()
            key, separator, raw_value = line.partition("=")
            key = key.strip()
            if not separator or key not in REQUIRED:
                continue

            value = raw_value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in "\"'":
                try:
                    value = ast.literal_eval(value)
                except (SyntaxError, ValueError):
                    pass
            values[key] = value

        return values


    def main():
        values = {name: os.environ.get(name, "") for name in REQUIRED}
        if not all(values.values()):
            hermes_home = Path(
                os.environ.get("HERMES_HOME", Path.home() / ".hermes")
            ).expanduser()
            dotenv_values = read_dotenv(hermes_home / ".env")
            for name in REQUIRED:
                values[name] = values[name] or dotenv_values.get(name, "")

        missing = [name for name in REQUIRED if not values[name]]
        if missing:
            names = ", ".join(missing)
            print(
                f"kitesurf-mcp: missing {names}; set them in the environment "
                "or the active Hermes .env file",
                file=sys.stderr,
            )
            return 2

        endpoint = (
            "wss://api.cloudflare.com/client/v4/accounts/"
            f"{values['CLOUDFLARE_ACCOUNT_ID']}"
            "/browser-run/devtools/browser?browser=kitesurf"
        )
        headers = json.dumps(
            {"Authorization": f"Bearer {values['CLOUDFLARE_API_TOKEN']}"},
            separators=(",", ":"),
        )
        npx = "${pkgs.nodejs_24}/bin/npx"
        os.execv(
            npx,
            [
                npx,
                "-y",
                "chrome-devtools-mcp@1.7.0",
                f"--wsEndpoint={endpoint}",
                f"--wsHeaders={headers}",
                "--no-usage-statistics",
            ],
        )


    if __name__ == "__main__":
        raise SystemExit(main())
  '';
in
{
  home.packages = [
    kitesurfMcp
  ];

  home.file.".local/bin/kitesurf-mcp".source =
    "${kitesurfMcp}/bin/kitesurf-mcp";
}
