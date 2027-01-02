#!/usr/bin/env python3
"""Makes a web page that shows the kit: its parts in their states with their code, its colors, and three whole screens.

    scripts/preview-page.py   writes .build/preview-page/index.html, with the pictures beside it in img

The demo draws the pictures in a simulator that exists only for this, in both themes, light and dark. The code beside a
picture is cut out of Demo/App/PreviewPage/Examples.swift, which is what was drawn.

The page and its words are in preview-page.html beside this script. `{{example wide-main | WideButton | …}}` there stands for
what the function `example` here makes of these fields; so do `color`, `tile`, `step` and the others that `page` names.
"""
import html, json, pathlib, re, shutil, subprocess, sys, tempfile, textwrap

ROOT = pathlib.Path(__file__).resolve().parent.parent
TEMPLATE = pathlib.Path(__file__).with_suffix(".html")
EXAMPLES = ROOT / "Demo/App/PreviewPage/Examples.swift"
COLORS = ROOT / "Sources/AloongPlanetUI/Colors.swift"
PAGE = ROOT / ".build/preview-page"
# The page is laid out for this phone's pictures, which are 402 points wide.
PHONE, WIDTH = "iPhone 17 Pro", 402
# Apple's default size of a control on iOS, in points
FINGER = 44


def run(*command, **options):
    """What the command prints. When it fails, the script ends with what it said."""
    done = subprocess.run([str(part) for part in command], capture_output=True, text=True, **options)
    if done.returncode:
        sys.exit(f"{' '.join(str(part) for part in command[:3])} … failed:\n{done.stdout}{done.stderr}")
    return done.stdout.strip()


def draw(pictures, build):
    """Builds the demo, has it draw its pictures into the first folder, and returns what it says about them."""
    simulator = run("xcrun", "simctl", "create", "ui-kit-ios preview page", PHONE)
    # It starts while the demo is built.
    start = subprocess.Popen(["xcrun", "simctl", "bootstatus", simulator, "-b"], stdout=subprocess.DEVNULL)
    try:
        run("xcodebuild", "-quiet", "-project", ROOT / "Demo/Demo.xcodeproj", "-scheme", "Demo",
            "-destination", f"id={simulator}", "-derivedDataPath", build, "build")
        start.wait()
        run("xcrun", "simctl", "install", simulator, build / "Build/Products/Debug-iphonesimulator/Demo.app")
        said = run("xcrun", "simctl", "launch", "--console-pty", simulator, "com.aloongplanet.uikitdemo",
                   "-pictures", pictures, timeout=300)
    finally:
        start.kill()
        for step in ("shutdown", "delete"):
            subprocess.run(["xcrun", "simctl", step, simulator], capture_output=True)
    # The demo writes this last.
    facts = pictures / "facts.json"
    if not facts.exists():
        sys.exit(f"the demo did not draw every picture:\n{said}")
    return json.loads(facts.read_text())


def snippet(name):
    """The lines of Examples.swift between `// <name>` and `// </name>`, with an empty line between several such pieces."""
    pieces = re.findall(rf"^ *// <{name}>\n(.*?)^ *// </{name}>", EXAMPLES.read_text(), re.S | re.M)
    if not pieces:
        sys.exit(f"{EXAMPLES.name} has no lines marked {name}")
    return "\n\n".join(textwrap.dedent(piece).rstrip() for piece in pieces)


def code(name, text):
    """A piece of Swift with its name and a button that copies it. Strings and types are marked."""
    marked = re.sub(r'"(?:[^"\\]|\\.)*"|\b[A-Z]\w*',
                    lambda found: "<{0}>{1}</{0}>".format("i" if found[0][0] == '"' else "b", found[0]),
                    html.escape(text, quote=False))
    return (f'<div class="code"><div><span>{name}</span><button class="copy">复制</button></div>'
            f"<pre><code>{marked}</code></pre></div>")


