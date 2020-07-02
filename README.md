# marvel-app

## Architecture

This application is following a MVVM architecture with a mix of Apple's guidelines and approaches.
Built with Swift UI and a bit of Combine, the project encounter some limitations of Swift UI which lead to workaround in order to solve them and less ideal code in some situations.
Implements a basic DI concept to avoid chaining the dependencies to child views and tries to achieve a good flow management while still using "Navigation Link".
Tests cases and stubs were created in order to test the ViewModels of the different views.
As this was my first project using Swift UI, learned many thing while having fun coding it. :)


## iOS Coding Challenge

This test should result in a project, driven by data from the Marvel API, that meets the acceptance criteria of the following user stories:

## 1. As a user I want to see a list of Marvel Super Heroes So I can pick the one I like
Acceptance criteria: This list should leverage the use of pagination (15 heroes per page). At each page load, show the user some feedback by
using a loader.

## 2. As a user I want to navigate to a Hero Detail View So I can take a look at the details of my favourite Super Hero!
Acceptance criteria: You must include a custom view controller transition
One should be able to see the details of the 3 first comics (if any) this super hero takes part in. One should be able to see the details of the 3 first
events (if any) this super hero takes part in. One should be able to see the details of the 3 first stories (if any) this super hero takes part in. One
should be able to see the details of the 3 first series (if any) this super hero takes part in.

## 3. As a user I want to find my favourite Super Hero So I can avoid browsing through lists of Super Heroes
Acceptance criteria: Search query should be done by name.

## 4. As a user I want to favourite a Super Hero So I can see my favourite Super Hero while quickly glancing through
Listing and Hero Detail Views
Acceptance criteria: Favourite UI components should be included in both Listing and Hero Detail Views. Favourite Hero should persist between
app sessions.

## Notes:
- You should not use third party libraries.
- Performance and code structure should be an important feature of the app.
- Unit tests and UI Tests are welcome :)
- A readme file explaining the architecture or anything that you think it’s relevant is welcome. 
