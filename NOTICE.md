# License notice

Ownship. Copyright (c) 2026 Samuel Yund.
Licensing questions: legal@yund.io.

The source code, artwork and documentation in this repository are licensed under the
Mozilla Public License 2.0, subject to the Commons Clause License Condition v1.0. Both
texts are in [LICENSE](LICENSE), and they apply to every file in this repository except the
third-party data described under "Third-party data" below.

In short:

- You may use Ownship for any purpose, including in a business or a commercial flight
  operation.
- You may copy, change and share it. If you distribute it, in whole or in part, the source
  code of the files you took or changed must be available under these same terms.
- You may not sell it. That covers charging for the app or for a product whose value comes
  substantially from this software, whether or not you changed it.

## Clarification of "Sell"

The Licensor does not consider the following to be selling the software:

1. Using the software in the course of a business, without providing the software itself
   to others for a fee.
2. Accepting voluntary tips or donations that unlock no features, content or services, to
   help cover the cost of developing and distributing the software.

Charging for the app, selling features or subscriptions in it, and bundling it into a paid
product are selling.

## Contributions

Contributors keep the copyright in their contributions and license them on the terms set
out in [CONTRIBUTING.md](CONTRIBUTING.md): the same license as the project, plus a broader
grant to the Licensor.

## Third-party data

The files in `Packages/OwnshipCore/Tests/OwnshipCoreTests/Resources/` are not covered by the
license above. They hold runway centerlines extracted from OpenStreetMap data, (c)
OpenStreetMap contributors, and are licensed under the Open Database License (ODbL) 1.0
(https://opendatacommons.org/licenses/odbl/1-0/). The unit tests use them to check that a
simulated airport position is never on a runway. They are not compiled into the Ownship app,
so the app contains no OpenStreetMap data. The directory's own README repeats these terms.