def example(facts, name, api, title, words, description, choices=""):
    """A part's picture with its words and its code.

    A picture to click has choices: "one of A*, B, C" when one is chosen at a time, "each of A*, B" when each goes on and off.
    The star marks what is chosen at first.
    """
    text = snippet(name)
    if name not in facts["heights"]:
        sys.exit(f"{EXAMPLES.name} does not list {name} as an example")
    height = facts["heights"][name]
    size = f'width="{WIDTH}" height="{height:g}"'
    shot = f'<img data-name="{name}" {size} alt="{description}">'
    if choices:
        kind, labels = choices.split(" of ")
        labels, places = labels.split(", "), facts["choices"].get(name, [])
        if len(labels) != len(places):
            sys.exit(f"{name} has {len(places)} choices in {EXAMPLES.name} and {len(labels)} on the page")
        state = "aria-pressed" if kind == "one" else 'role="switch" aria-checked'
        for number, (label, ((x, y), (width, high))) in enumerate(zip(labels, places), 1):
            # As large as a finger needs it, around the middle of the choice
            wide, tall = max(width, FINGER), max(high, FINGER)
            box = (f"left:{(x + width / 2 - wide / 2) / WIDTH:.2%};width:{wide / WIDTH:.2%};"
                   f"top:{(y + high / 2 - tall / 2) / height:.2%};height:{tall / height:.2%}")
            cut = (f"clip-path:inset({(y - 1) / height:.2%} {1 - (x + width + 1) / WIDTH:.2%} "
                   f"{1 - (y + high + 1) / height:.2%} {(x - 1) / WIDTH:.2%})")
            chosen = "true" if label.endswith("*") else "false"
            shot += (f'<button {state}="{chosen}" aria-label="{label.rstrip("*")}" style="{box}"></button>'
                     f'<img data-name="{name}-{number}" {size} alt="" style="{cut}">')
    return (f'<article class="example"><div class="words"><h3>{title}</h3><p>{words}</p></div>'
            f'<div class="shot">{shot}</div>{code(api, text)}</article>')


def step(title, words, name, text):
    return (f'<article class="example step"><div class="words"><h3>{title}</h3><p>{words}</p></div>'
            f"{code(name, text)}</article>")


def color(name, kind, words, prefix=""):
    """A color on its own, or on words where it is one for text."""
    shown = (f'<span style="color:var(--{name})">文字 Aa</span>' if kind == "text" else
             f'<span class="full" style="background:var(--{prefix}{name})"></span>')
    return (f'<li><div class="swatch">{shown}</div><code>.{name}</code><p>{words}</p>'
            f'<code class="value" data-value="{prefix}{name}"></code></li>')


def page(facts):
    """The template with everything put in its place."""
    package = ["--", "Package.swift", "Sources"]
    commit = run("git", "-C", ROOT, "log", "-1", "--format=%H", *package)
    changed = run("git", "-C", ROOT, "status", "--porcelain", *package)
    parts = {
        "colors": lambda: json.dumps(facts["colors"]).replace("}, ", "},\n"),
        "system": lambda: facts["system"],
        "commit": lambda: commit[:7] + ("，另有未提交的改动" if changed else ""),
        "example": lambda *fields: example(facts, *fields),
        "color": color,
        "tile": lambda name, words: color(name, "ground", words, "tile-"),
        "package": lambda title, words, name: step(title, words, name, '.package(\n'
                                                   '    url: "https://github.com/aloong-planet/ui-kit-ios",\n'
                                                   f'    revision: "{commit}"\n)'),
        "step": lambda title, words, name, lines: step(title, words, name, snippet(lines)),
    }

    def put(found):
        fields = [field.strip() for field in found[2].split("|")] if found[2] else []
        return parts[found[1]](*fields)

    return re.sub(r"\{\{(\w+) ?(.*?)\}\}", put, TEMPLATE.read_text())


def compare(what, shown, known):
    if shown != known:
        sys.exit(f"{TEMPLATE.name} and the demo do not have the same {what}: {', '.join(sorted(shown ^ known))}")


def main():
    if len(sys.argv) > 1:
        sys.exit(__doc__)
    with tempfile.TemporaryDirectory() as folder:
        pictures, build = pathlib.Path(folder).resolve() / "pictures", pathlib.Path(folder).resolve() / "build"
        pictures.mkdir()
        facts = draw(pictures, build)
        text = page(facts)
        looks = facts["colors"]
        compare("looks", set(re.findall(r'class="chip" id="(\w+)"', text)), {part for look in looks for part in look.split("-")})
        shown = set(re.findall(r'data-value="([\w-]+)"', text))
        known = set(re.findall(r"public static var (\w+): Color", COLORS.read_text()))
        # The page's own switches have the colors of a chosen chip, which an app cannot use.
        drawn = {name for colors in looks.values() for name in colors} - {"chosen", "chosenLine"}
        compare("colors", shown, known | drawn)
        compare("pictures", {f"{name}-{look}.png" for name in re.findall(r'data-name="([\w-]+)"', text) for look in looks},
                {picture.name for picture in pictures.glob("*.png")})
        shutil.rmtree(PAGE, ignore_errors=True)
        (PAGE / "img").mkdir(parents=True)
        for picture in pictures.glob("*.png"):
            shutil.move(str(picture), PAGE / "img")
    (PAGE / "index.html").write_text(text)
    print(f"wrote {(PAGE / 'index.html').relative_to(ROOT)}")


main()
