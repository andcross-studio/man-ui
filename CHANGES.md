# Changes

## 0.0.2

- **A heading stays at the top however long its section is.** Before, it went once its own row had left the window the list holds. Tell the list which heading the first row you give stands under, with the new `under_head`; without it, all is as before.
- **`Shown.head` is now the row itself,** `Option<Row>`, and no longer its place in the window, as it may be outside it. If you read it, use `head.id` where you used `l.rows[i].id`. This is the one change that breaks code.
- **A heading can be tapped where it stays,** and can't be drawn aside. A screen reader may be sent to it with `come_to`, but see the README for what is still missing there.
- **A tap on a page that has all but stopped is a tap,** and no longer only stops it.
- **A list that gets shorter while it springs back** comes to rest at its new end.

## 0.0.1

- The first version. Its README first gave speeds for a throw that nothing in this repository showed; they are gone.
