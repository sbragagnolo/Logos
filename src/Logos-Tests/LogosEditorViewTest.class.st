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
	                                                                                     selection := LogosChapterSelected
		                                                                                                  on:
		                                                                                                  book2 parts first chapters
			                                                                                                  first
		                                                                                                  book: book2.
	                                                                                     view eventChapterSelected: selection.
	                                                                                     self assert:
		                                                                                     view model
		                                                                                     == book2 parts first chapters first.
	                                                                                     self assert: view book == book2
]

{ #category : 'tests' }
LogosEditorViewTest >> testEditorLanguageIsMarkdown [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: view editorPresenter language equals: 'markdown'
]

{ #category : 'tests' }
LogosEditorViewTest >> testLanguageManagerUnderstandsLanguageResolution [

	view := LogosEditorView basicNew.
	view initialize.
	self assert: (view editorPresenter languageManager respondsTo: #languageWithId:)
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
LogosEditorViewTest >> testSaveFromPersistsChapterInFolder [

	                                                                                     | book2 selection chapterFolder |
	                                                                                     book2 := LogosBook newWutan.
	                                                                                     root := (FileLocator temp
	                                                                                              / 'logos-editor-store-tests'
	                                                                                              / UUID new asString)
		                                                                                             ensureCreateDirectory.
	                                                                                     [
		                                                                                     book2 saveTo: root.
		                                                                                     view := LogosEditorView basicNew.
		                                                                                     view initialize.
		                                                                                     selection := LogosChapterSelected
			                                                                                                  on:
			                                                                                                  book2 parts first chapters
				                                                                                                  first
			                                                                                                  book: book2.
		                                                                                     view eventChapterSelected: selection.
		                                                                                     view editorPresenter text: 'texto previo'.
		                                                                                     self assert:
			                                                                                     (view saveFrom:
				                                                                                      'contenido desde el editor').
		                                                                                     chapterFolder := root / 'parts'
		                                                                                                      /
		                                                                                                      '01-primera-parte-origenes-y-linaje'
		                                                                                                      / 'chapters'
		                                                                                                      /
		                                                                                                      '01-la-fundacion-de-wutan'.
		                                                                                     self
			                                                                                     assert:
			                                                                                     (chapterFolder
			                                                                                      / 'chapter.la-fundacion-de-wutan.md'
				                                                                                      readStreamDo: [ :eachStream |
				                                                                                      eachStream contents ])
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
LogosEditorViewTest >> testSetModelBeforeInitializationLoadsChapterText [

	view := LogosEditorView basicNew.
	view setModelBeforeInitialization: chapter.
	view initialize.
	self assert: view editorPresenter text equals: chapter text
]
