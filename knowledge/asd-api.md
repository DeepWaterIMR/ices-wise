# ASD web services (ICES Advice and Scenarios Database)

Base URL `https://asd.ices.dk/API`. Public, JSON. The R package `icesASD` (ices-tools-prod, r-universe) wraps it but is at 0.0.2 and depends on icesConnect, httr and reactable; the pack calls the API with `jsonlite::fromJSON()` instead.

| Service | Arguments | Returns |
|---|---|---|
| `getAdviceViewRecord` | `stockcode`, `year` (assessment year), `assessmentKey` (any combination) | One row per advice record |
| `getCatchScenariosTable/{adviceKey}` | path argument | Long table of catch scenarios |
| `getCatchScenariosNotes/{adviceKey}` | path argument | Footnotes to the scenario table |

`getAdviceViewRecord` columns: `adviceKey`, `assessmentKey`, `stockCode`, `assessmentYear`, `adviceStatus` (`Advice`, `Replaced`), `adviceReleasedDate`, `adviceApplicableFrom`, `adviceApplicableUntil`, `adviceValue` (text), `adviceValueUnit`, `adviceValueLowerRange`/`UpperRange`, `wantedCatch*`, `adviceSentence`, `adviceType` (for example `Catches`), `adviceCategory` (`MSY`, `PA`, `MP` …), `stockCategory`, `adviceRequester`, `managementAlignment`, `adviceDOI`, `linkToAdviceView`.

Scenario table columns: `cS_Label` (scenario), `cS_Purpose` (`BasisAdvice`, `OtherScenarios`), `cS_Basis`, `aK_Label` (quantity, for example `Total catch^`, `F (9-14)`, `% advice change^`), `yearLabel`, `unit`, `stockDataType`, `value`.

Keys: `adviceKey` identifies an advice record; `assessmentKey` links it to SAG. One assessment can have several advice records (multi-year advice, reissued advice). Coverage begins around assessment year 2017.
