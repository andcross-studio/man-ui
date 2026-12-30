# Man UI

![Man UI: how a list behaves, written in the Blood programming language. Ten thousand rows, one swiped away, and only a window of them is held.](art/man-ui.png)

Lists, motion and stops for a screen reader. Written in [Blood](https://blood-lang.org), for apps written in Blood. (Nothing to do with the React library called man-ui.) It decides how things behave under a finger, a wheel, keys or a screen
reader. **It doesn't draw yet:** you draw the rows, wherever and in whatever colours you like, from the numbers it gives.

> **This is 0.0.x, days old, and will change.** So will Blood, which is before its 1.0. It is written for Blood 0.0.20.

It is plain Blood with no dependencies. It asks for no capability: no files, no network, no clock. You hand it values and the time.

## What works

| | File |
|---|---|
| **A list** of any length that holds only a window of its rows. The rest stand at a guessed height; when they come, nothing in view moves | `list.blood` |
| **Rows known by an id of yours,** never by their number, so a tap means the row it landed on though others come and go under the finger | `list.blood` |
| **Headings that stay** at the top until the next pushes them off, however long their section | `list.blood` |
| **It says which rows it wants,** ahead of a throw. The same rows given again are no work, so an app at rest can sleep | `list.blood` |
| **A finger and a wheel:** scroll, throw, bounce, tap, and one row at a time drawn aside to show what is behind it | `list_touch.blood` |
| **Stops for a screen reader:** a lasting number for each row, its place, its box, what comes next, and where focus goes when a row is taken away | `stops.blood` |
| **A notice** with a button, such as Undo: one at a time, longer when it has to be heard, never gone from under a finger | `notice.blood` |
| **Motion** as a function of time: springs, throws, scrolling with a rubber band | `motion.blood` |

Each has tests, most with random fingers. **Run `./test.sh` before you merge:** it runs them all, then builds and draws the example below, for which it needs what that lists. `./test.sh quick` leaves the example out.

## Try it

[`example/`](example) is ten thousand made-up postcards in a window of their own. **They are drawn by the renderer in Blood's own `ui`,** which isn't part of an installed Blood: you fetch Blood's source for it, as below. Any other renderer that takes boxes and words
will do for your own app.

```sh
git clone https://github.com/future-church-company/man-ui && cd man-ui
git clone --depth 1 --branch v0.0.20 https://github.com/anomalyco/blood      # for its renderer
```

On Ubuntu 24.04, get what the renderer needs, then build:

```sh
sudo apt-get install -y clang-19 libfreetype-dev libharfbuzz-dev libfontconfig-dev libxkbcommon-dev libwayland-dev libxcb1-dev libxcb-randr0-dev mesa-vulkan-drivers unzip
curl -fsSLO https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
unzip -q wgpu-linux-x86_64-release.zip -d wgpu
export EXAMPLE_CFLAGS="-DUI_LINUX_HAS_WGPU=1 -I$PWD/wgpu/include" EXAMPLE_LDFLAGS="-L$PWD/wgpu/lib -Wl,-rpath,$PWD/wgpu/lib"
cd example && BLOOD_CC=clang-19 BLOOD_SRC=../blood ./build.sh
```

On a Mac, with Xcode's command line tools:

```sh
cd example && BLOOD_SRC=../blood ./build.sh
```

Then, in `example/`:

```sh
FONTS=<a folder with Inter-Regular.ttf and Inter-SemiBold.ttf> build/postcards
```

Drag or wheel to scroll, draw a row to the left to remove it, and use the up and down arrows to go from stop to stop. `--picture out.png` draws one picture
with no window, and prints the stops in view. [Inter](https://github.com/rsms/inter) is under the SIL Open Font License; it isn't included.

## Add it to your project

```sh
blood pkg add github:future-church-company/man-ui@v0.0.2 --name man
```

## In short

```blood
let l = man.List.new(view_height)

// each frame
l.scroll.step(t)
let (from, end) = l.wants()
for i in from..end { l.add(id_of(i), height_of(i), what_it_opens(i), is_heading(i)) }   // those there are
if first_row_has_its_heading_further_up { l.under_head(its_number, its_id, its_height, what_it_opens) }
l.set(question, from, how_many, t)      // another question, such as a new search, is shown from its top
let at = l.shown()
for i in at.from..at.end { /* draw l.rows[i], l.stands(i) points down */ }

// a finger
l.down(x, y, t)    l.drag(x, y, t)
if l.up(x, y, t, false) == .Tap { open(l.opening) }
```

## What is missing, or not known

- **No drawing, no themes, no layout, no text.** The example draws its own boxes and words. Buttons, sheets, tabs, menus and fields aren't here either. Blood's own
  `pkg/ui` has many of these.
- **No screen reader has been tried with it.** It says what the stops are; handing them to VoiceOver, TalkBack or Orca is yours to do. The example only
  prints them.
- **Never measured on a phone,** and no claim is made about speed. A test holds that ten thousand rows take no memory in a frame.
- **The window has never been opened by this repository's tests.** They build the example on Linux and on a Mac, and draw one picture with `--picture`. Nobody has used it on a Mac by hand.
- **A heading that stays at the top isn't yet a full stop for a screen reader** while its own row is out of the window: `come_to` takes it, but `by_stop` doesn't find it, so you have to offer it yourself. The example doesn't.
- Rows close up at once when one is removed; they don't slide.
- The scroll bar can't be dragged. Rows aren't mirrored for right-to-left languages.
- A throw has no top speed. In a test in simulated time (`list_tests.blood`), ten thousand rows are flicked again and again by a finger that moves 50 points a frame, caught and thrown back, with the rows coming up to ten frames late, and none in
  view is ever blank. Rows changing during a throw aren't tested here. How late answers come in a real app, with a drive at work, isn't measured.

## Licence

[CC0 1.0](LICENSE): use it for anything. What came from where is in [LICENSES.md](LICENSES.md). Blood is made by [Anomaly](https://github.com/anomalyco/blood); this isn't part of it, or endorsed by them.
