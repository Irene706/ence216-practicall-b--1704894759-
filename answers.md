# Answer

`refresh()` must call `setState()` because getting the new rows from the database only changes the data in memory. Flutter will not redraw the screen just because a field like `students` or `loading` changed inside an async function.

`setState()` tells Flutter that this `State` object has new information and the widget tree needs to rebuild. That rebuild is what makes the list view show the updated students and removes the loading indicator when `loading` becomes `false`.

So even though the database already has the new record, the UI still needs `setState()` to notice the change and render it.