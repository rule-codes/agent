# agent

Coding agents and their sessions as values and one contract: provider, state, host, evidence and transcript.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/agent", branch: "main")`
- `.product(name: "Agent", package: "agent")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

## Products

- `Agent` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Agent

- `Agent` (enum)
- `Agent.Directory` (struct)
- `Agent.Evidence` (enum)
- `Agent.Host` (struct)
- `Agent.Session` (struct)
- `Agent.Session.ID` (struct)
- `Agent.Session.Provider` (struct)
- `Agent.Session.State` (enum)
- `Agent.Sessions` (struct)
- `Agent.Sessions.Interface` (protocol)
- `Agent.Transcript` (struct)
- `Agent.Transcript.Reader` (struct)

## Operations

### `Agent.Sessions`

- `callAsFunction()`
