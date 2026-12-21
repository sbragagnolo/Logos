"
I hold all the documentation an AI needs to analyze, extend and test the Logos project: an AI-assisted markdown book editor that runs inside Pulsar. I document the domain model, the Pulsar/Spec-Gtk UI integration, the testing strategy and the working rules learned the hard way (no global state, snapshot after every green step). Documentation is written in English and is updated with every accepted modification.
"
Class {
	#name : 'LogosAIDocumentation',
	#superclass : 'Object',
	#category : 'Logos-Documentation',
	#package : 'Logos',
	#tag : 'Documentation'
}

{ #category : 'documentation' }
LogosAIDocumentation class >> abstractions [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll:
					  'LogosBook - root of the model: title, parts, characters, episodes, resources. treeChildren answers the parts (drives the tree view).';
				  cr;
				  nextPutAll: 'LogosPart - a part of the book: title and chapters. treeChildren answers the chapters; activateOn: is a no-op.';
				  cr;
				  nextPutAll:
					  'LogosChapter - title and plain markdown text. treeChildren is empty; activateOn: forwards the chapter to the views, which announce LogosChapterSelected.';
				  cr;
				  nextPutAll:
					  'LogosCharacter - historical character sheet: name, birth/death date and place as Strings (historical dates are partial), styles, knownMasters and portraitUrl.';
				  cr;
				  nextPutAll: 'LogosEpisode - historical event: title, date, place, latitude, longitude, context, impact and participants.';
				  cr;
				  nextPutAll: 'LogosResource - a source: name, quote, notes and a sourceReference (FileReference).';
				  cr;
				  nextPutAll:
					  'Announcements (PulsarAnnouncement subclasses): LogosChapterSelected, LogosCharacterSelected and LogosEpisodeSelected carry the entity plus its book; LogosBookCommand carries a book level command; LogosDocumentSaved carries the saved entity, its book and the old/new markdown.';
				  cr;
				  nextPutAll:
					  'LogosBrowser - Pulsar window (PulsarBaseBrowser) hosting the four panels (LogosBookView, LogosCastView, LogosEditorView and LogosSheetView); the browser stays the coordinator of every book command and the re-sender of announcements.';
				  cr;
				  nextPutAll:
					  'Panels are thin PulsarBaseView subclasses that compose extracted views (plain SpPresenter subclasses in this package, tag View): LogosBookView -> LogosBookMenuView + LogosPartsTreeView; LogosCastView -> LogosCastTreeView; LogosEditorView -> LogosTextView; LogosSheetView -> LogosCharacterView + LogosEpisodeView. Sub views own their widgets, their loaded entity and their refresh actions, and announce selections on their own announcer; the panel subscribes in connectPresenters and re-announces through the notification center. Panels keep the public contracts (treeRoots, bookTreeMenu, commandButtons, editorPresenter, stashedTexts, the sheet facades) as delegating accessors for tests and external senders.' ]
]

{ #category : 'documentation' }
LogosAIDocumentation class >> codeExtensionStrategy [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll:
					  'UI follows the Pulsar naming: views subclass PulsarBaseView, browsers subclass PulsarBaseBrowser, announcements subclass PulsarAnnouncement; views talk through self notificationCenter announce: and listen with self announcer when:send:to:; the browser re-sends PulsarAnnouncement instances to every view with resendAnnouncement:.';
				  cr;
				  nextPutAll:
					  'Composition rule (since the views refactoring): a panel stays thin (model state, commands, panel life cycle and the notification center re-announcing); every widget owned behavior lives in an extracted view, a plain SpPresenter subclass announced on its own announcer and wired by the panel in connectPresenters. Sub views never talk to the notification center and never hold a panel title.';
				  cr;
				  nextPutAll:
					  'Verified Pulsar API notes: layouts are built with SpBoxLayout newTopToBottom (there is no topToBottom class-side shortcut and SpBoxLayout does not understand addAll:); panel titles are set with withPanelWidgetDo: [ :panel | panel title: ... ]; whenSaveDo: receives an SpPanelWindowSave whose success: marks the save (beSuccess is the alternative); the editor Ctrl+S lives in ensureInternalActions entries with name shortcutCtrl+S and answers execute; newApplication:model:snapshot: skips initializeDefaultWorkspace, so LogosBrowser overrides initializeSnapshot: to restore it.';
				  cr;
				  nextPutAll:
					  'Code is born prosaic and minimal (minimum classes and methods, Pharo standard library only, no external dependencies); after the user review the code is split by a user-chosen refactoring backed by grey-box tests.';
				  cr;
				  nextPutAll:
					  'Hard rule: never touch global state (ErrorHandlers, GEngine/GRunLoop, Oups strategies, system announcers, startup/shutdown hooks) and never call GTK FFI entry points headless out of curiosity (languageWithId: hangs) - experimenting with globals and FFI killed or wedged images. Take a snapshot (Smalltalk snapshot: true andQuit: false) after every green step.';
				  cr;
				  nextPutAll:
					  'Git workflow: create the feature branch and commit BEFORE saving the image (an image refactor without a branch or an export makes the image diverge from the disk and Iceberg reports an inflated diff); export the touched packages with the MCP edit-repository export, commit on the branch, push and then realign the image side with edit-repository switchBranch. MCP class edit tools can leave empty ghost methods (an instance side #class appeared and broke SpPresenter >> initialize because it sends self class initializeSlots: self), so check the class with includesSelector: after batch edits and run Smalltalk image cleanOutUndeclared after removing slots.';
				  cr;
				  nextPutAll:
					  'Every initiative/branch stores a fresh snapshot of initiative.md in the [initiative state] protocol under a selector derived from the branch name (featureLogosViewComposition for feature/logos-view-composition, featureLogosBase is the archived one), and this class is refreshed with the code.' ]
]

