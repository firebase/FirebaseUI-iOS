---
type: Reference
title: SPM distribution work queue
description: Phase tracker for SPM distribution gaps and packaging follow-ups.
tags: [spm, work-queue, ephemeral]
timestamp: 2026-07-31T00:00:00Z
---

# SPM work queue

Ephemeral. Field ids: [iteration vocabulary](../testing/iteration-vocabulary.md). Durable rules: [SPM workflow](spm-workflow.md). Commit/doc policy: [documentation policy](../documentation-policy.md).

Do not copy policy into this file — link only.

## Active items

| id | item | next_work_type | validation_tier | implementation_gate | review_gate | commit_gate | commit_subject | notes |
|----|------|----------------|-----------------|----------------------|-------------|-------------|----------------|-------|
| DIST-1 | Keep OKF distribution docs aligned when CI Xcode/simulator pins or the SPM product matrix change | `documentation` | none | open | open | open | | Standing maintenance item; reopen whenever CI pins or product matrix drift |

## Parked / blocked

| id | item | blocked | notes |
|----|------|---------|-------|
| — | — | — | — |

## Archive

| id | item | outcome |
|----|------|---------|
| DIST-2 | Close consumer messaging gaps between README SPM-vs-CocoaPods guidance and the `Package.swift` product list | Resolved by dropping CocoaPods; README lists SPM products only. Durable record: [SPM workflow](spm-workflow.md) Dist-AD-5 |
