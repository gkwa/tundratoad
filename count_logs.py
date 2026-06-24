import argparse
import pathlib
import sys


def _parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Report tundratoad event log counts in the destination directory"
    )
    parser.add_argument(
        "dest",
        type=pathlib.Path,
        metavar="DEST",
        help="Directory containing moved logs",
    )
    return parser.parse_args()


def main() -> None:
    args = _parse_args()
    dest: pathlib.Path = args.dest

    if not dest.is_dir():
        print(f"error: dest not found: {dest}", file=sys.stderr)
        sys.exit(1)

    files = sorted(dest.glob("tundratoad-*.json"))
    total = sum(1 for _ in dest.iterdir() if _.is_file())

    print(f"tundratoad files: {len(files)}")
    print(f"total files:      {total}")


if __name__ == "__main__":
    main()