{ #category : 'documentation' }
LogosAIDocumentation class >> description [

	^ 'Logos is an AI-assisted markdown book editor to write manuals, essays and fiction; its first product is a history book about Wutan, the Taiwanese kungfu school. The project runs entirely inside an open Pulsar (the GTK fork of Pharo): there is no standalone LogosApplication and nothing snapshots the system; every entry point starts from PulsarApplication running. The package Logos contains the book model, its panelized views and the composed views the panels embed (the command menu, the parts and cast trees, the text editor and the two sheet pages); Logos-Tests contains the SUnit tests, all run headless through the Pharo MCP. This class is updated with every accepted modification (workflow step 4.l).'
]

{ #category : 'documentation' }
LogosAIDocumentation class >> entryPoints [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll:
					  'Full flow: evaluate LogosBrowser openOn: LogosBook newWutan in the running Pulsar; this is the manual visual verification (tests never open windows).';
				  cr;
				  nextPutAll:
					  'Model: LogosBook titled: creates an empty book; LogosBook newWutan returns the Wutan seed (one part, two chapters, Li Shuwen and Liu Yunqiao knowing the master, the founding episode with Liu Yunqiao as participant); newWutanFull adds the worldwide schools edition (29 characters, 29 episodes, sources, portraits).';
				  cr;
				  nextPutAll:
					  'Announcements: LogosChapterSelected on:book: travels the chapter selection from the parts tree to the editor; LogosCharacterSelected and LogosEpisodeSelected travel the cast selection from the cast tree to the sheet and the editor; LogosDocumentSaved on:book:oldContent:newContent: is announced after every text save and starts the Verne agent loop; LogosBookCommand on:book: requests a book level command from the browser.' ]
]

{ #category : 'features' }
LogosAIDocumentation class >> featureBookFileManagement [
	"Document the book file management and export features (December 2026)."

	^ String streamContents: [ :out |
		out print: '# Feature: book file management and export'; print: String cr.
		out print: '**Open from disk**: the library panel has command buttons (Open..., Save, Save in..., Export...). They raise LogosBookCommand through the shared notification center; the browser opens a StOpenDirectoryPresenter, validates the folder holds book.ston, loads with loadFrom: and swaps the book with adoptBook:.'; print: String cr.
		out print: '**Choose the save folder**: Save runs the store in the current folder (the logos-books default is taken when the book has none); Save in... asks a folder and runs saveTo: there. The notice informs the exact path.'; print: String cr.
		out print: '**Export MD/PDF**: LogosExportDialog chooses the format (markdown or pdf), which documents (book, characters, episodes) and the destination; LogosExporter writes 01-book, 02-characters and 03-episodes into a subfolder of the chosen directory. Characters alphabetically; episodes by date from the newest to the oldest. PDF rendering is hand rolled in LogosPdfWriter (A4, Helvetica, WinAnsi, byte offsets) with Latin-only text.'; print: String cr.
		out print: '**Tests**: LogosExporterTest, LogosPdfWriterTest, browser command save to disk; full Logos suite at 148 tests green.'; print: String cr ]
]

{ #category : 'initiative state' }
LogosAIDocumentation class >> featureLogosBase [
	"Snapshot of the initiative.md file of the active folder, stored with every commit made on the branch feature/logos-base. The selector is derived from the branch name and is overwritten (not accumulated) at each commit."

	^ '# Initiative: Logos base — book model and Pulsar browser

**Branch**: `feature/logos-base`
**Repository**: `Logos` (Iceberg, located at `pharo-local/iceberg/sbragagnolo/Logos`, branch `main` as starting point)
**Project**: `Logos` — AI-assisted markdown book editor (first product: a history book about Wutan, the Taiwanese kungfu school). Packages: `Logos` (model + UI), `Logos-Tests` (SUnit, headless).

**Tasks**:

1. **Task 1 — Book model (no UI)**: create `LogosBook` (title, parts, characters, episodes, resources; `treeChildren`), `LogosPart`, `LogosChapter` (with `activateOn:`), `LogosCharacter`, `LogosEpisode`, `LogosResource` in package `Logos`; flat setters, class factories (`named:`, `titled:`, `Book titled:`), Wutan seed `LogosBook class >> newWutan`. Black-box tests in `Logos-Tests` (`LogosBookTest`, `LogosCharacterTest`, `LogosEpisodeTest`, `LogosResourceTest`) run headless through MCP, all green.

2. **Task 2 — Browsing inside Pulsar**: `LogosChapterSelected` (subclass of `PulsarAnnouncement`), `LogosBrowser` (< `PulsarBaseBrowser`) with `openOn:` and `initializeSnapshot:` override, `LogosBookView` (tree) and `LogosEditorView` (markdown editor, Ctrl+S persistence) panels; `LogosBrowserTest`, `LogosBookViewTest`, `LogosEditorViewTest`, `LogosChapterSelectedTest` headless and green; commit on `feature/logos-base` including the initiative snapshot and up-to-date `LogosAIDocumentation`.

**State**: Task 1 accepted by reviewer (continue given): book model complete, 30 black-box tests green, image snapshotted. Task 2 complete: `LogosChapterSelected`, `LogosBrowser` (with the `initializeSnapshot:` default-workspace override), `LogosBookView` and `LogosEditorView` implemented; full suite 46/46 green headless (model 30, announcement/views/browser 16). First commit about to be made on `feature/logos-base` with the initiative snapshot stored in `LogosAIDocumentation featureLogosBase`. Pending: reviewer feedback on Task 2 code, at least 3 structural refactoring proposals, reviewer choice, grey-box translation of the black-box tests, documentation refresh at commit.

**Created**: 2026-12-06T23:21:04 (set once, never modified)
**Last modified**: 2026-12-06T23:50:19'
]

{ #category : 'features' }
LogosAIDocumentation class >> featureLogosCastSheets [
	"Document the cast index and editable sheets feature (December 2026)."

	^ '# Feature: Logos cast and sheets

**Branch**: `feature/logos-cast`
**Batch**: second editor feature after the reviewer choices (Cast/Sheet names, two selection announcements, full scalar+list editing with knownMasters read-only in v1, sheet below the editor).

**Cast index (left, `startArea row: 2`)**: new `LogosCastView` showing an easy tree with two labeled sections, `Characters` and `Episodes`, fed by the book model. The labeled groups are `LogosCastSection` nodes (subclass of `LogosTreeItem`, silent on activation). Entities display through the new `displayName` contract (`LogosTreeItem` answers its title; `LogosCharacter` its name; `LogosEpisode` its title; characters and episodes answer empty `treeChildren`, they are cast-tree leaves).

**Selection announcements**: `LogosCharacter` and `LogosEpisode` gained `activateOn: aLogosCastView`, mirroring the chapter activation contract: the cast view announces `LogosCharacterSelected` or `LogosEpisodeSelected`, both subclasses of `PulsarAnnouncement` carrying the entity plus the book (factories `on:book:`, with a compatible `on:`), and the tree callback stays type-blind (`item activateOn: self`).

**Editable sheet (right, `centerArea row: 2`)**: new `LogosSheetView`, a two-page notebook (`Character` / `Episode`). Selecting a character or episode loads its values: scalar fields (name, birth and death date and place; title, date, place, context, impact) as editable text inputs, styles and participants as lists with add and remove buttons, and known masters shown read-only. Saving goes through the panel save request (`saveSheet`): edits apply to the live entity first and then persist through `LogosCharacter >> saveOn:` / `LogosEpisode >> saveOn:` leading to the new `LogosBook >> saveCharacter:` / `saveEpisode:` delegating to the new single-entity `LogosStore >> saveCharacter:` / `saveEpisode:` (a folder per entity with its data file and `resources/` folder). A book without a root folder stays purely in memory.

**UI-correctness lessons locked by tests**: the panel layout of every view must be a Spec executable layout (a presenter used as layout broke the real open with `#asSpLayout`); the sheet notebook exposes its two titled pages; the browser composes four docked panels; the cast to sheet flow works through a shared notification center.

**System-level caveat**: the sheet lists originally used `SpListPresenter` / `SpDropListPresenter`, whose GTK adapter requires the `GtkTreeDataStore` GClass, which is not installed in this image (`GClassError: Class not installed.`, reproducible with `GtkTreeDataStore new` alone). All list widgets now use the proven `SpEasyTreeListViewPresenter` tree family; the list UX therefore renders as small trees with entry-and-button editing paths. The GTK binding gap is flagged for image repair.

**Tests**: `LogosCastViewTest` (sections and children from the book, activation announcements for characters and episodes, silent sections, displayName contract, layout correctness), `LogosCharacterSelectedTest`, `LogosEpisodeSelectedTest`, `LogosSheetViewTest` (value loading from both announcements, edits applied to live entities, folder persistence for characters and episodes, styles and participant editing paths, shared-center integration, layout and notebook correctness), plus browser composition tests. Full suite 85/85 green headless; attach-level verification on the live image with zero Pulsar error notifications.'
]

{ #category : 'initiative state' }
LogosAIDocumentation class >> featureLogosViewComposition [
"Snapshot of initiative.md of the folder, stored with the commit d506171 of the branch feature/logos-view-composition. The selector is derived from the branch name and is overwritten (not accumulated) at each commit."
^ '# Initiative: Logos agent integration via Verne — browser-owned agent wiring
**Branch**: `feature/logos-view-composition` (current; continues from `main` at `3c5f982`, which already contains the agent pipeline from `feature/logos-agent-pipeline` — commits `bdfdfd1..5262d4d` merged into `main` with the follow-up batch `3da4450..3c5f982`)
**Repository**: `Logos` (Iceberg at `pharo-local/iceberg/sbragagnolo/Logos`, `src/` Tonel layout)
**Project**: `Logos` — reviewer decision: the model never knows about agents; the browser owns the agent configuration; the LLM loop lives in Verne.

**Tasks**:

1. **Task 1 — Desagentificación de Logos y wire por el browser**: removed `LogosAgent`, `LogosNullAgent`, `LogosMcpAgent`, the DTOs (`LogosAgentProposal`, `LogosEntityProposal`, `LogosDocumentChangeRequest`), `LogosStubAgent`, the editor''s `agent` slot and `runSavePipeline*`/`transcriptLog:`, and the singleton hub `LogosEventsHub`. New minimal Logos extension: `LogosDocumentSaved` announcement; `LogosBrowser` composes the editor and subscribes to `LogosDocumentSaved` on the editor''s presenter announcer (`wireDocumentSavedMonitoring`).

2. **Task 2 — Configuración en el browser**: `LogosBrowser` slots `agentsEnabled` (default false) and `agentProvider` (nil); `enableAgents`/`disableAgents`; `documentSaved:` handler that, when enabled, lazily creates a `VerneLogosProvider` for the book on the first save (registers it into the Verne tool loop) and hands it the document event; `configureAgentWithLlmUrl:modelName:` for the LLM endpoint (Ollama style by default).

3. **Task 3 — Provider en Verne**: `VerneLogosProvider` and `VerneLogosTool` (package `Verne-Logos`): on a saved-document event it builds the state (kind, name, previous/new text, known entities index) and runs `Verne loopOnState:` forked (capped at 6 iterations); the LLM answers one JSON action per turn and `VerneToolRegistry` dispatches to the provider''s tools (`create_character`, `add_biography_content`, `update_character_field`, `create_episode`, `add_narration_content`, `update_episode_field`, `nothing_relevant`); each tool mutates the model and flushes the touched entity. Tests with `VerneLoopStub` (deterministic JSON responses) cover tool dispatch with model changes and folder flush, and the full round trip through the browser wire. Commit `bdfdfd1` pusheado. Pending: reviewer feedback, configure the real LLM endpoint in the live editor, and merge to `main` (with `5017c59` first).

4. **Task 4 — Refactor de vistas por composición (Task principal, dic 2026)**: `LogosSheetView` quedó como hub: compone el notebook con las dos páginas extraídas, maneja los announcements (`eventCharacterSelected:`/`eventEpisodeSelected:` sobre `announcer` + `notificationCenter`) y orquesta `saveSheet` con sus notificaciones; todo lo demás es façade delegante. Vistas extraídas (subclases de `SpPresenter`, paquete `Logos`, tag `View`): `LogosCharacterView` (campos, styles, masters, retrato, `noPortraitForm` + `passportImageForForm:`), `LogosEpisodeView` (campos, participants, picker, link a Google Maps, `isDateMissing`/`isPlaceMissing`), `LogosTextView` (editor markdown + stashing por entidad + `saveText:for:book:` que anuncia `LogosDocumentSaved`), `LogosBookMenuView` (fila de comandos Open/Save/Save in/Export como pares etiqueta→acción), `LogosPartsTreeView` (tree de partes/capítulos con menú contextual inyectado) y `LogosCastTreeView` (tree del cast). Los trees activan la selección vía `item activateOn: self` y anuncian `LogosCharacterSelected`/`LogosChapterSelected`/`LogosEpisodeSelected` en su propio `announcer`; los paneles (`LogosBookView`, `LogosCastView`, `LogosEditorView`) quedaron finos: estado del modelo, comandos y re-anuncio hacia la `notificationCenter`. Sin tocar tests (todos los contratos públicos de panel se mantienen como façades), salvo `VerneLogosProviderTest >> testToolDispatchUpdateEpisodeField` que ya fallaba antes por desalineación con el seed (buscaba `''Fundación de Wutan''`, el seed es `''Founding of Wutan''`). Suite completo `Logos-Tests` + `Verne-Logos-Tests`: **179/179 verde**. Branch `feature/logos-view-composition` (commit `d506171`, pusheado a `origin`); Iceberg de la imagen realineado al branch (estaba atrasado en `96d0fa6` con respecto a disco). Pendiente: revisión del reviewer y merge a `main`.

**State**: Tasks 1-3 done (commits hasta `55d12a9`, suite 109/109 green headless; imagen salvada; paquetes `Verne-Logos`/`Verne-Logos-Tests` registrados y volcados al repositorio). Actualización del reviewer: `agentsEnabled` es **true por defecto** (nuevo browser usa agentes sin configuración; `disableAgents` mantiene el opt-out sin provider), y el provider trae herramientas base deterministas para el LLM: `check_grammar` (palabras repetidas, doble puntuación, falta de espacio, comillas sin cerrar), `check_spelling` (leteras repetidas >=3 y concatenaciones sospechosas) y `recognize_entities` (menciones de personajes conocidos, posibles personas nuevas por tokens capitalizados con listas de cierre, momentos por años y marcadores temporales, frases de relación tipo maestro/padre/hermano de). **Incidente en guardado en vivo**: el bucle de Verne con el LLM real levantó un dubuger cuando la respuesta del modelo no traia la acción esperada; corregido con tolerancia en `VerneToolRegistry >> dispatchAction:` (accion nil/invalida/accion sin proveedor → resumen de error en el `lastActionResult` del bucle, registrado en el historial) y el fork del provider protegido con `on: Error`. Tests añadidos: `testRegistryToleratesNilAction`, `testRegistryToleratesUnknownAction`, `testRegistryToleratesStateArrayFromLLM`, `testLoopWithInvalidLLMResponseDoesNotRaise`, `testLiveEditorSaveWithRealEndpointDoesNotOpenDebuggers` (suite 114/113 verde). pending: reviewer feedback and merge to `main`.

**Estado del refactor Task 4 (2026-12-21)**: suite completo `Logos-Tests` + `Verne-Logos-Tests` 179/179 verde headless; commit `d506171` pusheado en `feature/logos-view-composition`; `LogosAIDocumentation` actualizada (metodo `featureLogosViewComposition` + snapshot de esta iniciativa). **Lecciones aprendidas (para proximos agentes)**: (1) el orden es crear el branch y commitear ANTES de salvar la imagen — en esta pasada se refactorizo directo y el branch se creó después por CLI, Iceberg quedó atrasado dos commits (`96d0fa6` vs disco `3c5f982`) y su `diff` reportaba como cambios de la imagen trabajo ya commiteado en disco; (2) las herramientas MCP `edit-class` pueden dejar métodos fantasma con cuerpo vacío (apareció un `#class` de instancia en `LogosSheetView` y `LogosCharacterView` que rompia el `initialize` de toda la jerarquía con `DNU initializeSlots:` — `SpPresenter >> initialize` envía `self class initializeSlots: self` y ese metodo sobreescribia `Object >> class`); revisar `includesSelector:` tras ediciones masivas de clase; (3) `SpBoxLayout` no entiende `addAll:`; (4) `cleanOutUndeclared` despues de quitar slots; (5) al extraer vistas el panel mantiene TODOS sus selectores públicos de test como façades delegantes — asi cero toques en `Logos-Tests`.
**Created**: 2026-12-10T19:05:00 (set once, never modified)
**Last modified**: 2026-12-21T22:05:00
'
]

{ #category : 'features' }
LogosAIDocumentation class >> featureTreeAndPersistence [
	"Document the tree-model refactor and the folder persistence batch (December 2026)."

	^ '# Feature: Logos tree model and folder persistence

**Branch**: `feature/logos-base`
**Batch**: reviewer-chosen refactoring proposals P1 + P4, and P2 extended with real folder persistence.

**Model refactor (P1)**: new abstract `LogosTreeItem` (title, `treeChildren`, `activateOn:` contract); `LogosBook`, `LogosPart` and `LogosChapter` subclass it. Duplicated accessors and the silent part activation no-op were removed; chapter `treeChildren` is inherited as empty; the factory `titled:` is defined once on `LogosTreeItem` and `LogosEpisode` keeps its own `titled:` (not a tree node).

**Selection announcement (P2 wiring)**: `LogosChapterSelected` carries `chapter` and `book` (factory `on:book:`, with `on:` kept for compatibility); `LogosBookView` announces the selection with its model; `LogosEditorView` remembers the book and saves chapters through it.

**Saving (P2)**: single pipeline `LogosEditorView >> saveFrom:` used by Ctrl+S (editor internal action), the explicit submit (now consuming the submitted text) and the panel save request; saving with no loaded chapter answers false; `saveChapter` delegates to `saveFrom:`.

**Folder persistence (P2)**: new `LogosStore` (tag Persistence) reads and writes the tree below `LogosBook >> rootFolder`:
- `book.ston`: title plus the ordered part folder list.
- `parts/<NN-slug>/part.<slug>.ston` (title plus ordered chapter folder list) and a `resources/` folder per part (figures and part material).
- Chapter folders: `chapter.<slug>.ston` (title) plus `chapter.<slug>.md` (the text, single source of truth).
- `characters/<NN-slug>/character.<slug>.ston` (name, birth and death date and place, styles, knownMasters referenced by slug) plus `resources/`.
- `episodes/<NN-slug>/episode.<slug>.ston` (title, date, place, context, impact, participants by slug) plus `resources/`.
- `sources/<NN-slug>/source.<slug>.ston` (name, quote, notes, relative sourceReference) plus `resources/`.
Folder names are a zero-padded index plus a deterministic slug (lowercase, Spanish accents transliterated, non alphanumerics folded into one hyphen). A title rename writes the new folder on save and the old folder remains until a cleanup sweep. Public API: `LogosBook >> saveTo:`, `saveChapter:`, class `loadFrom:`; a book without a root folder stays purely in memory.

**Tests**: `LogosStoreTest` (slugs, full tree layout, round trip with relations and order, chapter md write, rename behavior, sources with relative reference) and `LogosEditorViewTest` updated (save without model answers false, selection carries book, editor content reaches the folder). Full suite 54/54 green headless.'

]

{ #category : 'features' }
LogosAIDocumentation class >> featureViewComposition [
	"Document the views-by-composition refactor of the panels (December 2026)."

	^ '# Feature: Logos views by composition
**Branch**: feature/logos-view-composition (commit d506171, pushed to origin, on top of main at 3c5f982).
**What changed**: the four panels stopped being monolithic presenters and now compose extracted views (plain SpPresenter subclasses in the Logos package, tag View); every public contract of every panel was kept as a delegating facade, so the test suites did not change.
**Sub views**:
- LogosCharacterView (sheet page): scalar character fields, styles list and input, known masters list and the passport portrait (110 x 140 framed by passportImageForForm:, placeholder noPortraitForm on its class side). API: loadCharacter:book:, reset, applyFieldsTo:, addCharacterStyle, removeCharacterStyle:, removeSelectedCharacterStyle, characterFolder.
- LogosEpisodeView (sheet page): scalar episode fields, participants list, participant picker and the Google Maps link. API: loadEpisode:book:, reset, applyFieldsTo:, addEpisodeParticipant, removeEpisodeParticipant:, removeSelectedEpisodeParticipant, refreshParticipantPicker, refreshEpisodeMapLink, isDateMissing, isPlaceMissing.
- LogosTextView: the markdown SeEditorPresenter, the per entity stashing of unsaved text (stashCurrentTextFor:, isDirtyFor:, refreshContentFor:) and saveText:for:book: which persists through the book and announces LogosDocumentSaved on its own announcer.
- LogosBookMenuView: the row of compact command buttons; the panel installs label-to-action pairs with commands: (Open, Save, Save in, Export); the actions stay on the panel because they need the model, the dialogs, the jobs and the notification center.
- LogosPartsTreeView: the parts and chapters tree; the panel feeds roots (showRoots: and refreshShowingRoots:), installs the context menu (treeMenu:) and keeps treeRoots and bookTreeMenu; a selected chapter announces LogosChapterSelected (entity plus book) on the view announcer.
- LogosCastTreeView: the cast tree with the Characters and Episodes sections; a selection announces LogosCharacterSelected or LogosEpisodeSelected on the view announcer.
**Hubs (the panels)**:
- LogosSheetView is only the hub of the sheet: a notebook with the two pages, the selection announcements (eventCharacterSelected: and eventEpisodeSelected: listening on the own announcer and on the notification center), saveSheet orchestration with the refusal notifications, detachFromDocument, and delegating facades for the pre-refactor public selectors (the field accessors, participantCandidate, selectedStyle paths, passportImageForForm: and the class side noPortraitForm).
- LogosBookView: the commands (openFromDisk, saveToDisk, saveInFolderOfChoice, exportThroughDialog), treeRoots, bookTreeMenu, persistTree, addNewPart/addNewChapter/toggleExportOfSelected and the notification center re-announcement of the tree chapter selection through connectPresenters.
- LogosCastView: treeRoots and castSections with the model, plus the notification center re-announcement of both cast announcements.
- LogosEditorView: the loaded entity and book state, the three selection handlers, the Ctrl+S and panel save wiring (connectPresenters wires the text view submit, informs the saved folder and re-announces LogosDocumentSaved), refreshTitle and the isDirty/stashedTexts facades.
**Announcement flow**: sub views own widget-local behavior and announce intent on their own announcer; panels subscribe in connectPresenters and broadcast through notificationCenter; the browser keeps listening the way it did before, so the announcement protocol did not change.
**Gotchas locked**: MCP class edits may leave empty ghost methods (an instance side #class appeared twice and broke initialize of every Spec presenter with a DNU initializeSlots: because SpPresenter >> initialize sends self class initializeSlots: self); SpBoxLayout does not understand addAll:; run Smalltalk image cleanOutUndeclared after slot removal; branch and commit before saving the image, else the image diverges from disk and Iceberg reports an inflated diff.
**Tests**: the full Logos and Verne-Logos suite is 179/179 green headless; only VerneLogosProviderTest >> testToolDispatchUpdateEpisodeField was retargeted to the real seed title Founding of Wutan (it was already failing before the refactor due to a data mismatch).'
]

{ #category : 'features' }
LogosAIDocumentation class >> featureWutanWorldEdition [
	"Document the Wutan full-book edition in English with worldwide schools, dates and sheets upgrade (December 2026)."

	^ '# Feature: Wutan book in English with worldwide schools and sheet upgrade
**Entry point**: LogosBook >> newWutanFull (seed newWutan plus completeWutanContent).
**Content**: every string of the book is English. The book now carries 29 characters (lineage plus the masters of the worldwide branches), 29 episodes, 8 school chapters in Part two: the schools of Wutan around the world and 26 source resources. Every added fact cites its source inline with a Source:/Sources: mention and URL, and the register lives in resources.
**Model additions**: LogosCharacter >> portraitUrl (profile photo URL), isDead and a displayName that appends a dagger for deceased characters. LogosEpisode >> latitude, longitude, hasCoordinates, dateYear (first four-digit Gregorian year of the date; Taiwanese era years are never used) and mapUrl (Google Maps api=1 link from coordinates, falling back to the place). displayName of an episode starts with the year of the date.
**Sheet (view)**: the character page shows a passport sized image (110 x 140) fed from portraitUrl by LogosPortraitLibrary >> passportFormForUrl:diskFolder: (resolving the embedded portrait and the saved file first, with a polite client because image hosts require a User-Agent) with a placeholder (LogosCharacterView class >> noPortraitForm), a portrait URL field and a Show photo button. The episode page shows latitude/longitude fields and a Google Maps link (SpLinkPresenter) that follows the typed coordinates or place live. Saving an episode without date or place is refused with an informative message (saveSheet), so every episode keeps at least an approximate date. Page titles and cast sections are English (Character, Episode, Characters, Episodes). After the composition refactor those widgets live in LogosCharacterView and LogosEpisodeView (see featureViewComposition); the behavior and the framing sizes are unchanged.
**Store**: writeCharacterSton/readCharacters also persist portraitUrl; writeEpisodeSton/readEpisodes persist latitude and longitude.
**Research bases** (all in resources): Wikipedias of en, zh, es, it, fr; official pages of Taipei Wutan and of the current association (wutan.tw, wutang.tw with the WWKF member list and the 1971.7.15 founding record), the archived registers of Wu Tan USA and the overseas branch list of around 2000, Wu Tan Alaska, Wutan Japan, Pachi Tanglang and Malaysia Wutan directories.
**Note**: the sources place the UK seat of Wutan International in Southampton since 1981 (They Soon Tuan); no London branch appears in the reviewed sources.
**Tests**: the Logos test suite covers everything: full content counts, per episode date/year/place/coordinates and map URLs, the dagger in names, year prefixed display names, source citations in all biographies and school chapters, resource register and the store round trip of the new slots.'
]

{ #category : 'documentation' }
LogosAIDocumentation class >> testingStrategy [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll:
					  'Every test runs headless (SUnit) and never opens windows; tests are run through the Pharo MCP run-tests tool. Full suite status: 179 tests green (model, persistence, store round trips, exporter, pdf, views, browser and Verne provider).';
				  cr;
				  nextPutAll:
					  'Black-box first: LogosBookTest, LogosCharacterTest, LogosEpisodeTest, LogosResourceTest cover the model; LogosChapterSelectedTest, LogosBookViewTest, LogosEditorViewTest, LogosCastViewTest, LogosSheetViewTest and LogosBrowserTest cover the announcements, the views and the browser; after the accepted review they translate into grey-box tests.';
				  cr;
				  nextPutAll:
					  'Views are tested without real UI: build with basicNew then setModelBeforeInitialization: and finally initialize (this order reproduces instantiate:on: and loads the presenter state because updatePresenter runs at the end of initialize); substitute notificationCenter with a fresh Announcer subscribed via when:send:to:. The panels keep their pre-composition public contracts as delegating facades (LogosSheetView answers characterNameField, saveSheet and the announcement handlers; LogosEditorView answers editorPresenter, saveFrom:, isDirty and stashedTexts), so the view suites read the same API they read before the composition; the extracted sub views are reachable through characterView/episodeView/treeView/textView accessors when a test or tool needs them.';
				  cr;
				  nextPutAll:
					  'LogosEditorViewTest persists through saveChapter and through the real Ctrl+S entry: editorPresenter ensureInternalActions entries detect name = shortcutCtrl+S and execute it (the entry exists on the real view).';
				  cr;
				  nextPutAll:
					  'LogosBrowserTest composes headlessly with newApplication:model:snapshot: against PulsarApplication running and PulsarNULLSnapshot new (no window is opened) and checks the views with findPresenterClass:.';
				  cr;
				  nextPutAll:
					  'FFI caveat: languageManager languageWithId: hangs headless (GTK FFI); the safe test is the wiring (the manager responds to languageWithId:) plus language = markdown; this substitution is documented in LogosEditorViewTest.';
				  cr;
				  nextPutAll:
					  'Pulsar fork gotchas for tests: Announcer understands when:do:for: and when:send:to: (not when:do:); presenters have no presenter-level panel title (set it via withPanelWidgetDo:); compare collections with asArray on both sides; DNUs read like text was sent to nil.' ]
]

{ #category : 'documentation' }
LogosAIDocumentation class >> usageScenarios [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll:
					  '1. Write the Wutan book: evaluate LogosBrowser openOn: LogosBook newWutan; browse parts and chapters in the tree, select a chapter, edit its markdown text in the editor panel and press Ctrl+S to persist it into the model.';
				  cr;
				  nextPutAll:
					  '2. Grow the content headlessly: create a LogosBook with titled: and add parts, chapters, characters (named:), episodes (titled:) and resources with the flat setters.';
				  cr;
				  nextPutAll:
					  '3. Verify without UI: run the Logos-Tests suite headlessly through the MCP; everything must be green before any commit or image snapshot.' ]
]
