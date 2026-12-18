# EFGL
## Introduction
EFGL is a simple 2D graphics library, inspired by raylib, written for the Odin programming language.

## Installing and importing
You can download the library via git:
```bash
    git clone https://github.com/sarokD/efgl-odin
```
It should now be installed in the current directory.
You can import it into your project via:
```odin
import ef "./efgl"
```

## Example
```odin
package main
import ef "./efgl"
import "core:fmt"

main :: proc() {
	if !ef.open_window(800, 600, "Example") {
		fmt.eprintln("Failed to open window")
		return
	}
	defer ef.close_window()

	for !ef.window_should_close() {
		ef.handle_events()

		ef.clear_window(Color {017, 108, 235, 255})
		ef.draw_rect(Rect {100, 100, 300, 400}, ef.RED)

		ef.finish_drawing()
	}
}
```
You can check out more examples at [examples](https://github.com/sarokD/efgl-odin/tree/main/examples).

## To-Do
- Extra texture drawing procedures.
- Mouse wheel support.
- Text drawing.
- Support for playing audio.