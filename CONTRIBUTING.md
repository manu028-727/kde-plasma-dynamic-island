# Contributing

Thank you for wanting to help. This is a small project that one person looks after in their free time, so an answer can take a few days.

## What helps most right now

- **Reports of what doesn't work**, with [the form for it](https://github.com/manu028-727/kde-plasma-dynamic-island/issues/new/choose).
- **Reading a translation.** German, Spanish and French are finished as drafts, but nobody who speaks the language has read them. You don't need to know how to program: the [guide](README.md#translations) explains it step by step.
- **Trying it on something that isn't here:** see the issues marked [help wanted](https://github.com/manu028-727/kde-plasma-dynamic-island/labels/help%20wanted).
- **Fixes for bugs.** For a small one, just send the pull request. For anything larger, say in an issue that you are working on it, so that nobody does it twice.

**New features** wait until 1.0 is out; until then there are only fixes. Please describe your idea in an issue before you write code for it, so that you don't spend an evening on something that won't be merged. [PLAN.md](PLAN.md#not-planned) lists what isn't planned, and why.

## What every change has to keep to

These are the [rules of the plan](PLAN.md#rules-for-every-version). In short:

- Plasma 6.2 and later, in plain QML and JavaScript. Nothing to compile.
- No network requests, no watching of folders, and nothing that runs regularly while the island is idle.
- No notification ever opens over a full-screen window, not even a critical one.
- An update never loses settings, the position or the arranged tiles.
- Everything can be used with the keyboard and has a name for screen readers.

## Sending a pull request

1. Fork the repository and make a branch from `main`.
2. Change one thing. Two fixes are two pull requests. Please leave out reformatting and tidying up elsewhere.
3. Look at it in the running island. [Development and testing](README.md#development-and-testing) explains where what is, and `plasmoidviewer --applet .` (part of plasma-sdk) shows your version as a second island at the edge of the screen, without installing it.
4. Run the [tests](tests/README.md). A fix is best with a test that fails without it.
5. Say in the pull request what you have tried, on which version of Plasma, and what you couldn't try. "Not tried with two monitors" is useful to know, and no reason to turn it down.

A new text belongs into `i18n()` in a QML file, followed by a run of `scripts/translations.sh`. The test for the translations fails until the text is there in Italian, too. If you don't speak it, say so, and it will be added for you.

The version number and the changelog are done with the release.

**Written with AI?** That is fine, a large part of this project is as well. But read it, try it yourself, and be able to say why it works.

**Licence:** your code stays yours. By sending it, you agree that it is published under the licence of the project, the [GPL 3.0 or later](LICENSE). If you take something from another project, name it and its licence.

## What happens then

GitHub runs the tests; for your first pull request, they have to be approved first. Then the change is read and tried out. A widget runs with all the rights of the person who uses it, so nothing is merged unread, however small.

## Security problems

Please don't open a public issue if the island can be used to harm somebody, for example with a message or a song title that makes it run or load something. [Report it privately](https://github.com/manu028-727/kde-plasma-dynamic-island/security/advisories/new) instead.
