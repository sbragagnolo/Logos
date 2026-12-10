"
I test the LogosEditorView without any real UI: the markdown language wiring, loading the chapter text through the model, persisting with saveChapter, the Ctrl+S internal shortcut entry and saving when there is no model. Note: languageManager languageWithId: resolves through the GTK FFI and cannot run headless; the full resolution is verified in the live image.
"
Class {
	#name : 'LogosEditorViewTest',
	#superclass : 'TestCase',
	#instVars : [
		'view',
		'chapter',
		'root',
		'book'
	],
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'running' }
LogosEditorViewTest >> setUp [

	super setUp.
	chapter := LogosChapter new title: 'La fundación de Wutan'
]

{ #category : 'tests' }
LogosEditorViewTest >> testChapterSelectionCarriesBookAndChapter [

	| book2 selection |
	book2 := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	selection := LogosChapterSelected on: book2 parts first chapters first book: book2.
	view eventChapterSelected: selection.
	self assert: view model == (book2 parts first chapters first).
	self assert: view book == book2

]

{ #category : 'tests' }
LogosEditorViewTest >> testCharacterSelectionLoadsBiography [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self assert: (view editorPresenter text) equals: (book characters first biography).
	self assert: view model == (book characters first)

]

{ #category : 'tests' }
LogosEditorViewTest >> testEditorLanguageIsMarkdown [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: view editorPresenter language equals: 'markdown'
]

{ #category : 'tests' }
LogosEditorViewTest >> testEpisodeSelectionLoadsNarration [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventEpisodeSelected: (LogosEpisodeSelected on: (book episodes first) book: book).
	self assert: (view editorPresenter text) equals: (book episodes first narration).
	self assert: view model == (book episodes first)

]

{ #category : 'tests' }
LogosEditorViewTest >> testIsDirtyTracksUnsavedTyping [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self deny: view isDirty.
	view editorPresenter text: 'algo cambiado sin guardar'.
	self assert: view isDirty

]

{ #category : 'tests' }
LogosEditorViewTest >> testLanguageManagerUnderstandsLanguageResolution [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: (view editorPresenter languageManager respondsTo: #languageWithId:)
]

{ #category : 'tests' }
LogosEditorViewTest >> testPanelTitleFollowsEntityDisplayName [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self assert: view model displayName equals: (book characters first name)

]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveChapterPersistsEditorText [

	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	view editorPresenter text: 'Texto del capítulo guardado'.
	view saveChapter.
	self assert: chapter text equals: 'Texto del capítulo guardado'
]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveClearsStashAndDirtyState [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	view editorPresenter text: 'biografia que sera salvada'.
	self assert: view isDirty.
	self assert: (view saveFrom: view editorPresenter text).
	self deny: view isDirty.
	self assert: view stashedTexts isEmpty

]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveFromPersistsChapterInFolder [

	| book2 selection chapterFolder |
	book2 := LogosBook newWutan.
	root := (FileLocator temp / 'logos-editor-store-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book2 saveTo: root.
		view := LogosEditorView basicNew.
		view initialize.
		selection := LogosChapterSelected on: book2 parts first chapters first book: book2.
		view eventChapterSelected: selection.
		view editorPresenter text: 'texto previo'.
		self assert: (view saveFrom: 'contenido desde el editor').
		chapterFolder := root / 'parts' / '01-primera-parte-origenes-y-linaje' / 'chapters' / '01-la-fundacion-de-wutan'.
		self
			assert: ((chapterFolder / 'chapter.la-fundacion-de-wutan.md') readStreamDo: [ :eachStream | eachStream contents ])
			equals: 'contenido desde el editor' ]
		ensure: [ root ensureDeleteAll ].
	root := nil

]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveShortcutPersistsChapterText [

	chapter := LogosChapter new title: 'Capítulo Ctrl S'.
	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	view editorPresenter text: 'Texto guardado con Ctrl+S'.
	(view editorPresenter ensureInternalActions entries
		 detect: [ :entry | entry name = 'shortcutCtrl+S' ]
		 ifNone: [ self fail: 'The editor internal actions do not include the Ctrl+S shortcut entry' ]) execute.
	self assert: chapter text equals: 'Texto guardado con Ctrl+S'
]

{ #category : 'tests' }
LogosEditorViewTest >> testSaveWithoutModelReturnsFalse [

	view := LogosEditorView basicNew.
	view initialize.
	self deny: view saveChapter

]

{ #category : 'tests' }
LogosEditorViewTest >> testSavingCharacterPersistsBiographyInFolder [

	| storeRoot character |
	book := LogosBook newWutan.
	character := book characters first.
	character biography: '# Li Shuwen
El lanza divina.'.
	view := LogosEditorView basicNew.
	view initialize.
	storeRoot := (FileLocator temp / 'logos-editor-md-tests' / (UUID new asString)) ensureCreateDirectory.
	[ book saveTo: storeRoot.
		view eventCharacterSelected: (LogosCharacterSelected on: character book: book).
		view editorPresenter text: '# Li Shuwen
El lanza divina, editado desde el editor.'.
		self assert: (view saveFrom: view editorPresenter text).
		self
			assert: ((storeRoot / 'characters' / '01-li-shuwen' / 'character.li-shuwen.md') readStreamDo: [ :eachStream | eachStream contents ])
			equals: '# Li Shuwen
El lanza divina, editado desde el editor.' ]
		ensure: [ storeRoot ensureDeleteAll ]

]

{ #category : 'tests' }
LogosEditorViewTest >> testSavingEpisodePersistsNarrationInFolder [

	                                                                                     | storeRoot episode |
	                                                                                     book := LogosBook newWutan.
	                                                                                     episode := book episodes first.
	                                                                                     episode narration:
		                                                                                     'La escuela se fundo un dia de lluvia.'.
	                                                                                     view := LogosEditorView basicNew.
	                                                                                     view initialize.
	                                                                                     storeRoot := (FileLocator temp
	                                                                                                   / 'logos-editor-md-tests'
	                                                                                                   / UUID new asString)
		                                                                                                  ensureCreateDirectory.
	                                                                                     [
		                                                                                     book saveTo: storeRoot.
		                                                                                     view eventEpisodeSelected:
			                                                                                     (LogosEpisodeSelected
				                                                                                      on: episode
				                                                                                      book: book).
		                                                                                     view editorPresenter text:
			                                                                                     'Narracion editada desde el editor.'.
		                                                                                     self assert:
			                                                                                     (view saveFrom: view editorPresenter text).
		                                                                                     self
			                                                                                     assert:
				                                                                                     (storeRoot / 'episodes'
				                                                                                      / '01-fundacion-de-wutan'
				                                                                                      / 'episode.fundacion-de-wutan.md'
					                                                                                      readStreamDo: [ :eachStream |
					                                                                                      eachStream contents ])
			                                                                                     equals:
			                                                                                     'Narracion editada desde el editor.' ]
		                                                                                     ensure: [ storeRoot ensureDeleteAll ]
]

{ #category : 'tests' }
LogosEditorViewTest >> testSetModelBeforeInitializationLoadsChapterText [

	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	self assert: view editorPresenter text equals: chapter text
]

{ #category : 'tests' }
LogosEditorViewTest >> testSwitchingEntitiesKeepsUnsavedText [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	view editorPresenter text: 'biografia editada sin guardar'.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters second) book: book).
	self assert: (view editorPresenter text) equals: (book characters second biography).
	view eventChapterSelected: (LogosChapterSelected on: (book parts first chapters first) book: book).
	self assert: (view editorPresenter text) equals: (book parts first chapters first text).
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self assert: (view editorPresenter text) equals: 'biografia editada sin guardar'

]

{ #category : 'tests' }
LogosEditorViewTest >> testUnchangedSwitchDoesNotCreateStash [

	book := LogosBook newWutan.
	view := LogosEditorView basicNew.
	view initialize.
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters second) book: book).
	view eventCharacterSelected: (LogosCharacterSelected on: (book characters first) book: book).
	self assert: view stashedTexts isEmpty.
	self deny: view isDirty

]
