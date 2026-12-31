# Where actions appear

Every action is offered in all three places. There's no key to limit that yet.

| Place | The user adds it in | What runs it |
|-------|---------------------|--------------|
| Lock screen | The wallpaper editor | Press and hold |
| Control Centre | Control Centre's own editor | Tap |
| Action Button | Settings, under Action Button | Press and hold |

All three call the same `perform`. Your class isn't told which one it was.

<p>
  <img src="../Screenshots/27.3-toggle-on.png" width="240" alt="A button and a toggle on the lock screen">
  <img src="../Screenshots/27.3-control-centre.png" width="240" alt="Three actions in Control Centre, one of them wide enough to show its title">
  <img src="../Screenshots/27.3-action-button.png" width="240" alt="Actions in the Action Button's control picker, in Settings">
</p>

## What people see

| Place | Title shown | A toggle that's on |
|-------|-------|--------------------|
| Pickers | Yes | Always shown as off |
| Lock screen | No | White button, dark icon |
| Control Centre | When made wider | White button, dark icon |
| Action Button | – | "On" in the Dynamic Island |

The same action can be in several places at once. They share one instance of your class, so they stay in step.

## Uninstalling

If your package or ActionSupport is removed, iOS hides the button by itself, and the Action Button does nothing. Put it back and it works again, with two exceptions:

- **Lock screen:** if the user edited and saved that wallpaper in the meantime, the choice is gone.
- **Control Centre:** iOS deletes controls it can't find when SpringBoard starts, so they have to be added again.
