# Why Passing By works this way

Passing By is a local macOS workspace for Notes, To-dos and Appointments that matter now. The artifacts here record its binding requirements, decisions, implementation boundaries and compatibility commitments. The [product guide](../Product.md) gives interaction details and review scenarios. Where they diverge, reconcile the guide against Why.

| Work area | Start here |
| --- | --- |
| Product scope and organisation | [Offline workspace](requirements/REQ-0001.yaml), [excluded capabilities](requirements/REQ-0002.yaml), [Categories and filtering](requirements/REQ-0003.yaml) |
| Notes and editor behaviour | [Note lifecycle](requirements/REQ-0006.yaml), [Markdown editing](requirements/REQ-0008.yaml), [Smart Substitutions](requirements/REQ-0029.yaml) |
| To-dos and Appointments | [Completion](requirements/REQ-0014.yaml), [scheduling](requirements/REQ-0016.yaml), [date visibility](requirements/REQ-0018.yaml), [TSV import](contracts/appointment-tsv/api.yaml) |
| Data and safety | [Workspace compatibility](contracts/workspace/api.yaml), [retention](requirements/REQ-0020.yaml), [recovery](requirements/REQ-0021.yaml), [App Lock](requirements/REQ-0026.yaml) |
| Desktop interaction | [Settings](requirements/REQ-0025.yaml), [state restoration](requirements/REQ-0027.yaml), [primary navigation](requirements/REQ-0031.yaml) |
| Implementation ownership | [Workspace](components/COMP-0001.yaml), [Desktop UI](components/COMP-0002.yaml), [Text Editing](components/COMP-0003.yaml) |

Use the [Why specification](https://github.com/why-first/why/blob/main/spec/README.md) when editing artifacts. Keep IDs permanent and add `@verifies` only where test assertions exercise the requirement. See [governance setup](../.please/README.md#setup) for the Please Behave gate.

## Verification

- [Workspace restoration tests](../.please/rules/checks/ui-tests/test-workspace-restoration.swift) exercise [REQ-0027](requirements/REQ-0027.yaml) through the native workspace, including independent Note Undo/Redo, item editor and list state, safe fallbacks and concealment while locked. The Settings tests also exercise focus, scroll and native editing history.
- [REQ-0001](requirements/REQ-0001.yaml) and [REQ-0002](requirements/REQ-0002.yaml) use the Offline and scope checks in the product guide for whole-app verification.
